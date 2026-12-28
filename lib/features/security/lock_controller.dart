import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'pin_service.dart';

class LockState {
  const LockState({required this.enabled, required this.locked});
  final bool enabled;
  final bool locked;
}

/// Hides the app in the recent-apps list and blocks screenshots.
Future<void> setSecureWindow(bool secure) async {
  try {
    await const MethodChannel('likhlo/window')
        .invokeMethod<void>('setSecure', secure);
  } on MissingPluginException {
    // Only the Android activity implements this; tests run without it.
  }
}

final lockProvider = NotifierProvider<LockController, LockState>(
  LockController.new,
);

class LockController extends Notifier<LockState> {
  @override
  LockState build() {
    final enabled = ref.watch(initialPinEnabledProvider);
    return LockState(enabled: enabled, locked: enabled);
  }

  PinService get _pins => ref.read(pinServiceProvider);

  void lock() {
    if (state.enabled && !state.locked) {
      state = const LockState(enabled: true, locked: true);
    }
  }

  Future<PinResult> unlock(String pin) async {
    final result = await _pins.verify(pin);
    if (result is PinCorrect) {
      state = const LockState(enabled: true, locked: false);
    }
    return result;
  }

  Future<void> enable(String pin) async {
    await _pins.setPin(pin);
    state = const LockState(enabled: true, locked: false);
    await setSecureWindow(true);
  }

  Future<void> disable() async {
    await _pins.removePin();
    state = const LockState(enabled: false, locked: false);
    await setSecureWindow(false);
  }
}
