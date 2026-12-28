import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'lock_controller.dart';
import 'pin_screens.dart';

/// Covers the whole app with the PIN screen while it is locked. The screens
/// below keep their state, so nothing typed is lost.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    // Registered before the router, so back presses arrive here first.
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      ref.read(lockProvider.notifier).lock();
    }
  }

  @override
  Future<bool> didPopRoute() async {
    if (!ref.read(lockProvider).locked) return false;
    // Leave the app instead of changing the hidden screens.
    await SystemNavigator.pop();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final locked = ref.watch(lockProvider.select((s) => s.locked));
    ref.listen(lockProvider.select((s) => s.locked), (_, next) {
      if (next) FocusManager.instance.primaryFocus?.unfocus();
    });
    return Stack(
      children: [
        ExcludeFocus(
          excluding: locked,
          child: ExcludeSemantics(
            excluding: locked,
            child: IgnorePointer(ignoring: locked, child: widget.child),
          ),
        ),
        if (locked) const Positioned.fill(child: LockScreen()),
      ],
    );
  }
}
