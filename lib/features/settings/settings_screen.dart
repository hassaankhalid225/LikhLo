import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/router.dart';
import '../../core/ui.dart';
import '../../data/settings_repository.dart';
import '../../domain/backup.dart';
import '../../l10n/app_localizations.dart';
import '../security/lock_controller.dart';

String _themeLabel(AppLocalizations l, AppThemeMode m) => switch (m) {
  AppThemeMode.system => l.themeSystem,
  AppThemeMode.light => l.themeLight,
  AppThemeMode.dark => l.themeDark,
};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _update(
    BuildContext context,
    WidgetRef ref,
    AppSettings Function(AppSettings) change,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = context.l10n.errorGeneric;
    try {
      await ref.read(settingsProvider.notifier).update(change);
    } on Exception {
      showMessage(messenger, error);
    }
  }

  Future<void> _theme(
    BuildContext context,
    WidgetRef ref,
    AppThemeMode current,
  ) async {
    final mode = await showDialog<AppThemeMode>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.l10n.theme),
        children: [
          RadioGroup<AppThemeMode>(
            groupValue: current,
            onChanged: (v) => Navigator.pop(context, v),
            child: Column(
              children: [
                for (final m in AppThemeMode.values)
                  RadioListTile(
                    value: m,
                    title: Text(_themeLabel(context.l10n, m)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (mode == null || !context.mounted) return;
    await _update(context, ref, (s) => s.copyWith(theme: mode));
  }

  Future<void> _currency(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final symbol = await showDialog<String>(
      context: context,
      builder: (_) => _CurrencyDialog(current),
    );
    if (symbol == null || !context.mounted) return;
    await _update(context, ref, (s) => s.copyWith(currency: symbol));
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => const _DeleteAllDialog(),
    );
    if (!(ok ?? false)) return;
    try {
      final lock = ref.read(lockProvider.notifier);
      final settings = ref.read(settingsProvider.notifier);
      await ref.read(ledgerProvider).deleteEverything();
      await lock.disable();
      await ref.read(platformFilesProvider).clear();
      // Last: this returns to the first-run screens.
      await settings.reload();
      showMessage(messenger, l.deleteAllDone);
    } on Exception {
      showMessage(messenger, l.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final settings = ref.watch(settingsProvider);
    final pin = ref.watch(lockProvider.select((s) => s.enabled));

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: context.text.titleSmall?.copyWith(
            color: context.colors.primary,
          ),
        ),
      ),
    );
    Widget tile(
      IconData icon,
      String title,
      VoidCallback onTap, {
      String? subtitle,
      Color? color,
    }) => ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color)),
      subtitle: subtitle == null ? null : Text(subtitle),
      onTap: onTap,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: SafeArea(
        top: false,
        child: ListView(
          children: [
            header(l.sectionGeneral),
            tile(
              Icons.brightness_6_outlined,
              l.theme,
              () => _theme(context, ref, settings.theme),
              subtitle: _themeLabel(l, settings.theme),
            ),
            tile(
              Icons.payments_outlined,
              l.currencySymbol,
              () => _currency(context, ref, settings.currency),
              subtitle: settings.currency,
            ),
            header(l.sectionSecurity),
            tile(
              Icons.lock_outline,
              l.pinLock,
              () => context.push(Routes.pin),
              subtitle: pin ? l.pinOn : l.pinOff,
            ),
            header(l.sectionData),
            tile(
              Icons.save_outlined,
              l.backupRestore,
              () => context.push(Routes.backup),
            ),
            tile(
              Icons.delete_forever_outlined,
              l.deleteAll,
              () => _deleteAll(context, ref),
              color: context.colors.error,
            ),
            header(l.sectionInfo),
            tile(
              Icons.privacy_tip_outlined,
              l.privacyPolicy,
              () => context.push(Routes.privacy),
            ),
            tile(Icons.info_outline, l.about, () => context.push(Routes.about)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _CurrencyDialog extends StatefulWidget {
  const _CurrencyDialog(this.current);
  final String current;

  @override
  State<_CurrencyDialog> createState() => _CurrencyDialogState();
}

class _CurrencyDialogState extends State<_CurrencyDialog> {
  final _form = GlobalKey<FormState>();
  late final _symbol = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _symbol.dispose();
    super.dispose();
  }

  void _save() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, _symbol.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l.currencySymbol),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _symbol,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l.currencySymbol,
            helperText: l.currencyHelp,
          ),
          onFieldSubmitted: (_) => _save(),
          validator: (v) {
            final s = (v ?? '').trim();
            return s.isEmpty || s.length > maxCurrencyLength
                ? l.currencyInvalid(maxCurrencyLength)
                : null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l.save)),
      ],
    );
  }
}

class _DeleteAllDialog extends StatefulWidget {
  const _DeleteAllDialog();

  @override
  State<_DeleteAllDialog> createState() => _DeleteAllDialogState();
}

class _DeleteAllDialogState extends State<_DeleteAllDialog> {
  bool _sure = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l.deleteAllTitle),
      content: Column(
        children: [
          Text(l.deleteAllBody),
          const SizedBox(height: 12),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _sure,
            onChanged: (v) => setState(() => _sure = v!),
            title: Text(l.deleteAllCheck),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.cancel),
        ),
        FilledButton(
          style: destructiveStyle(context),
          onPressed: _sure ? () => Navigator.pop(context, true) : null,
          child: Text(l.deleteAllConfirm),
        ),
      ],
    );
  }
}
