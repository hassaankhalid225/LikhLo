import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform_files.dart';
import '../../core/providers.dart';
import '../../core/ui.dart';
import '../../domain/backup.dart';
import '../../domain/day.dart';
import '../../l10n/app_localizations.dart';

Uint8List _encode(BackupData data) => utf8.encode(encodeBackup(data));

String backupErrorText(AppLocalizations l, BackupProblem p) => switch (p) {
  BackupProblem.tooLarge => l.backupErrTooLarge,
  BackupProblem.notJson => l.backupErrNotJson,
  BackupProblem.notLikhLo => l.backupErrNotLikhLo,
  BackupProblem.newerVersion => l.backupErrNewer,
  BackupProblem.damaged => l.backupErrDamaged,
};

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  Future<void> _run(Future<String?> Function() job) async {
    final messenger = ScaffoldMessenger.of(context);
    final fallback = context.l10n.errorGeneric;
    setState(() => _busy = true);
    String? message;
    try {
      message = await job();
    } on Exception {
      message = fallback;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (message != null) showMessage(messenger, message);
  }

  Future<String?> _export() async {
    final l = context.l10n;
    final data = await ref
        .read(ledgerProvider)
        .snapshot(currency: ref.read(settingsProvider).currency);
    final bytes = await compute(_encode, data);
    final day = isoDay(epochDay(ref.read(clockProvider)()));
    final saved = await ref
        .read(platformFilesProvider)
        .saveJson(bytes, 'LikhLo_backup_$day.json');
    return saved ? l.backupSaved : null;
  }

  Future<String?> _import() async {
    final l = context.l10n;
    final BackupData data;
    try {
      final bytes = await ref
          .read(platformFilesProvider)
          .pickFile(maxBytes: maxBackupBytes);
      if (bytes == null) return null;
      data = await compute(decodeBackup, bytes);
    } on FileTooLargeException {
      return l.backupErrTooLarge;
    } on BackupException catch (e) {
      return backupErrorText(l, e.problem);
    }
    final ledger = ref.read(ledgerProvider);
    final current = await ledger.getPeople();
    if (!mounted) return null;
    setState(() => _busy = false);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => RestorePreview(
        data: data,
        currentPeople: current.length,
        currentEntries: current.fold(0, (n, p) => n + p.entryCount),
      ),
    );
    if (!(ok ?? false)) return null;
    if (mounted) setState(() => _busy = true);
    try {
      final settings = ref.read(settingsProvider);
      await ledger.replaceAll(
        data,
        alsoInTransaction: () => ref
            .read(settingsRepositoryProvider)
            .save(settings.copyWith(currency: data.currency)),
      );
      await ref.read(settingsProvider.notifier).reload();
      return l.restoreDone;
    } on Exception {
      return l.restoreFailed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget section(String title, String body, Widget button, [Widget? extra]) =>
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: context.text.titleLarge),
                ),
                const SizedBox(height: 8),
                Text(body, style: context.text.bodyLarge),
                if (extra != null) ...[const SizedBox(height: 12), extra],
                const SizedBox(height: 16),
                button,
              ],
            ),
          ),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.backupRestore)),
      body: PageBody(
        children: [
          if (_busy)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LinearProgressIndicator(semanticsLabel: l.loading),
            ),
          section(
            l.backupExport,
            l.backupExportBody,
            FilledButton.icon(
              onPressed: _busy ? null : () => _run(_export),
              icon: const Icon(Icons.save_alt),
              label: Text(l.backupSaveFile),
            ),
            Notice(warning: true, text: l.backupUnencrypted),
          ),
          const SizedBox(height: 16),
          section(
            l.backupImport,
            l.backupImportBody,
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _run(_import),
              icon: const Icon(Icons.folder_open),
              label: Text(l.backupChooseFile),
            ),
          ),
        ],
      ),
    );
  }
}

class RestorePreview extends StatelessWidget {
  const RestorePreview({
    super.key,
    required this.data,
    required this.currentPeople,
    required this.currentEntries,
  });
  final BackupData data;
  final int currentPeople;
  final int currentEntries;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final made = DateTime.fromMillisecondsSinceEpoch(data.exportedAt);
    Widget line(String label, Widget value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: value,
            ),
          ),
        ],
      ),
    );
    Widget text(String s) => Text(
      s,
      style: const TextStyle(fontWeight: FontWeight.w700),
      textAlign: TextAlign.end,
    );
    return AlertDialog(
      scrollable: true,
      title: Text(l.restorePreviewTitle),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          line(l.restoreMade, text(formatDay(epochDay(made), locale))),
          line(l.restorePeople, text('${data.people.length}')),
          line(l.restoreEntries, text('${data.entryCount}')),
          line(l.currencySymbol, text(data.currency)),
          if (data.totalGet > 0) line('', BalanceText(data.totalGet)),
          if (data.totalGive > 0) line('', BalanceText(-data.totalGive)),
          const SizedBox(height: 12),
          Notice(
            warning: true,
            text: l.restoreReplaceWarning(currentPeople, currentEntries),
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
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.restoreConfirm),
        ),
      ],
    );
  }
}
