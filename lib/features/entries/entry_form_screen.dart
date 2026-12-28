import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/ui.dart';
import '../../data/database.dart';
import '../../domain/day.dart';
import '../../domain/ledger.dart';
import '../../domain/money.dart';
import '../../l10n/app_localizations.dart';

class EntryFormScreen extends ConsumerWidget {
  const EntryFormScreen({
    super.key,
    required this.personId,
    this.entryId,
    this.initialKind = EntryKind.gave,
  });

  final int personId;
  final int? entryId;
  final EntryKind initialKind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = entryId;
    final person = ref.watch(personProvider(personId));
    final entry = id == null
        ? const AsyncData<Entry?>(null)
        : ref.watch(entryProvider(id));
    if (person.hasError || entry.hasError) {
      return Scaffold(
        appBar: AppBar(),
        body: LoadError(
          onRetry: () {
            ref.invalidate(personProvider(personId));
            if (id != null) ref.invalidate(entryProvider(id));
          },
        ),
      );
    }
    if (!person.hasValue || !entry.hasValue) {
      return const Scaffold(body: LoadingState());
    }
    final p = person.value;
    if (p == null) return MissingPage(context.l10n.personNotFound);
    final e = entry.value;
    if (id != null && (e == null || e.personId != personId)) {
      return MissingPage(context.l10n.entryNotFound);
    }
    return _EntryForm(p, e, e?.kind ?? initialKind);
  }
}

String amountErrorText(AppLocalizations l, AmountError e) => switch (e) {
  AmountError.empty => l.amountEmpty,
  AmountError.invalid => l.amountInvalid,
  AmountError.zero => l.amountZero,
  AmountError.tooManyDecimals => l.amountDecimals,
  AmountError.tooLarge => l.amountTooLarge,
};

class _EntryForm extends ConsumerStatefulWidget {
  const _EntryForm(this.person, this.entry, this.initialKind);
  final Person person;
  final Entry? entry;
  final EntryKind initialKind;

