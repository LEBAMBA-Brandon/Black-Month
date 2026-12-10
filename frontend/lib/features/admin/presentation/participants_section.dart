import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/admin_models.dart';
import 'admin_controller.dart';
import 'admin_strings.dart';

/// Liste des participants : recherche (nom, email exact, billet), filtre
/// par statut, pagination. Tableau sur grand écran, cartes sur téléphone.
/// Les emails ne sont jamais affichés en clair (section 10).
class ParticipantsSection extends ConsumerStatefulWidget {
  const ParticipantsSection({super.key});

  @override
  ConsumerState<ParticipantsSection> createState() =>
      _ParticipantsSectionState();
}

class _ParticipantsSectionState extends ConsumerState<ParticipantsSection> {
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;
  ParticipantQuery _query = const ParticipantQuery();

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// Recherche 400 ms après la dernière frappe (pas une requête par touche).
  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        setState(() => _query = _query.copyWith(search: value, page: 1));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final AsyncValue<ParticipantPage> page = ref.watch(
      participantsPageProvider(_query),
    );

    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(s.participantsTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: _search,
              onChanged: _onSearch,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: s.searchHint,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                ChoiceChip(
                  label: Text(s.allStatuses),
                  selected: _query.status == null,
                  onSelected: (_) => setState(
                    () => _query = _query.copyWith(clearStatus: true, page: 1),
                  ),
                ),
                for (final ParticipantStatus status in ParticipantStatus.values)
                  ChoiceChip(
                    label: Text(s.participantStatus(status)),
                    selected: _query.status == status,
                    onSelected: (_) => setState(
                      () => _query = _query.copyWith(status: status, page: 1),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: switch (page) {
                AsyncData<ParticipantPage>(:final ParticipantPage value) =>
                  _ParticipantList(
                    key: ValueKey<ParticipantQuery>(_query),
                    page: value,
                    onPage: (int p) =>
                        setState(() => _query = _query.copyWith(page: p)),
                  ),
                AsyncError<ParticipantPage>(:final Object error) =>
                  AppErrorView(
                    error: error,
                    onRetry: () =>
                        ref.invalidate(participantsPageProvider(_query)),
                  ),
                _ => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ParticipantList extends StatelessWidget {
  const _ParticipantList({super.key, required this.page, required this.onPage});

  final ParticipantPage page;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    if (page.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          s.noParticipants,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
      );
    }
    final bool table = WindowSize.of(context) == WindowSize.expanded;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (table)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingTextStyle: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              columns: <DataColumn>[
                DataColumn(label: Text(s.colName)),
                DataColumn(label: Text(s.colEmail)),
                DataColumn(label: Text(s.colStatus)),
                DataColumn(label: Text(s.colTicket)),
                DataColumn(label: Text(s.colGames), numeric: true),
                DataColumn(label: Text(s.colBest), numeric: true),
                DataColumn(label: Text(s.colPlayTime), numeric: true),
              ],
              rows: <DataRow>[
                for (final Participant p in page.items)
                  DataRow(
                    cells: <DataCell>[
                      DataCell(Text('${p.firstName} ${p.lastName}')),
                      DataCell(Text(p.emailMasked)),
                      DataCell(_StatusChip(status: p.status)),
                      DataCell(Text(p.ticketNumber ?? '—')),
                      DataCell(Text('${p.plays}')),
                      DataCell(Text(s.number(p.bestScore))),
                      DataCell(Text(s.duration(p.playTime))),
                    ],
                  ),
              ],
            ),
          )
        else
          for (final Participant p in page.items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                child: Text(p.firstName.isEmpty ? '?' : p.firstName[0]),
              ),
              title: Text('${p.firstName} ${p.lastName}'),
              subtitle: Text(
                <String>[
                  p.emailMasked,
                  ?p.ticketNumber,
                  s.labelValue(s.colBest, s.number(p.bestScore)),
                ].join(' · '),
              ),
              trailing: _StatusChip(status: p.status),
            ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                s.pageOf(page.page, page.lastPage, page.total),
                style: theme.textTheme.labelMedium,
              ),
            ),
            IconButton(
              tooltip: s.previousPage,
              onPressed: page.page > 1 ? () => onPage(page.page - 1) : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            IconButton(
              tooltip: s.nextPage,
              onPressed: page.page < page.lastPage
                  ? () => onPage(page.page + 1)
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final ParticipantStatus status;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final StatusColors colors = context.statusColors;
    final (Color bg, Color fg) = switch (status) {
      ParticipantStatus.verified => (colors.success, colors.onSuccess),
      ParticipantStatus.pending => (colors.warning, colors.onWarning),
      ParticipantStatus.waitlisted => (
        theme.colorScheme.tertiaryContainer,
        theme.colorScheme.onTertiaryContainer,
      ),
      ParticipantStatus.disabled => (colors.danger, colors.onDanger),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          context.s.participantStatus(status),
          style: theme.textTheme.labelSmall?.copyWith(
            color: fg,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
