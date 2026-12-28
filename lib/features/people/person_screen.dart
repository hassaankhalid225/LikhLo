import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/router.dart';
import '../../core/ui.dart';
import '../../data/database.dart';
import '../../domain/ledger.dart';
import '../reminder/reminder_sheet.dart';

class PersonScreen extends ConsumerWidget {
  const PersonScreen(this.personId, {super.key});
  final int personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final person = ref.watch(personProvider(personId));
    final entries = ref.watch(entriesProvider(personId));
    if (person.hasError || entries.hasError) {
      return Scaffold(
        appBar: AppBar(),
        body: LoadError(
          onRetry: () {
            ref.invalidate(personProvider(personId));
            ref.invalidate(entriesProvider(personId));
          },
        ),
      );
    }
    if (!person.hasValue || !entries.hasValue) {
      return Scaffold(appBar: AppBar(), body: const LoadingState());
    }
    final p = person.value;
    if (p == null) {
      // After deleting, this page is still sliding away: show nothing then.
      final leaving = ModalRoute.of(context)?.isCurrent == false;
      return leaving
          ? Scaffold(appBar: AppBar())
          : MissingPage(context.l10n.personNotFound);
    }
    return _PersonView(p, entries.requireValue);
  }
}

class _PersonView extends ConsumerWidget {
  const _PersonView(this.person, this.entries);
  final Person person;
  final List<Entry> entries;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final ok = await confirm(
      context,
      title: l.deletePersonTitle(person.name),
      body: l.deletePersonBody(entries.length),
      action: l.delete,
      destructive: true,
    );
    if (!ok) return;
    try {
      final ledger = ref.read(ledgerProvider);
      router.pop();
      await ledger.deletePerson(person.id);
      showMessage(messenger, l.personDeleted(person.name));
    } on Exception {
      showMessage(messenger, l.errorGeneric);
    }
  }

  Future<void> _settle(BuildContext context, WidgetRef ref, int balance) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final amount = ref.money(balance);
    final ok = await confirm(
      context,
      title: l.settleTitle(person.name),
      body: balance > 0 ? l.settleBodyGet(amount) : l.settleBodyGive(amount),
      action: l.settleUp,
    );
    if (!ok) return;
    try {
      final ledger = ref.read(ledgerProvider);
      final id = await ledger.settleUp(person.id);
      showMessage(
        messenger,
        l.settledDone,
        action: id == null
            ? null
            : SnackBarAction(
                label: l.undo,
                onPressed: () => ledger.deleteEntry(id),
              ),
      );
    } on Exception {
      showMessage(messenger, l.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lines = withRunningBalance(entries);
    final balance = lines.isEmpty ? 0 : lines.last.balanceAfter;
    final settled = balance == 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(person.name),
        actions: [
          IconButton(
            tooltip: l.editPerson,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(Routes.editPerson(person.id)),
          ),
          IconButton(
            tooltip: l.deletePerson,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      bottomNavigationBar: _AddEntryBar(person.id),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.list(
                  children: [
                    Card(
                      elevation: 0,
                      color: context.colors.surfaceContainerHigh,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BalanceText(balance, large: true),
                            if (person.phone case final phone?) ...[
                              const SizedBox(height: 12),
                              _Detail(
                                Icons.phone_outlined,
                                '\u2066$phone\u2069',
                              ),
                            ],
                            if (person.note case final note?) ...[
                              const SizedBox(height: 8),
                              _Detail(Icons.notes, note),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (!settled) ...[
                          FilledButton.tonalIcon(
                            style: _actionSize,
                            onPressed: () => _settle(context, ref, balance),
                            icon: const Icon(Icons.done_all),
                            label: Text(l.settleUp),
                          ),
                          FilledButton.tonalIcon(
                            style: _actionSize,
                            onPressed: () =>
                                showReminderSheet(context, person, balance),
                            icon: const Icon(Icons.message_outlined),
                            label: Text(l.reminder),
                          ),
                        ],
                        if (entries.isNotEmpty)
                          FilledButton.tonalIcon(
                            style: _actionSize,
                            onPressed: () =>
                                context.push(Routes.statement(person.id)),
                            icon: const Icon(Icons.picture_as_pdf_outlined),
                            label: Text(l.statement),
                          ),
                      ],
                    ),
                    if (entries.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Semantics(
                          header: true,
                          child: Text(
                            l.history,
                            style: context.text.titleLarge,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (entries.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: l.emptyEntriesTitle,
                    body: l.emptyEntriesBody,
                  ),
                )
              else
                SliverList.separated(
                  itemCount: lines.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, indent: 16, endIndent: 16),
                  // Newest first.
                  itemBuilder: (_, i) =>
                      _EntryTile(lines[lines.length - 1 - i]),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  static final _actionSize = FilledButton.styleFrom(
    minimumSize: const Size(64, 48),
    padding: const EdgeInsets.symmetric(horizontal: 16),
  );
}

class _Detail extends StatelessWidget {
  const _Detail(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(child: Icon(icon, size: 20)),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: context.text.bodyLarge)),
    ],
  );
}

class _AddEntryBar extends StatelessWidget {
  const _AddEntryBar(this.personId);
  final int personId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget button(EntryKind kind, IconData icon, String label) =>
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size(64, 56)),
          onPressed: () => context.push(Routes.newEntry(personId, kind)),
          icon: Icon(icon),
          label: Text(label),
        );
    final gave = button(EntryKind.gave, Icons.arrow_upward, l.iGave);
    final received = button(
      EntryKind.received,
      Icons.arrow_downward,
      l.iReceived,
    );
    final stacked = MediaQuery.textScalerOf(context).scale(16) > 22;
    return Material(
      color: context.colors.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: stacked
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [gave, const SizedBox(height: 8), received],
                )
              : Row(
                  children: [
                    Expanded(child: gave),
                    const SizedBox(width: 12),
                    Expanded(child: received),
                  ],
                ),
        ),
      ),
    );
  }
}

class _EntryTile extends ConsumerWidget {
  const _EntryTile(this.line);
  final RunningLine<Entry> line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final e = line.line;
    final gave = e.kind == EntryKind.gave;
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final side = sideOf(line.balanceAfter);
    return InkWell(
      onTap: () => context.push(Routes.editEntry(e.personId, e.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: CircleAvatar(
                backgroundColor: context.colors.secondaryContainer,
                foregroundColor: context.colors.onSecondaryContainer,
                child: Icon(gave ? Icons.arrow_upward : Icons.arrow_downward),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      children: [
                        Text(
                          gave ? l.iGave : l.iReceived,
                          style: context.text.titleMedium,
                        ),
                        Text(
                          ref.money(e.amountPaisa),
                          style: context.text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    [
                      formatDay(e.day, locale),
                      if (e.isSettlement) l.settlementLabel,
                    ].join(' · '),
                    style: muted,
                  ),
                  if (e.note case final note?)
                    Text(note, style: context.text.bodyLarge),
                  if (e.dueDay case final due?)
                    Row(
                      children: [
                        ExcludeSemantics(
                          child: Icon(
                            Icons.event_outlined,
                            size: 16,
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            l.dueOn(formatDay(due, locale)),
                            style: muted,
                          ),
                        ),
                      ],
                    ),
                  Text(
                    side == BalanceSide.settled
                        ? l.balanceAfterSettled
                        : l.balanceAfter(
                            sideLabel(l, side),
                            ref.money(line.balanceAfter),
                          ),
                    style: context.text.bodyMedium?.copyWith(
                      color: sideColor(context, side),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
