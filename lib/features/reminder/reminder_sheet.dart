import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/ui.dart';
import '../../data/database.dart';
import '../../domain/money.dart';
import '../../l10n/app_localizations.dart';

String reminderText(
  AppLocalizations l, {
  required String name,
  required int balance,
  required String currency,
}) {
  final amount = formatMoney(balance, currency);
  return balance > 0
      ? l.reminderGet(name, amount)
      : l.reminderGive(name, amount);
}

Future<void> showReminderSheet(
  BuildContext context,
  Person person,
  int balance,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _ReminderSheet(person, balance),
);

class _ReminderSheet extends ConsumerStatefulWidget {
  const _ReminderSheet(this.person, this.balance);
  final Person person;
  final int balance;

  @override
  ConsumerState<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends ConsumerState<_ReminderSheet> {
  final _message = TextEditingController();
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    _message.text = reminderText(
      context.l10n,
      name: widget.person.name,
      balance: widget.balance,
      currency: ref.read(settingsProvider).currency,
    );
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    final messenger = ScaffoldMessenger.of(context);
    final error = context.l10n.errorGeneric;
    final navigator = Navigator.of(context);
    try {
      await ref.read(platformFilesProvider).shareText(_message.text.trim());
      if (mounted) navigator.pop();
    } on Exception {
      showMessage(messenger, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.reminderTitle, style: context.text.titleLarge),
          const SizedBox(height: 8),
          Text(l.reminderHelp, style: context.text.bodyMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _message,
            minLines: 5,
            maxLines: 10,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l.reminderMessage,
              alignLabelWithHint: true,
              errorText: _message.text.trim().isEmpty ? l.reminderEmpty : null,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _message.text.trim().isEmpty ? null : _share,
            icon: const Icon(Icons.share_outlined),
            label: Text(l.share),
          ),
        ],
      ),
    );
  }
}