  @override
  ConsumerState<_EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends ConsumerState<_EntryForm> {
  final _form = GlobalKey<FormState>();
  late final String _initialAmount = widget.entry == null
      ? ''
      : formatPaisa(widget.entry!.amountPaisa, grouping: false);
  late final _amount = TextEditingController(text: _initialAmount);
  late final _note = TextEditingController(text: widget.entry?.note);
  late EntryKind _kind = widget.initialKind;
  late final int _today = epochDay(ref.read(clockProvider)());
  late final int _initialDay = widget.entry?.day ?? _today;
  late int _day = _initialDay;
  late int? _dueDay = widget.entry?.dueDay;
  bool _saving = false;

  bool get _dirty =>
      !_saving &&
      (_kind != widget.initialKind ||
          _amount.text != _initialAmount ||
          _note.text != (widget.entry?.note ?? '') ||
          _day != _initialDay ||
          _dueDay != widget.entry?.dueDay);

  bool get _dueInvalid => _dueDay != null && _dueDay! < _day;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<int?> _pick(int initial, int first, int last) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: dateFromEpochDay(initial.clamp(first, last)),
      firstDate: dateFromEpochDay(first),
      lastDate: dateFromEpochDay(last),
      currentDate: dateFromEpochDay(_today),
    );
    return picked == null ? null : epochDay(picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _dueInvalid) return;
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final ledger = ref.read(ledgerProvider);
    final paisa = parseAmount(_amount.text).paisa!;
    setState(() => _saving = true);
    try {
      final existing = widget.entry;
      if (existing == null) {
        await ledger.addEntry(
          personId: widget.person.id,
          kind: _kind,
          amountPaisa: paisa,
          day: _day,
          dueDay: _dueDay,
          note: _note.text,
        );
      } else {
        await ledger.updateEntry(
          existing.id,
          kind: _kind,
          amountPaisa: paisa,
          day: _day,
          dueDay: _dueDay,
          note: _note.text,
        );
      }
      if (mounted) context.pop();
      showMessage(messenger, l.entrySaved);
    } on Exception {
      if (mounted) setState(() => _saving = false);
      showMessage(messenger, l.errorGeneric);
    }
  }

  Future<void> _delete(Entry entry) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final ledger = ref.read(ledgerProvider);
    setState(() => _saving = true);
    try {
      await ledger.deleteEntry(entry.id);
      router.pop();
      showMessage(
        messenger,
        l.entryDeleted,
        action: SnackBarAction(
          label: l.undo,
          onPressed: () async {
            try {
              await ledger.restoreEntry(entry);
            } on Exception {
              // The person was deleted in the meantime.
              showMessage(messenger, l.personNotFound);
            }
          },
        ),
      );
    } on Exception {
      if (mounted) setState(() => _saving = false);
      showMessage(messenger, l.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final entry = widget.entry;
    final currency = ref.watch(settingsProvider.select((s) => s.currency));
    return DiscardGuard(
      dirty: _dirty,
      child: Scaffold(
        appBar: AppBar(
          title: Text(entry == null ? l.addEntry : l.editEntry),
          actions: [
            if (entry != null)
              IconButton(
                tooltip: l.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: _saving ? null : () => _delete(entry),
              ),
          ],
        ),
        body: Form(
          key: _form,
          onChanged: () => setState(() {}),
          child: PageBody(
            children: [
              Text(widget.person.name, style: context.text.titleLarge),
              const SizedBox(height: 12),
              Card(
                clipBehavior: Clip.antiAlias,
                child: RadioGroup<EntryKind>(
                  groupValue: _kind,
                  onChanged: (v) => setState(() => _kind = v!),
                  child: Column(
                    children: [
                      RadioListTile(
                        value: EntryKind.gave,
                        secondary: const Icon(Icons.arrow_upward),
                        title: Text(l.iGave),
                        subtitle: Text(l.iGaveHint),
                      ),
                      const Divider(height: 1),
                      RadioListTile(
                        value: EntryKind.received,
                        secondary: const Icon(Icons.arrow_downward),
                        title: Text(l.iReceived),
                        subtitle: Text(l.iReceivedHint),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                key: const ValueKey('entry-amount'),
                controller: _amount,
                autofocus: entry == null,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textDirection: TextDirection.ltr,
                style: context.text.headlineSmall,
                decoration: InputDecoration(
                  labelText: '${l.amount} ($currency)',
                ),
                validator: (v) {
                  final error = parseAmount(v ?? '').error;
                  return error == null ? null : amountErrorText(l, error);
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                key: const ValueKey('entry-date'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.today_outlined),
                title: Text(l.date),
                subtitle: Text(formatDay(_day, locale)),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () async {
                  final last = _initialDay > _today ? _initialDay : _today;
                  final d = await _pick(_day, minDay, last);
                  if (d != null) setState(() => _day = d);
                },
              ),
              ListTile(
                key: const ValueKey('entry-due'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_outlined),
                title: Text(l.dueDateOptional),
                subtitle: Text(
                  _dueDay == null
                      ? l.noDueDate
                      : _dueInvalid
                      ? '${formatDay(_dueDay!, locale)}\n${l.dueBeforeDate}'
                      : formatDay(_dueDay!, locale),
                  style: _dueInvalid
                      ? TextStyle(color: context.colors.error)
                      : null,
                ),
                trailing: _dueDay == null
                    ? const Icon(Icons.edit_outlined)
                    : IconButton(
                        tooltip: l.clearDueDate,
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _dueDay = null),
                      ),
                onTap: () async {
                  final d = await _pick(_dueDay ?? _today, _day, maxDay);
                  if (d != null) setState(() => _dueDay = d);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('entry-note'),
                controller: _note,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l.noteOptional),
                validator: (v) => (v ?? '').trim().length > maxNoteLength
                    ? l.tooLong(maxNoteLength)
                    : null,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(l.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
