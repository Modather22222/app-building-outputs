import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import '../sheets.dart';
import '../widgets.dart';
import 'match_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.onExplore});

  final VoidCallback onExplore;

  void _openMatch(BuildContext context, SportsMatch match) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MatchDetailsScreen(matchId: match.id),
      ),
    );
  }

  void _toggleMatch(AppState state, SportsMatch match) {
    state.toggleFavoriteMatch(match.id);
    HapticFeedback.selectionClick();
  }

  void _toggleTeam(AppState state, Team team) {
    state.toggleFavoriteTeam(team.id);
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final matches = state.favoriteMatches;
    final teams = state.favoriteTeams;
    final isEmpty = matches.isEmpty && teams.isEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: isEmpty
          ? _EmptyFavorites(onExplore: onExplore)
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'تابع مبارياتك وفرقك المفضلة من مكان واحد.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (matches.isNotEmpty) ...[
                  const SectionHeader(
                    title: 'مباريات تتابعها',
                    icon: Icons.bookmark_rounded,
                  ),
                  for (final match in matches)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: MatchCard(
                        match: match,
                        isFavorite: true,
                        onToggleFavorite: () => _toggleMatch(state, match),
                        onTap: () => _openMatch(context, match),
                      ),
                    ),
                ] else ...[
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: InlineNotice(
                      icon: Icons.event_note_rounded,
                      text:
                          'لم تحفظ أي مباراة بعد. تصفح المباريات وأضف ما يهمك لمتابعته.',
                      actionLabel: 'تصفح المباريات',
                      onAction: onExplore,
                    ),
                  ),
                ],
                if (teams.isNotEmpty) ...[
                  const SectionHeader(
                    title: 'الفرق واللاعبون المفضلون',
                    icon: Icons.star_rounded,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        for (final team in teams)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _FavoriteTeamTile(
                              team: team,
                              onTap: () =>
                                  showTeamDetailsSheet(context, team.id),
                              onToggleFavorite: () => _toggleTeam(state, team),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: EmptyState(
                icon: Icons.star_outline_rounded,
                title: 'مفضلتك فارغة حالياً',
                message:
                    'أضف المباريات والفرق التي تهمك لتتابعها بسرعة من هنا.',
                actionLabel: 'استكشف المباريات',
                actionIcon: Icons.explore_rounded,
                onAction: onExplore,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FavoriteTeamTile extends StatelessWidget {
  const _FavoriteTeamTile({
    required this.team,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Team team;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(18);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: radius,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              TeamBadge(team: team, size: 44, showShadow: false),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      team.isPlayer
                          ? '${team.flag ?? ''} ${team.city} • التصنيف #${team.ranking ?? '-'}'
                              .trim()
                          : '${team.city} • ${team.sport.label}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onToggleFavorite,
                tooltip: 'إزالة من المفضلة',
                icon: Icon(Icons.star_rounded, color: scheme.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
