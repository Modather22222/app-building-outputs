import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../sheets.dart';
import '../widgets.dart';

class StandingsScreen extends StatefulWidget {
  const StandingsScreen({super.key});

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends State<StandingsScreen> {
  Sport _sport = Sport.football;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('الترتيب')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Text(
              'تابع ترتيب الفرق وتصنيف اللاعبين في جميع الرياضات.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          SportFilterBar(
            selected: _sport,
            showAll: false,
            onChanged: (sport) {
              if (sport != null) setState(() => _sport = sport);
            },
          ),
          const SizedBox(height: 18),
          if (_sport == Sport.tennis)
            const _TennisRankingView()
          else
            _StandingsView(sport: _sport),
        ],
      ),
    );
  }
}

class _LeaderCard extends StatelessWidget {
  const _LeaderCard({
    required this.team,
    required this.kicker,
    required this.subtitle,
    required this.icon,
  });

  final Team team;
  final String kicker;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimaryContainer;
    final gradientEnd =
        Color.lerp(scheme.primaryContainer, scheme.secondaryContainer, 0.65) ??
            scheme.primaryContainer;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [scheme.primaryContainer, gradientEnd],
        ),
      ),
      child: Row(
        children: [
          TeamBadge(team: team, size: 62),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kicker,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  team.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w900,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 24, color: scheme.primary),
          ),
        ],
      ),
    );
  }
}

class _StandingsView extends StatelessWidget {
  const _StandingsView({required this.sport});

  final Sport sport;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rows = state.standingsFor(sport);
    final leader = rows.isNotEmpty ? state.team(rows.first.teamId) : null;
    final diffLabel = switch (sport) {
      Sport.football => 'فارق الأهداف',
      Sport.basketball => 'فارق النقاط',
      _ => 'فارق الأشواط',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (leader != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _LeaderCard(
              team: leader,
              kicker: 'متصدر ${sport.label}',
              subtitle:
                  '${rows.first.points} نقطة • ${rows.first.won} انتصارات في ${rows.first.played} مباريات',
              icon: Icons.emoji_events_rounded,
            ),
          ),
          const SizedBox(height: 16),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                const _TableHeader(),
                for (var i = 0; i < rows.length; i++)
                  _StandingRowTile(
                    row: rows[i],
                    rank: i + 1,
                    team: state.team(rows[i].teamId),
                    showDivider: i != rows.length - 1,
                    onTap: () => showTeamDetailsSheet(context, rows[i].teamId),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _InfoNote(
            text: 'يُرتّب الجدول حسب النقاط، ثم $diffLabel عند التساوي.',
          ),
        ),
      ],
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w700,
    );
    return Container(
      color: scheme.surfaceContainerHigh,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text('#', textAlign: TextAlign.center, style: style),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text('الفريق', style: style)),
          SizedBox(
            width: 36,
            child: Text(
              'لعب',
              textAlign: TextAlign.center,
              style: style,
              maxLines: 1,
            ),
          ),
          SizedBox(
            width: 46,
            child: Text(
              '+/-',
              textAlign: TextAlign.center,
              style: style,
              maxLines: 1,
            ),
          ),
          SizedBox(
            width: 46,
            child: Text(
              'نقاط',
              textAlign: TextAlign.center,
              style: style,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _StandingRowTile extends StatelessWidget {
  const _StandingRowTile({
    required this.row,
    required this.rank,
    required this.team,
    required this.showDivider,
    required this.onTap,
  });

  final StandingRow row;
  final int rank;
  final Team team;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final podium = rank <= 3;
    final difference = row.difference;
    final differenceColor = difference > 0
        ? scheme.primary
        : difference < 0
            ? scheme.error
            : scheme.onSurfaceVariant;
    final differenceLabel =
        difference > 0 ? '+$difference' : '$difference';

    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: showDivider
              ? Border(
                  bottom: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                )
              : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 30,
              child: Center(
                child: Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: podium
                        ? scheme.primaryContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    '$rank',
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: podium
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Row(
                children: [
                  TeamBadge(team: team, size: 34, showShadow: false),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      team.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 36,
              child: Text(
                '${row.played}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(
              width: 46,
              child: Text(
                differenceLabel,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: differenceColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            SizedBox(
              width: 46,
              child: Text(
                '${row.points}',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TennisRankingView extends StatelessWidget {
  const _TennisRankingView();

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final players = state.tennisRanking;
    final leader = players.isNotEmpty ? players.first : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (leader != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _LeaderCard(
              team: leader,
              kicker: 'المصنف الأول عالمياً',
              subtitle:
                  '${formatCount(leader.rankingPoints ?? 0)} نقطة • ${leader.flag ?? ''} ${leader.city}'
                      .trim(),
              icon: Icons.emoji_events_rounded,
            ),
          ),
          const SizedBox(height: 16),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                const _RankingHeader(),
                for (var i = 0; i < players.length; i++)
                  _RankingRow(
                    player: players[i],
                    rank: i + 1,
                    showDivider: i != players.length - 1,
                    onTap: () => showTeamDetailsSheet(context, players[i].id),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: _InfoNote(
            text: 'يُحدَّث التصنيف العالمي وفق نقاط اللاعب في الجولة الحالية.',
          ),
        ),
      ],
    );
  }
}

class _RankingHeader extends StatelessWidget {
  const _RankingHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w700,
    );
    return Container(
      color: scheme.surfaceContainerHigh,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text('#', textAlign: TextAlign.center, style: style),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text('اللاعب', style: style)),
          SizedBox(
            width: 50,
            child: Text(
              'الحركة',
              textAlign: TextAlign.center,
              style: style,
              maxLines: 1,
            ),
          ),
          SizedBox(
            width: 60,
            child: Text(
              'النقاط',
              textAlign: TextAlign.center,
              style: style,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _RankingRow extends StatelessWidget {
  const _RankingRow({
    required this.player,
    required this.rank,
    required this.showDivider,
    required this.onTap,
  });

  final Team player;
  final int rank;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final podium = rank <= 3;
    final trend = player.rankingTrend;
    final trendColor = trend > 0
        ? scheme.primary
        : trend < 0
            ? scheme.error
            : scheme.onSurfaceVariant;
    final trendIcon = trend > 0
        ? Icons.trending_up_rounded
        : trend < 0
            ? Icons.trending_down_rounded
            : Icons.trending_flat_rounded;

    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: showDivider
              ? Border(
                  bottom: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                )
              : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 30,
              child: Center(
                child: Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: podium
                        ? scheme.primaryContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    '$rank',
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: podium
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Row(
                children: [
                  TeamBadge(team: player, size: 36, showShadow: false),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          player.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${player.flag ?? ''} ${player.city}'.trim(),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 50,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(trendIcon, size: 17, color: trendColor),
                    if (trend != 0) ...[
                      const SizedBox(width: 2),
                      Text(
                        '${trend.abs()}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: trendColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 60,
              child: Text(
                formatCount(player.rankingPoints ?? 0),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
