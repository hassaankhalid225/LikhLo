import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:likhlo/features/security/pin_service.dart';

import '../support/harness.dart';

void main() {
  late MemorySecretStore store;
  late DateTime now;
  late PinService pins;

  setUp(() {
    store = MemorySecretStore();
    now = testNow;
    pins = PinService(
      store,
      iterations: 10,
      now: () => now,
      hasher: (r) async => pbkdf2Sha256(r),
    );
  });

  test('PBKDF2-HMAC-SHA256 matches published test vectors', () {
    String hex(int iterations) => pbkdf2Sha256((
      pin: 'password',
      salt: Uint8List.fromList(utf8.encode('salt')),
      iterations: iterations,
    )).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    expect(
      hex(1),
      '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
    );
    expect(
      hex(4096),
      'c5e478d59288c841aa530db6845c4c8d962893a001ce4e11a4963873aa98134a',
    );
  });

  test('default hasher works off the main isolate', () async {
    final p = PinService(MemorySecretStore(), iterations: 5);
    await p.setPin('1234');
    expect(await p.verify('1234'), isA<PinCorrect>());
  });

  test('set, verify, remove', () async {
    expect(await pins.isEnabled(), isFalse);
    await pins.setPin('4821');
    expect(await pins.isEnabled(), isTrue);
    expect(await pins.verify('4822'), isA<PinWrong>());
    expect(await pins.verify('4821'), isA<PinCorrect>());
    await pins.removePin();
    expect(await pins.isEnabled(), isFalse);
    expect(store.values, isEmpty);
  });

  test('stores a salted hash and never the PIN', () async {
    await pins.setPin('48213579');
    final first = store.values[PinService.pinKey]!;
    expect(store.values.values.join(), isNot(contains('48213579')));
    await pins.setPin('48213579');
    expect(store.values[PinService.pinKey], isNot(first));
  });

  test('format rules', () async {
    for (final bad in ['', '123', '123456789', '12a4', '١٢٣٤']) {
      expect(PinService.isValidPin(bad), isFalse);
    }
    await expectLater(pins.setPin('12'), throwsArgumentError);
  });

  test('delays grow after the fifth wrong attempt', () async {
    await pins.setPin('1111');
    for (var i = 0; i < 4; i++) {
      final r = await pins.verify('0000') as PinWrong;
      expect(r.wait, Duration.zero);
    }
    expect(
      (await pins.verify('0000') as PinWrong).wait,
      const Duration(seconds: 30),
    );
    // Even the right PIN is refused while waiting.
    expect(await pins.verify('1111'), isA<PinBlocked>());
    now = now.add(const Duration(seconds: 31));
    expect(
      (await pins.verify('0000') as PinWrong).wait,
      const Duration(minutes: 1),
    );
    now = now.add(const Duration(minutes: 2));
    expect(await pins.verify('1111'), isA<PinCorrect>());
    // Success resets the count.
    expect((await pins.verify('0000') as PinWrong).wait, Duration.zero);
  });

  test('delay survives an app restart and a clock moved back', () async {
    await pins.setPin('1111');
    for (var i = 0; i < 5; i++) {
      await pins.verify('0000');
    }
    now = now.subtract(const Duration(days: 30));
    final restarted = PinService(
      store,
      iterations: 10,
      now: () => now,
      hasher: (r) async => pbkdf2Sha256(r),
    );
    expect(await restarted.remainingDelay(), const Duration(seconds: 30));
    expect(await restarted.verify('1111'), isA<PinBlocked>());
  });

  test('an attempt is counted before the PIN is checked', () async {
    await pins.setPin('1111');
    final crashing = PinService(
      store,
      now: () => now,
      hasher: (_) => throw StateError('killed'),
    );
    await expectLater(crashing.verify('0000'), throwsStateError);
    expect(store.values[PinService.attemptsKey], contains('"failures":1'));
  });
}
