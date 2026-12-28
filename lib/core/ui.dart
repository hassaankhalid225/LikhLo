import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/day.dart';
import '../domain/ledger.dart';
import '../domain/money.dart';
import '../l10n/app_localizations.dart';
import 'providers.dart';
import 'theme.dart';

extension ContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}

String formatDay(int day, String locale) =>
    DateFormat.yMMMd(locale).format(dateFromEpochDay(day));

extension MoneyRef on WidgetRef {
  String money(int paisa) =>
      formatMoney(paisa, watch(settingsProvider.select((s) => s.currency)));
}

String sideLabel(AppLocalizations l, BalanceSide side) => switch (side) {
  BalanceSide.get => l.willGet,
  BalanceSide.give => l.willGive,
  BalanceSide.settled => l.settled,
};

IconData sideIcon(BalanceSide side) => switch (side) {
  BalanceSide.get => Icons.south_west,
  BalanceSide.give => Icons.north_east,
  BalanceSide.settled => Icons.check_circle_outline,
};

Color sideColor(BuildContext context, BalanceSide side) => switch (side) {
  BalanceSide.get => LedgerColors.of(context).get,
  BalanceSide.give => LedgerColors.of(context).give,
  BalanceSide.settled => context.colors.onSurfaceVariant,
};

/// Amount in the colour of its side, with an icon and a written label.
class BalanceText extends ConsumerWidget {
  const BalanceText(this.balance, {super.key, this.large = false});
  final int balance;
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final side = sideOf(balance);
    final color = sideColor(context, side);
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(sideIcon(side), size: large ? 20 : 14, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            sideLabel(context.l10n, side),
            style: (large ? context.text.titleMedium : context.text.labelMedium)
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: large
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (large) label,
          if (side != BalanceSide.settled || large)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                ref.money(balance),
                maxLines: 1,
                softWrap: false,
                style:
                    (large
                            ? context.text.headlineMedium
                            : context.text.titleMedium)
                        ?.copyWith(color: color, fontWeight: FontWeight.w700),
              ),
            ),
          if (!large) label,
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Icon(icon, size: 64, color: context.colors.outline),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: context.text.titleLarge,
          textAlign: TextAlign.center,
        ),
        if (body != null) ...[
          const SizedBox(height: 8),
          Text(
            body!,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        if (action != null) ...[const SizedBox(height: 20), action!],
      ],
    ),
  );
}

class LoadingState extends StatelessWidget {
  const LoadingState({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: CircularProgressIndicator(semanticsLabel: context.l10n.loading),
    ),
  );
}

class LoadError extends StatelessWidget {
  const LoadError({super.key, required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: EmptyState(
        icon: Icons.error_outline,
        title: context.l10n.errorLoad,
        action: FilledButton(
          onPressed: onRetry,
          child: Text(context.l10n.retry),
        ),
      ),
    ),
  );
}

/// Full-screen page for a person or entry that was deleted meanwhile.
class MissingPage extends StatelessWidget {
  const MissingPage(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(
      child: EmptyState(icon: Icons.search_off, title: message),
    ),
  );
}

/// Scrollable page body with a readable maximum width.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(padding: const EdgeInsets.all(16), children: children),
      ),
    ),
  );
}

/// A form screen. The button stays above the keyboard and below messages, and
/// every field stays built while off screen, because a [Form] only checks
/// built fields.
class FormScaffold extends StatelessWidget {
  const FormScaffold({
    super.key,
    required this.appBar,
    required this.formKey,
    required this.onChanged,
    required this.submitLabel,
    required this.onSubmit,
    required this.children,
  });
  final PreferredSizeWidget appBar;
  final GlobalKey<FormState> formKey;
  final VoidCallback onChanged;
  final String submitLabel;
  final VoidCallback? onSubmit;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    // In landscape with the keyboard open there is no room to spare, so the
    // button scrolls with the fields.
    final pinned = MediaQuery.sizeOf(context).height - keyboard >= 340;
    final button = FilledButton(onPressed: onSubmit, child: Text(submitLabel));
    Widget centered(Widget child, {double? heightFactor}) => Align(
      alignment: Alignment.topCenter,
      heightFactor: heightFactor,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: child,
      ),
    );
    return Scaffold(
      appBar: appBar,
      body: Form(
        key: formKey,
        onChanged: onChanged,
        child: SafeArea(
          top: false,
          child: centered(
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...children,
                  if (!pinned) ...[const SizedBox(height: 24), button],
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: pinned
          ? Padding(
              padding: EdgeInsets.only(bottom: keyboard),
              child: SafeArea(
                top: false,
                child: centered(
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: SizedBox(width: double.infinity, child: button),
                  ),
                  heightFactor: 1,
                ),
              ),
            )
          : null,
    );
  }
}

/// Checks the form and scrolls to the first field with an error.
bool validateAndReveal(FormState form) {
  final invalid = form.validateGranularly();
  if (invalid.isEmpty) return true;
  unawaited(
    Scrollable.ensureVisible(
      invalid.first.context,
      alignment: 0.2,
      duration: const Duration(milliseconds: 200),
    ),
  );
  return false;
}

class Notice extends StatelessWidget {
  const Notice({
    super.key,
    required this.text,
    this.title,
    this.warning = false,
  });
  final String text;
  final String? title;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final background = warning
        ? context.colors.errorContainer
        : context.colors.surfaceContainerHigh;
    final foreground = warning
        ? context.colors.onErrorContainer
        : context.colors.onSurface;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Icon(
              warning ? Icons.warning_amber_rounded : Icons.info_outline,
              color: foreground,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: context.text.titleMedium?.copyWith(
                      color: foreground,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  text,
                  style: context.text.bodyMedium?.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void showMessage(
  ScaffoldMessengerState messenger,
  String text, {
  SnackBarAction? action,
}) {
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        action: action,
        persist: false,
        duration: Duration(seconds: action == null ? 4 : 8),
      ),
    );
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: destructive ? destructiveStyle(context) : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

ButtonStyle destructiveStyle(BuildContext context) => FilledButton.styleFrom(
  backgroundColor: context.colors.error,
  foregroundColor: context.colors.onError,
);

/// Asks before leaving a form with unsaved changes.
class DiscardGuard extends StatelessWidget {
  const DiscardGuard({super.key, required this.dirty, required this.child});
  final bool dirty;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !dirty,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) return;
      final navigator = Navigator.of(context);
      final leave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(context.l10n.discardTitle),
          content: Text(context.l10n.discardBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.discard),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.keepEditing),
            ),
          ],
        ),
      );
      if (leave ?? false) navigator.pop();
    },
    child: child,
  );
}

Future<void> copyText(BuildContext context, String text) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = context.l10n.copied;
  await Clipboard.setData(ClipboardData(text: text));
  showMessage(messenger, message);
}
