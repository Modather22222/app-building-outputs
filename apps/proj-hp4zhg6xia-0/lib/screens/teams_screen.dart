import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import '../sheets.dart';
import '../widgets.dart';

class TeamsScreen extends StatefulWidget {
  const TeamsScreen({super.key});

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  final TextEditingController _searchController = TextEditingController();
  Sport? _sport;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _sport = null;
    });
  }

  String _subtitleFor(AppState state, Team team) {
    if (team.isPlayer) {
      return 'التصنيف العالمي #${team.ranking ?? '-'}';
    }
    final rank = state.standingRankFor(team.id, team.sport);
    final row = state.standingFor(team.id, team.sport);
    if (rank == null || row == null) return '—';
    return 'المركز $rank • ${row.points} نقطة';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final teams = state.filteredTeams(_sport, _query);

    return Scaffold(
      appBar: AppBar(title: const Text('الفرق واللاعبون')),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'تعرّف على الفرق واللاعبين وتابع من تحب.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن فريق أو لاعب',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              onPressed: _clearSearch,
                              tooltip: 'مسح البحث',
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SportFilterBar(
              selected: _sport,
              onChanged: (sport) => setState(() => _sport = sport),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          if (teams.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'لا توجد نتائج مطابقة',
                message: 'جرّب تعديل البحث أو اختيار رياضة أخرى.',
                actionLabel: 'عرض كل الفرق',
                actionIcon: Icons.restart_alt_rounded,
                onAction: _resetFilters,
              ),
            )
          else
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 960
                        ? 4
                        : constraints.maxWidth >= 660
                            ? 3
                            : 2;
                    const spacing = 12.0;
                    final cardWidth =
                        (constraints.maxWidth - spacing * (columns - 1)) /
                            columns;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        for (final team in teams)
                          SizedBox(
                            width: cardWidth,
                            child: TeamCard(
                              team: team,
                              subtitle: _subtitleFor(state, team),
                              isFavorite: state.isTeamFavorite(team.id),
                              onTap: () =>
                                  showTeamDetailsSheet(context, team.id),
                              onToggleFavorite: () {
                                state.toggleFavoriteTeam(team.id);
                                HapticFeedback.selectionClick();
                              },
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}
