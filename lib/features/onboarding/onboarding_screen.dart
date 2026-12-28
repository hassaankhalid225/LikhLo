import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/ui.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _pages = 3;
  int _page = 0;

  Future<void> _finish() {
    return ref
        .read(settingsProvider.notifier)
        .update((s) => s.copyWith(onboarded: true));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final last = _page == _pages - 1;
    return PopScope<Object?>(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _page--);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    key: ValueKey(_page),
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: switch (_page) {
                        0 => const _WelcomePage(),
                        1 => _InfoPage(
                          icon: Icons.menu_book_outlined,
                          title: l.onbTrackTitle,
                          body: l.onbTrackBody,
                        ),
                        _ => _InfoPage(
                          icon: Icons.phonelink_lock_outlined,
                          title: l.onbPrivacyTitle,
                          body: l.onbPrivacyBody,
                          note: l.onbBackupNote,
                        ),
                      },
                    ),
                  ),
                ),
              ),
              Semantics(
                label: l.stepOf(_page + 1, _pages),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _pages; i++)
                      Container(
                        margin: const EdgeInsets.all(4),
                        width: i == _page ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? context.colors.primary
                              : context.colors.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    if (_page > 0) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _page--),
                          child: Text(l.back),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: FilledButton(
                        onPressed: last
                            ? _finish
                            : () => setState(() => _page++),
                        child: Text(last ? l.getStarted : l.next),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        Image.asset(
          'assets/images/logo.png',
          width: 96,
          excludeFromSemantics: true,
        ),
        const SizedBox(height: 16),
        Text(l.appTitle, style: context.text.headlineLarge),
        Text(
          l.tagline,
          style: context.text.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        Text(
          l.onbWelcomeTitle,
          style: context.text.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          l.onbWelcomeBody,
          style: context.text.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _InfoPage extends StatelessWidget {
  const _InfoPage({
    required this.icon,
    required this.title,
    required this.body,
    this.note,
  });
  final IconData icon;
  final String title;
  final String body;
  final String? note;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ExcludeSemantics(
        child: Icon(icon, size: 96, color: context.colors.primary),
      ),
      const SizedBox(height: 24),
      Text(
        title,
        style: context.text.headlineMedium,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 16),
      Text(body, style: context.text.bodyLarge, textAlign: TextAlign.center),
      if (note != null) ...[const SizedBox(height: 24), Notice(text: note!)],
    ],
  );
}
