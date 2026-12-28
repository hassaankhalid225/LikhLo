import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/ui.dart';
import '../../data/database.dart';
import '../../domain/day.dart';
import 'statement_data.dart';
import 'statement_renderer.dart';

enum StatementPeriod { all, thisMonth, lastMonth, custom }

/// First and last day of a preset period.
(int, int) periodRange(StatementPeriod period, int today, int? firstEntryDay) {
  final now = dateFromEpochDay(today);
  return switch (period) {
    StatementPeriod.thisMonth => (
      epochDay(DateTime.utc(now.year, now.month)),
      today,
    ),
    StatementPeriod.lastMonth => (
      epochDay(DateTime.utc(now.year, now.month - 1)),
      epochDay(DateTime.utc(now.year, now.month, 0)),
    ),
    _ => (
      firstEntryDay == null || firstEntryDay > today ? today : firstEntryDay,
      today,
    ),
  };
}

class StatementScreen extends ConsumerStatefulWidget {
  const StatementScreen(this.personId, {super.key});
  final int personId;

  @override
  ConsumerState<StatementScreen> createState() => _StatementScreenState();
}

class _StatementScreenState extends ConsumerState<StatementScreen> {
  StatementPeriod _period = StatementPeriod.all;
  int? _from;
  int? _to;
  bool _busy = false;

  Future<int?> _pick(int initial, int last) async {
    final d = await showDatePicker(
      context: context,
      initialDate: dateFromEpochDay(initial),
      firstDate: dateFromEpochDay(minDay),
      lastDate: dateFromEpochDay(last),
    );
    return d == null ? null : epochDay(d);
  }

  Future<void> _create(Person person, StatementData<Entry> data) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final today = epochDay(ref.read(clockProvider)());
    setState(() => _busy = true);
    try {
      final bytes = await StatementRenderer(
        l10n: l,
        person: person,
        data: data,
        currency: ref.read(settingsProvider).currency,
        createdDay: today,
      ).render();
      await ref
          .read(platformFilesProvider)
          .sharePdf(
            bytes,
            'LikhLo_statement_${isoDay(today)}.pdf',
            l.statementTitle,
          );
    } on Object {
      showMessage(messenger, l.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final personValue = ref.watch(personProvider(widget.personId));
    final entriesValue = ref.watch(entriesProvider(widget.personId));
    if (personValue.hasError || entriesValue.hasError) {
      return Scaffold(
        appBar: AppBar(title: Text(l.statement)),
        body: LoadError(
          onRetry: () {
            ref.invalidate(personProvider(widget.personId));
            ref.invalidate(entriesProvider(widget.personId));
          },
        ),
      );
    }
    if (!personValue.hasValue || !entriesValue.hasValue) {
      return Scaffold(
        appBar: AppBar(title: Text(l.statement)),
        body: const LoadingState(),
      );
    }
    final person = personValue.value;
    if (person == null) return MissingPage(l.personNotFound);

    final entries = entriesValue.requireValue;
    final today = epochDay(ref.watch(clockProvider)());
    // Restored entries may lie in the future; "all time" includes them.
    final lastDay = entries.isEmpty || entries.last.day < today
        ? today
        : entries.last.day;
    var (from, to) = periodRange(_period, today, entries.firstOrNull?.day);
    if (_period == StatementPeriod.all) to = lastDay;
    if (_period == StatementPeriod.custom) {
      from = _from ?? from;
      to = _to ?? to;
    }
    final valid = from <= to;
    final data = valid
        ? StatementData<Entry>.build(entries, fromDay: from, toDay: to)
        : null;
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l.statement)),
      body: PageBody(
        children: [
          Text(person.name, style: context.text.titleLarge),
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: Text(l.period, style: context.text.titleMedium),
          ),
          RadioGroup<StatementPeriod>(
            groupValue: _period,
            onChanged: (v) => setState(() => _period = v!),
            child: Column(
              children: [
                for (final p in StatementPeriod.values)
                  RadioListTile(
                    contentPadding: EdgeInsets.zero,
                    value: p,
                    title: Text(switch (p) {
                      StatementPeriod.all => l.periodAll,
                      StatementPeriod.thisMonth => l.periodThisMonth,
                      StatementPeriod.lastMonth => l.periodLastMonth,
                      StatementPeriod.custom => l.periodCustom,
                    }),
                  ),
              ],
            ),
          ),
          if (_period == StatementPeriod.custom) ...[
            ListTile(
              leading: const Icon(Icons.today_outlined),
              title: Text(l.fromDate),
              subtitle: Text(formatDay(from, locale)),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () async {
                final d = await _pick(from, lastDay);
                if (d != null) setState(() => _from = d);
              },
            ),
            ListTile(
              leading: const Icon(Icons.event_outlined),
              title: Text(l.toDate),
              subtitle: Text(formatDay(to, locale)),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () async {
                final d = await _pick(to, lastDay);
                if (d != null) setState(() => _to = d);
              },
            ),
          ],
          const SizedBox(height: 12),
          if (data == null)
            Text(
              l.rangeInvalid,
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.error,
              ),
            )
          else ...[
            Text(
              l.stmtRange(formatDay(from, locale), formatDay(to, locale)),
              style: context.text.bodyLarge,
            ),
            Text(
              l.entriesInPeriod(data.rows.length),
              style: context.text.bodyLarge,
            ),
            const SizedBox(height: 12),
            BalanceText(data.closing, large: true),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy || data == null
                ? null
                : () => _create(person, data),
            icon: _busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.share_outlined),
            label: Text(_busy ? l.creatingPdf : l.createPdf),
          ),
        ],
      ),
    );
  }
}
