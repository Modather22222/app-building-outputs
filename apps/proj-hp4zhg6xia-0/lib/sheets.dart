import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

Future<String?> showResultsSheet(
  BuildContext context, {
  Sport? sport,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      snap: true,
      snapSizes: const [0.82, 0.94],
      builder: (context, scrollController) => _ResultsSheet(
        sport: sport,
        scrollController: scrollController,
      ),
    ),
  );
}

Future<void> showTeamDetailsSheet(BuildContext context, String teamId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      snap: true,
      snapSizes: const [0.78, 0.94],
      builder: (context, scrollController) => _TeamDetailsSheet(
        teamId: teamId,
        scrollController: scrollController,
      ),
    ),
  );
}

String _resultsLabel(int count) {
  if (count == 1) return 'نتيجة واحدة';
  if (count == 2) return 'نتيجتان';
  if (count >= 3 && count <= 10) return '$count نتائج';
  return '$count نتيجة';
}

class _ResultsSheet extends StatelessWidget {
  const _ResultsSheet({required this.sport, required this.scrollController});

  final Sport? sport;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final matches = state.matchesByStatus(sport, MatchStatus.finished);

    return Material(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: ListView(
        controller: scrollController,
        padding: EdgeInsets.fromLTRB(
          16,
          10,
          16,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.outlineVariant,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('كل النتائج', style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 2),
                    Text(
                      '${sport?.label ?? 'جميع الرياضات'} • ${_resultsLabel(matches.length)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: 'إغلاق',
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (matches.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: InlineNotice(
                icon: Icons.sports_score_outlined,
                text: 'لا توجد نتائج منتهية لهذه الرياضة بعد.',
              ),
            )
          else
            for (final match in matches)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MatchCard(
                  match: match,
                  isFavorite: state.isMatchFavorite(match.id),
                  onToggleFavorite: () {
                    state.toggleFavoriteMatch(match.id);
                    HapticFeedback.selectionClick();
                  },
                  onTap: () => Navigator.of(context).pop(match.id),
                ),
              ),
        ],
      ),
    );
  }
}

class _TeamDetailsSheet extends StatelessWidget {
  const _TeamDetailsSheet({
    required this.teamId,
    required this.scrollController,
  });

  final String teamId;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final team = state.team(teamId);
    final isPlayer = team.isPlayer;
    final isFavorite = state.isTeamFavorite(teamId);
    final rank = isPlayer
        ? team.ranking
        : state.standingRankFor(teamId, team.sport);
    final standing =
        isPlayer ? null : state.standingFor(teamId, team.sport);
    final nextMatch = state.nextMatchFor(teamId);

