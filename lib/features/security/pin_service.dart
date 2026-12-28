import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const int minPinLength = 4;
const int maxPinLength = 8;

abstract interface class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Encrypted with a key held in the Android Keystore.
class SecureSecretStore implements SecretStore {
  const SecureSecretStore();

  // resetOnError must stay off: a read error has to keep the app locked and
  // must never silently remove the PIN.
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
  );

  @override
  Future<String?> read(String key) => _storage.read(key: key);
  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

typedef HashRequest = ({String pin, Uint8List salt, int iterations});

/// PBKDF2-HMAC-SHA256 (RFC 8018) with a single 32-byte block.
Uint8List pbkdf2Sha256(HashRequest r) {
  final hmac = Hmac(sha256, utf8.encode(r.pin));
  var u = hmac.convert([...r.salt, 0, 0, 0, 1]).bytes;
  final out = Uint8List.fromList(u);
  for (var i = 1; i < r.iterations; i++) {
    u = hmac.convert(u).bytes;
    for (var j = 0; j < out.length; j++) {
      out[j] ^= u[j];
    }
  }
  return out;
}

sealed class PinResult {
  const PinResult();
}

class PinCorrect extends PinResult {
  const PinCorrect();
}

class PinWrong extends PinResult {
  const PinWrong(this.wait);

  /// How long to wait before the next attempt; zero for the first mistakes.
  final Duration wait;
}

class PinBlocked extends PinResult {
  const PinBlocked(this.wait);
  final Duration wait;
}

class PinService {
  PinService(
    this._store, {
    this.iterations = 60000,
    DateTime Function()? now,
    Future<Uint8List> Function(HashRequest)? hasher,
    Random? random,
  }) : _now = now ?? DateTime.now,
       _hash = hasher ?? ((r) => compute(pbkdf2Sha256, r)),
       _random = random ?? Random.secure();

  static const pinKey = 'pin_v1';
  static const attemptsKey = 'pin_attempts_v1';

  final SecretStore _store;
  final int iterations;
  final DateTime Function() _now;
  final Future<Uint8List> Function(HashRequest) _hash;
  final Random _random;

  Future<bool> isEnabled() async => await _store.read(pinKey) != null;

  static bool isValidPin(String pin) =>
      RegExp('^[0-9]{$minPinLength,$maxPinLength}\$').hasMatch(pin);

  Future<void> setPin(String pin) async {
    if (!isValidPin(pin)) throw ArgumentError('Invalid PIN format');
    final salt = Uint8List.fromList(
      List.generate(16, (_) => _random.nextInt(256)),
    );
    final hash = await _hash((pin: pin, salt: salt, iterations: iterations));
    await _store.write(
      pinKey,
      jsonEncode({
        'salt': base64Encode(salt),
        'hash': base64Encode(hash),
        'iterations': iterations,
      }),
    );
    await _store.delete(attemptsKey);
  }

  Future<void> removePin() async {
    await _store.delete(pinKey);
    await _store.delete(attemptsKey);
  }

  /// Delay after the given number of wrong attempts in a row.
  static Duration delayFor(int failures) => switch (failures) {
    < 5 => Duration.zero,
    5 => const Duration(seconds: 30),
    6 => const Duration(minutes: 1),
    7 => const Duration(minutes: 5),
    _ => const Duration(minutes: 15),
  };

  Future<({int failures, int until})> _attempts() async {
    final raw = await _store.read(attemptsKey);
    if (raw == null) return (failures: 0, until: 0);
    final m = jsonDecode(raw) as Map<String, Object?>;
    return (failures: m['failures']! as int, until: m['until']! as int);
  }

  Duration _remaining(int failures, int until) {
    final ms = until - _now().millisecondsSinceEpoch;
    if (ms <= 0) return Duration.zero;
    // If the clock was moved back, never wait longer than the full delay.
    final cap = delayFor(failures);
    final left = Duration(milliseconds: ms);
    return left > cap ? cap : left;
  }

  Future<Duration> remainingDelay() async {
    final a = await _attempts();
    return _remaining(a.failures, a.until);
  }

  Future<PinResult> verify(String pin) async {
    final before = await _attempts();
    final blocked = _remaining(before.failures, before.until);
    if (blocked > Duration.zero) return PinBlocked(blocked);

    final raw = await _store.read(pinKey);
    if (raw == null) throw StateError('No PIN is set');
    final record = jsonDecode(raw) as Map<String, Object?>;

    // Count the attempt before checking it, so that killing the app during
    // the check does not give a free try.
    final failures = before.failures + 1;
    final wait = delayFor(failures);
    await _store.write(
      attemptsKey,
      jsonEncode({
        'failures': failures,
        'until': _now().add(wait).millisecondsSinceEpoch,
      }),
    );

    final expected = base64Decode(record['hash']! as String);
    final actual = await _hash((
      pin: pin,
      salt: base64Decode(record['salt']! as String),
      iterations: record['iterations']! as int,
    ));
    if (!_constantTimeEquals(expected, actual)) return PinWrong(wait);
    await _store.delete(attemptsKey);
    return const PinCorrect();
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
