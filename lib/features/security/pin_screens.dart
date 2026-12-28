import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/router.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import 'lock_controller.dart';
import 'pin_service.dart';

/// Own number pad: big keys, and the PIN never passes through a keyboard app.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    this.message,
    this.enabled = true,
  });

  final String title;
  final String submitLabel;

  /// Digits are cleared when this completes.
  final Future<void> Function(String pin) onSubmit;
  final String? message;
  final bool enabled;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';
  bool _busy = false;

  bool get _active => widget.enabled && !_busy;

  void _add(String digit) {
    if (_pin.length < maxPinLength) setState(() => _pin += digit);
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      await widget.onSubmit(_pin);
    } finally {
      if (mounted) {
        setState(() {
          _pin = '';
          _busy = false;
        });
      }
    }
  }

  Widget _key(Widget child, VoidCallback? onTap, String label, Key key) =>
      Expanded(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Semantics(
            button: true,
            enabled: onTap != null,
            label: label,
            excludeSemantics: true,
            onTap: onTap,
            child: FilledButton.tonal(
              key: key,
              style: FilledButton.styleFrom(
                minimumSize: const Size(56, 60),
                padding: EdgeInsets.zero,
              ),
              onPressed: onTap,
              child: child,
            ),
          ),
        ),
      );

  Widget _digit(String d) => _key(
    Text(d, style: context.text.headlineSmall),
    _active ? () => _add(d) : null,
    d,
    ValueKey('pin-$d'),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.lock_outline,
                  size: 48,
                  color: context.colors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.title,
                style: context.text.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Semantics(
                label: l.pinDigits(_pin.length),
                liveRegion: true,
                child: SizedBox(
                  height: 24,
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(strokeWidth: 3),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (
                              var i = 0;
                              i < _pin.length || i < minPinLength;
                              i++
                            )
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                child: Icon(
                                  i < _pin.length
                                      ? Icons.circle
                                      : Icons.circle_outlined,
                                  size: 16,
                                  color: context.colors.primary,
                                ),
                              ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  widget.message ?? '',
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.error,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),
              Column(
                children: [
                  for (final row in const ['123', '456', '789'])
                    Row(children: [for (final d in row.split('')) _digit(d)]),
                  Row(
                    children: [
                      _key(
                        const Icon(Icons.backspace_outlined),
                        _active && _pin.isNotEmpty
                            ? () => setState(
                                () => _pin = _pin.substring(0, _pin.length - 1),
                              )
                            : null,
                        l.pinBackspace,
                        const ValueKey('pin-back'),
                      ),
                      _digit('0'),
                      const Expanded(child: SizedBox()),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const ValueKey('pin-submit'),
                  onPressed: _active && _pin.length >= minPinLength
                      ? _submit
                      : null,
                  child: Text(widget.submitLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Checks the PIN and shows the waiting time after repeated mistakes.
class PinCheck extends ConsumerStatefulWidget {
  const PinCheck({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.verify,
    this.onCorrect,
  });

  final String title;
  final String submitLabel;
  final Future<PinResult> Function(String pin) verify;
  final VoidCallback? onCorrect;

  @override
  ConsumerState<PinCheck> createState() => _PinCheckState();
}

class _PinCheckState extends ConsumerState<PinCheck> {
  Timer? _timer;
  int _secondsLeft = 0;
  bool _wrong = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadDelay());
  }

  Future<void> _loadDelay() async {
    try {
      _startWait(await ref.read(pinServiceProvider).remainingDelay());
    } on Exception {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _startWait(Duration wait) {
    if (!mounted || wait <= Duration.zero) return;
    _timer?.cancel();
    setState(() => _secondsLeft = (wait.inMilliseconds / 1000).ceil());
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _submit(String pin) async {
    setState(() => _failed = false);
    try {
      final result = await widget.verify(pin);
      if (!mounted) return;
      switch (result) {
        case PinCorrect():
          widget.onCorrect?.call();
        case PinWrong(:final wait):
          setState(() => _wrong = true);
          _startWait(wait);
        case PinBlocked(:final wait):
          _startWait(wait);
      }
    } on Object {
      // Storage error or missing record: stay locked and say so.
      if (mounted) setState(() => _failed = true);
    }
  }

  String? _message(AppLocalizations l) {
    if (_secondsLeft > 0) {
      return l.pinWait(
        _secondsLeft > 90
            ? l.durationMinutes((_secondsLeft / 60).ceil())
            : l.durationSeconds(_secondsLeft),
      );
    }
    if (_failed) return l.pinError;
    return _wrong ? l.pinWrong : null;
  }

  @override
  Widget build(BuildContext context) => PinPad(
    title: widget.title,
    submitLabel: widget.submitLabel,
    enabled: _secondsLeft <= 0,
    message: _message(context.l10n),
    onSubmit: _submit,
  );
}

/// Shown above everything while locked, so it cannot use a Navigator.
class LockScreen extends ConsumerWidget {
  const LockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AnnotatedRegion(
    value: Theme.of(context).brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark,
    child: Material(
      color: context.colors.surface,
      child: SafeArea(
        child: PinCheck(
          title: context.l10n.pinEnter,
          submitLabel: context.l10n.unlock,
          verify: ref.read(lockProvider.notifier).unlock,
        ),
      ),
    ),
  );
}

class PinSettingsScreen extends ConsumerWidget {
  const PinSettingsScreen({super.key});

  Future<bool> _checkCurrent(BuildContext context, WidgetRef ref) async =>
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(title: Text(context.l10n.pinLock)),
            body: SafeArea(
              child: PinCheck(
                title: context.l10n.pinEnterCurrent,
                submitLabel: context.l10n.next,
                verify: ref.read(pinServiceProvider).verify,
                onCorrect: () => Navigator.pop(context, true),
              ),
            ),
          ),
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final enabled = ref.watch(lockProvider.select((s) => s.enabled));
    return Scaffold(
      appBar: AppBar(title: Text(l.pinLock)),
      body: PageBody(
        children: [
          Notice(warning: true, title: l.pinWarningTitle, text: l.pinWarning),
          const SizedBox(height: 16),
          Text(l.pinLockInfo, style: context.text.bodyLarge),
          const SizedBox(height: 24),
          if (!enabled)
            FilledButton(
              onPressed: () => context.push(Routes.pinSetup),
              child: Text(l.pinUnderstand),
            )
          else ...[
            FilledButton(
              onPressed: () async {
                if (await _checkCurrent(context, ref) && context.mounted) {
                  await context.push(Routes.pinSetup);
                }
              },
              child: Text(l.pinChange),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                if (!await _checkCurrent(context, ref)) return;
                try {
                  await ref.read(lockProvider.notifier).disable();
                  showMessage(messenger, l.pinRemoved);
                } on Exception {
                  showMessage(messenger, l.errorGeneric);
                }
              },
              child: Text(l.pinRemove),
            ),
          ],
        ],
      ),
    );
  }
}

class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  String? _first;
  String? _message;

  Future<void> _submit(String pin) async {
    final l = context.l10n;
    if (_first == null) {
      setState(() {
        _first = pin;
        _message = null;
      });
      return;
    }
    if (_first != pin) {
      setState(() {
        _first = null;
        _message = l.pinMismatch;
      });
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(lockProvider.notifier).enable(pin);
      if (mounted) context.pop();
      showMessage(messenger, l.pinSaved);
    } on Exception {
      showMessage(messenger, l.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.pinCreate)),
      body: SafeArea(
        child: PinPad(
          title: _first == null
              ? l.pinEnterNew(minPinLength, maxPinLength)
              : l.pinRepeat,
          submitLabel: _first == null ? l.next : l.save,
          message: _message,
          onSubmit: _submit,
        ),
      ),
    );
  }
}