    return Material(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: ListView(
        controller: scrollController,
        padding: EdgeInsets.fromLTRB(
          20,
          10,
          20,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.outlineVariant,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TeamBadge(team: team, size: 72),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.name,
                      style: theme.textTheme.headlineSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isPlayer
                          ? '${team.flag ?? ''} ${team.city} • ${team.sport.label}'
                              .trim()
                          : '${team.city} • ${team.sport.label}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: 'إغلاق',
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _FactsWrap(team: team, rank: rank),
          if (!isPlayer && standing != null) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _StatPill(label: 'المركز', value: '${rank ?? '-'}'),
                _StatPill(label: 'لعب', value: '${standing.played}'),
                _StatPill(label: 'فوز', value: '${standing.won}'),
                if (standing.drawn > 0)
                  _StatPill(label: 'تعادل', value: '${standing.drawn}'),
                _StatPill(label: 'خسارة', value: '${standing.lost}'),
                _StatPill(label: 'النقاط', value: '${standing.points}'),
                _StatPill(
                  label: 'الفارق',
                  value: standing.difference > 0
                      ? '+${standing.difference}'
                      : '${standing.difference}',
                ),
              ],
            ),
            const SizedBox(height: 12),
            _FormRow(form: standing.form),
          ],
          const SizedBox(height: 22),
          Text(
            team.highlightsLabel,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                for (var i = 0; i < team.players.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == team.players.length - 1 ? 0 : 10,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            size: 16,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            team.players[i],
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (nextMatch != null) ...[
            const SizedBox(height: 22),
            Text(
              nextMatch.isLive ? 'مباراة جارية الآن' : 'المباراة القادمة',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            _NextMatchCard(match: nextMatch),
          ],
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                state.toggleFavoriteTeam(teamId);
                HapticFeedback.selectionClick();
              },
              style: isFavorite
                  ? FilledButton.styleFrom(
                      backgroundColor: scheme.secondaryContainer,
                      foregroundColor: scheme.onSecondaryContainer,
                    )
                  : null,
              icon: Icon(
                isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
              ),
              label: Text(
                isFavorite
                    ? 'إزالة من المفضلة'
                    : isPlayer
                        ? 'متابعة اللاعب'
                        : 'متابعة الفريق',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FactsWrap extends StatelessWidget {
  const _FactsWrap({required this.team, required this.rank});

  final Team team;
  final int? rank;

  @override
  Widget build(BuildContext context) {
    final List<(IconData, String, String)> facts = team.isPlayer
        ? [
            (
              Icons.public_rounded,
              'الدولة',
              '${team.flag ?? ''} ${team.city}'.trim(),
            ),
            (
              Icons.emoji_events_outlined,
              'التصنيف العالمي',
              rank == null ? '-' : '#$rank',
            ),
            (
              Icons.stars_rounded,
              'نقاط التصنيف',
              formatCount(team.rankingPoints ?? 0),
            ),
            (Icons.cake_outlined, 'الميلاد', '${team.founded}'),
          ]
        : [
            (Icons.location_city_outlined, 'المدينة', team.city),
            (Icons.sports_outlined, 'المدرب', team.coach),
            (Icons.calendar_month_outlined, 'التأسيس', '${team.founded}'),
            (Icons.stadium_outlined, 'الملعب', team.venue),
          ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final fact in facts)
              SizedBox(
                width: tileWidth,
                child: _FactTile(
                  icon: fact.$1,
                  label: fact.$2,
                  value: fact.$3,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FactTile extends StatelessWidget {
  const _FactTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: scheme.onSurfaceVariant),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _FormRow extends StatelessWidget {
  const _FormRow({required this.form});

  final List<FormResult> form;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 8,
      children: [
        Text(
          'آخر 5 مباريات',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < form.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              _FormDot(result: form[i]),
            ],
          ],
        ),
      ],
    );
  }
}

class _FormDot extends StatelessWidget {
  const _FormDot({required this.result});

  final FormResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (background, foreground) = switch (result) {
      FormResult.win => (
          Color.alphaBlend(
            successColor(context).withValues(alpha: 0.16),
            scheme.surfaceContainerHigh,
          ),
          successColor(context),
        ),
      FormResult.draw => (
          Color.alphaBlend(
            warningColor(context).withValues(alpha: 0.16),
            scheme.surfaceContainerHigh,
          ),
          warningColor(context),
        ),
      FormResult.loss => (scheme.errorContainer, scheme.onErrorContainer),
    };
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Text(
        result.letter,
        textScaler: TextScaler.noScaling,
        style: theme.textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _NextMatchCard extends StatelessWidget {
  const _NextMatchCard({required this.match});

  final SportsMatch match;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final home = state.team(match.homeTeamId);
    final away = state.team(match.awayTeamId);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SportTag(sport: match.sport),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  match.competition,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (match.isLive) const LiveBadge(),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: _MiniTeam(team: home)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: match.isLive
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.sensors_rounded,
                            size: 16,
                            color: scheme.error,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'الآن',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.error,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            match.timeLabel,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            match.dayLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
              ),
              Expanded(child: _MiniTeam(team: away, alignEnd: true)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniTeam extends StatelessWidget {
  const _MiniTeam({required this.team, this.alignEnd = false});

  final Team team;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badge = TeamBadge(team: team, size: 34, showShadow: false);
    final name = Expanded(
      child: Text(
        team.name,
        textAlign: alignEnd ? TextAlign.end : TextAlign.start,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
          height: 1.2,
        ),
      ),
    );
    return Row(
      children: alignEnd
          ? [name, const SizedBox(width: 8), badge]
          : [badge, const SizedBox(width: 8), name],
    );
  }
}
