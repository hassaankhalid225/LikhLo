import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/router.dart';
import '../../core/ui.dart';
import '../../data/ledger_repository.dart';
import '../../domain/day.dart';
import 'due_groups.dart';

class DueScreen extends ConsumerWidget {
  const DueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final today = epochDay(ref.watch(clockProvider)());
    return Scaffold(
      appBar: AppBar(title: Text(l.dueDates)),
      body: ref
          .watch(duesProvider)
          .when(
            loading: () => const LoadingState(),
            error: (_, _) =>
                LoadError(onRetry: () => ref.invalidate(duesProvider)),
            data: (dues) {
              if (dues.isEmpty) {
                return Center(
                  child: SingleChildScrollView(
                    child: EmptyState(
                      icon: Icons.event_available_outlined,
                      title: l.emptyDueTitle,
                      body: l.emptyDueBody,
                    ),
                  ),
                );
              }
              final groups = groupDues(dues, today);
              return PageBody(
                children: [
                  Notice(text: l.dueExplain),
                  for (final g in DueGroup.values)
                    if (groups[g] case final items?) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 20, bottom: 4),
                        child: Semantics(
                          header: true,
                          child: Row(
                            children: [
                              if (g == DueGroup.overdue) ...[
                                Icon(
                                  Icons.event_busy,
                                  color: context.colors.error,
                                ),
                                const SizedBox(width: 8),
                              ],
                              Expanded(
                                child: Text(switch (g) {
                                  DueGroup.overdue => l.overdue,
                                  DueGroup.today => l.dueToday,
                                  DueGroup.soon => l.dueSoon,
                                  DueGroup.later => l.dueLater,
                                }, style: context.text.titleLarge),
                              ),
                            ],
                          ),
                        ),
                      ),
                      for (final d in items) _DueTile(d, today),
                    ],
                ],
              );
            },
          ),
    );
  }
}

class _DueTile extends ConsumerWidget {
  const _DueTile(this.item, this.today);
  final DueItem item;
  final int today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final entry = item.due.line;
    final days = item.dueDay - today;
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return InkWell(
      onTap: () => context.push(Routes.person(item.person.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.person.name, style: context.text.titleMedium),
                  Text(l.dueOn(formatDay(item.dueDay, locale)), style: muted),
                  if (days != 0)
                    Text(
                      days < 0 ? l.overdueBy(-days) : l.dueIn(days),
                      style: days < 0
                          ? muted?.copyWith(color: context.colors.error)
                          : muted,
                    ),
                  if (item.due.outstandingPaisa < entry.amountPaisa)
                    Text(
                      l.partOf(
                        ref.money(item.due.outstandingPaisa),
                        ref.money(entry.amountPaisa),
                      ),
                      style: muted,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: BalanceText(item.signedOutstanding),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
