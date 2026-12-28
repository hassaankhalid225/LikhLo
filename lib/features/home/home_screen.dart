import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/router.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/ledger_repository.dart';
import '../../domain/day.dart';
import '../../domain/ledger.dart';
import '../due/due_groups.dart';
import 'people_filter.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _search = TextEditingController();
  PeopleFilter _filter = PeopleFilter.all;
  PeopleSort _sort = PeopleSort.recent;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final people = ref.watch(peopleProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.appTitle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: l.dueDates,
            icon: const Icon(Icons.event_outlined),
            onPressed: () => context.push(Routes.due),
          ),
          IconButton(
            tooltip: l.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.settings),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.newPerson),
        icon: const Icon(Icons.person_add_alt_1),
        label: Text(l.addPerson),
      ),
      body: people.when(
        loading: () => const LoadingState(),
        error: (_, _) =>
            LoadError(onRetry: () => ref.invalidate(peopleProvider)),
        data: _content,
      ),
    );
  }

  Widget _content(List<PersonSummary> all) {
    final l = context.l10n;
    final shown = arrangePeople(
      all,
      query: _search.text,
      filter: _filter,
      sort: _sort,
    );
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverList.list(
                children: [
                  _SummaryCard(Totals.of(all)),
                  const _DueBanner(),
                  if (all.isNotEmpty) ..._controls(),
                ],
              ),
            ),
            if (all.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.menu_book_outlined,
                  title: l.emptyPeopleTitle,
                  body: l.emptyPeopleBody,
                ),
              )
            else if (shown.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.search_off,
                  title: l.noMatches,
                  action: OutlinedButton(
                    onPressed: () => setState(() {
                      _search.clear();
                      _filter = PeopleFilter.all;
                    }),
                    child: Text(l.showAll),
                  ),
                ),
              )
            else
              SliverList.separated(
                itemCount: shown.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, indent: 16, endIndent: 16),
                itemBuilder: (_, i) => _PersonTile(shown[i]),
              ),
            // Room for the button and the navigation bar.
            SliverToBoxAdapter(
              child: SizedBox(
                height: 96 + MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _controls() {
    final l = context.l10n;
    return [
      const SizedBox(height: 16),
      TextField(
        controller: _search,
        onChanged: (_) => setState(() {}),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          labelText: l.searchPeople,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _search.text.isEmpty
              ? null
              : IconButton(
                  tooltip: l.clearSearch,
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(_search.clear),
                ),
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final f in PeopleFilter.values)
            ChoiceChip(
              label: Text(switch (f) {
                PeopleFilter.all => l.filterAll,
                PeopleFilter.get => l.filterGet,
                PeopleFilter.give => l.filterGive,
                PeopleFilter.settled => l.filterSettled,
              }),
              selected: _filter == f,
              onSelected: (_) => setState(() => _filter = f),
            ),
          PopupMenuButton<PeopleSort>(
            tooltip: l.sort,
            initialValue: _sort,
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => [
              for (final s in PeopleSort.values)
                PopupMenuItem(value: s, child: Text(_sortLabel(s))),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.sort, size: 20),
                  const SizedBox(width: 6),
                  Flexible(child: Text(_sortLabel(_sort))),
                ],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
    ];
  }

  String _sortLabel(PeopleSort s) => switch (s) {
    PeopleSort.recent => context.l10n.sortRecent,
    PeopleSort.name => context.l10n.sortName,
    PeopleSort.amount => context.l10n.sortAmount,
  };
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard(this.totals);
  final Totals totals;

  @override
  Widget build(BuildContext context) {
    final colors = LedgerColors.of(context);
    final get = _TotalTile(
      side: BalanceSide.get,
      amount: totals.get,
      background: colors.getContainer,
    );
    final give = _TotalTile(
      side: BalanceSide.give,
      amount: totals.give,
      background: colors.giveContainer,
    );
    final stacked =
        MediaQuery.textScalerOf(context).scale(16) > 22 ||
        MediaQuery.sizeOf(context).width < 330;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stacked) ...[
          get,
          const SizedBox(height: 12),
          give,
        ] else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: get),
                const SizedBox(width: 12),
                Expanded(child: give),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          color: context.colors.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.netBalance,
                    style: context.text.titleMedium,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: BalanceText(totals.net),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TotalTile extends ConsumerWidget {
  const _TotalTile({
    required this.side,
    required this.amount,
    required this.background,
  });
  final BalanceSide side;
  final int amount;
  final Color background;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = sideColor(context, side);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(sideIcon(side), size: 20, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    sideLabel(context.l10n, side),
                    style: context.text.titleSmall?.copyWith(color: color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                ref.money(amount),
                maxLines: 1,
                softWrap: false,
                style: context.text.headlineSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Overdue and upcoming amounts, shown only when something is due.
class _DueBanner extends ConsumerWidget {
  const _DueBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dues = ref.watch(duesProvider).value ?? const [];
    if (dues.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    final groups = groupDues(dues, epochDay(ref.watch(clockProvider)()));
    final overdue = groups[DueGroup.overdue] ?? const [];
    final upcoming = [
      for (final g in DueGroup.values)
        if (g != DueGroup.overdue) ...?groups[g],
    ];
    Widget line(String label, List<DueItem> items) {
      final get = items.fold(
        0,
        (n, d) => d.signedOutstanding > 0 ? n + d.signedOutstanding : n,
      );
      final give = items.fold(
        0,
        (n, d) => d.signedOutstanding < 0 ? n + d.signedOutstanding : n,
      );
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(label, style: context.text.titleSmall)),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 16,
                runSpacing: 4,
                children: [
                  if (get != 0) BalanceText(get),
                  if (give != 0) BalanceText(give),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(Routes.due),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      overdue.isEmpty ? Icons.event_outlined : Icons.event_busy,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(l.dueDates, style: context.text.titleMedium),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
                if (overdue.isNotEmpty) line(l.overdue, overdue),
                if (upcoming.isNotEmpty) line(l.upcoming, upcoming),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile(this.summary);
  final PersonSummary summary;

  @override
  Widget build(BuildContext context) {
    final p = summary.person;
    final last = summary.lastDay;
    return InkWell(
      onTap: () => context.push(Routes.person(p.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            ExcludeSemantics(
              child: CircleAvatar(
                child: Text(p.name.characters.first.toUpperCase()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: context.text.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    last == null
                        ? context.l10n.emptyEntriesTitle
                        : formatDay(
                            last,
                            Localizations.localeOf(context).languageCode,
                          ),
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: BalanceText(summary.balance),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
