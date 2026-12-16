import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'models.dart';

IconData eventIconFor(EventKind kind) => switch (kind) {
      EventKind.goal => Icons.sports_soccer_rounded,
      EventKind.card => Icons.square_rounded,
      EventKind.period => Icons.timer_outlined,
      EventKind.info => Icons.info_outline_rounded,
      EventKind.result => Icons.emoji_events_rounded,
    };

class TeamBadge extends StatelessWidget {
  const TeamBadge({
    super.key,
    required this.team,
    this.size = 48,
    this.showShadow = true,
  });

  final Team team;
  final double size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final foreground = onColorFor(team.color);
    final highlight = Color.lerp(team.color, Colors.white, 0.24) ?? team.color;
    final lowlight = Color.lerp(team.color, Colors.black, 0.16) ?? team.color;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.18),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [highlight, lowlight],
        ),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: team.color.withValues(alpha: 0.24),
                  blurRadius: size * 0.26,
                  offset: Offset(0, size * 0.1),
                ),
              ]
            : null,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          team.shortName,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: foreground,
            fontSize: size * 0.3,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
      ),
    );
  }
}

class SportTag extends StatelessWidget {
  const SportTag({super.key, required this.sport});

  final Sport sport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = sport.accentFor(theme.brightness);
    final background = Color.alphaBlend(
      accent.withValues(alpha: theme.brightness == Brightness.dark ? 0.2 : 0.12),
      scheme.surfaceContainerHigh,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(sport.icon, size: 16, color: accent),
          const SizedBox(width: 6),
          Text(
            sport.shortLabel,
            style: theme.textTheme.labelMedium?.copyWith(
              color: accent,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class LiveBadge extends StatelessWidget {
  const LiveBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: scheme.error.withValues(alpha: 0.35),
                width: 2,
              ),
            ),
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: scheme.error,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'مباشر',
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onErrorContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final MatchStatus status;

  @override
  Widget build(BuildContext context) {
    if (status == MatchStatus.live) return const LiveBadge();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final upcoming = status == MatchStatus.upcoming;
    final background =
        upcoming ? scheme.secondaryContainer : scheme.surfaceContainerHighest;
    final foreground =
        upcoming ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            upcoming
                ? Icons.schedule_rounded
                : Icons.check_circle_outline_rounded,
            size: 15,
            color: foreground,
          ),
          const SizedBox(width: 5),
          Text(
            upcoming ? 'قادمة' : 'انتهت',
            style: theme.textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class SportFilterBar extends StatelessWidget {
  const SportFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
    this.showAll = true,
  });

  final Sport? selected;
  final ValueChanged<Sport?> onChanged;
  final bool showAll;

  void _select(Sport? sport) {
    HapticFeedback.selectionClick();
    onChanged(sport);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (showAll) ...[
            _SportChip(
              label: 'الكل',
              icon: Icons.grid_view_rounded,
              selected: selected == null,
              onTap: () => _select(null),
            ),
            const SizedBox(width: 8),
          ],
          for (var i = 0; i < Sport.values.length; i++) ...[
            _SportChip(
              label: Sport.values[i].label,
              icon: Sport.values[i].icon,
              selected: selected == Sport.values[i],
              onTap: () => _select(Sport.values[i]),
            ),
            if (i != Sport.values.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _SportChip extends StatelessWidget {
  const _SportChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      avatar: Icon(icon, size: 18, color: foreground),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: foreground,
        fontWeight: FontWeight.w800,
      ),
      selectedColor: scheme.primary,
      backgroundColor: scheme.surfaceContainerHigh,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

class CountPill extends StatelessWidget {
  const CountPill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class MatchHeroCard extends StatelessWidget {
  const MatchHeroCard({
    super.key,
    required this.match,
    this.onTap,
    this.onToggleFavorite,
    this.isFavorite = false,
    this.horizontalMargin = 16,
  });

  final SportsMatch match;
  final VoidCallback? onTap;
  final VoidCallback? onToggleFavorite;
  final bool isFavorite;
  final double horizontalMargin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppStateScope.of(context);
    final home = state.team(match.homeTeamId);
    final away = state.team(match.awayTeamId);
    final foreground = scheme.onPrimaryContainer;
    final gradientStart = scheme.primaryContainer;
    final gradientEnd =
        Color.lerp(scheme.primaryContainer, scheme.secondaryContainer, 0.65) ??
            gradientStart;
    final radius = BorderRadius.circular(28);
    final latest = match.events.isNotEmpty ? match.events.first : null;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
      child: Card(
        color: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: radius),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [gradientStart, gradientEnd],
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      StatusBadge(status: match.status),
                      const Spacer(),
                      if (onToggleFavorite != null)
                        IconButton(
                          onPressed: onToggleFavorite,
                          tooltip: isFavorite
                              ? 'إزالة من المفضلة'
                              : 'إضافة إلى المفضلة',
                          icon: Icon(
                            isFavorite
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: foreground,
                          ),
                        ),
                    ],
                  ),
                  Text(
                    '${match.competition} • ${match.round}',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _HeroTeamColumn(team: home, foreground: foreground),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _HeroCenter(match: match, foreground: foreground),
                      ),
                      Expanded(
                        child: _HeroTeamColumn(team: away, foreground: foreground),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (match.isLive) ...[
                    _HeroProgress(match: match, foreground: foreground),
                    if (latest != null) ...[
                      const SizedBox(height: 12),
                      _HeroLatestEvent(
                        event: latest,
                        foreground: foreground,
                      ),
                    ],
                  ] else if (match.isUpcoming)
                    _HeroUpcomingInfo(match: match, foreground: foreground)
                  else
                    _HeroFinishedInfo(
                      match: match,
                      homeName: home.name,
                      awayName: away.name,
                      foreground: foreground,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroTeamColumn extends StatelessWidget {
  const _HeroTeamColumn({required this.team, required this.foreground});

  final Team team;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TeamBadge(team: team, size: 56),
        const SizedBox(height: 10),
        Text(
          team.name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            color: foreground,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _HeroCenter extends StatelessWidget {
  const _HeroCenter({required this.match, required this.foreground});

  final SportsMatch match;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (match.isUpcoming) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 100),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                match.timeLabel,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                match.dayLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    }
    final scoreStyle = theme.textTheme.displaySmall?.copyWith(
      color: foreground,
      fontWeight: FontWeight.w900,
      height: 1,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 116),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${match.homeScore}', style: scoreStyle),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                '-',
                style: scoreStyle?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Text('${match.awayScore}', style: scoreStyle),
          ],
        ),
      ),
    );
  }
}

class _HeroProgress extends StatelessWidget {
  const _HeroProgress({required this.match, required this.foreground});

  final SportsMatch match;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.schedule_rounded, size: 16, color: foreground),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                match.clock,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: match.progress,
          minHeight: 8,
          borderRadius: BorderRadius.circular(99),
          color: scheme.primary,
          backgroundColor: Color.alphaBlend(
            foreground.withValues(alpha: 0.16),
            scheme.primaryContainer,
          ),
        ),
      ],
    );
  }
}

class _HeroLatestEvent extends StatelessWidget {
  const _HeroLatestEvent({required this.event, required this.foreground});

  final MatchEvent event;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detail = event.detail;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(eventIconFor(event.kind), size: 18, color: foreground),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            detail == null ? event.title : '${event.title} • $detail',
            style: theme.textTheme.bodySmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _HeroUpcomingInfo extends StatelessWidget {
  const _HeroUpcomingInfo({required this.match, required this.foreground});

  final SportsMatch match;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(Icons.stadium_outlined, size: 16, color: foreground),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            '${match.round} • ${match.venue}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _HeroFinishedInfo extends StatelessWidget {
  const _HeroFinishedInfo({
    required this.match,
    required this.homeName,
    required this.awayName,
    required this.foreground,
  });

  final SportsMatch match;
  final String homeName;
  final String awayName;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = match.homeScore == match.awayScore
        ? 'تعادل ${match.homeScore} - ${match.awayScore}'
        : 'الفوز لـ ${match.homeScore > match.awayScore ? homeName : awayName}';
    return Row(
      children: [
        Icon(Icons.emoji_events_outlined, size: 16, color: foreground),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            summary,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          match.dayLabel,
          style: theme.textTheme.labelMedium?.copyWith(
            color: foreground,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class LiveMatchCard extends StatelessWidget {
  const LiveMatchCard({
    super.key,
    required this.match,
    this.onTap,
    this.onToggleFavorite,
    this.isFavorite = false,
  });

  final SportsMatch match;
  final VoidCallback? onTap;
  final VoidCallback? onToggleFavorite;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppStateScope.of(context);
    final home = state.team(match.homeTeamId);
    final away = state.team(match.awayTeamId);
    final latest = match.events.isNotEmpty ? match.events.first : null;
    final accent = match.sport.accentFor(theme.brightness);
    final radius = BorderRadius.circular(22);

    return Card(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const LiveBadge(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      match.competition,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (onToggleFavorite != null)
                    IconButton(
                      onPressed: onToggleFavorite,
                      tooltip: isFavorite
                          ? 'إزالة من المفضلة'
                          : 'إضافة إلى المفضلة',
                      icon: Icon(
                        isFavorite
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: isFavorite
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: _CompactTeam(team: home)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _CompactScore(
                      match: match,
                      maxWidth: 96,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  Expanded(child: _CompactTeam(team: away)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(match.sport.icon, size: 16, color: accent),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      match.clock,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: match.progress,
                minHeight: 6,
                borderRadius: BorderRadius.circular(99),
              ),
              if (latest != null) ...[
                const SizedBox(height: 10),
                Text(
                  latest.detail == null
                      ? latest.title
                      : '${latest.title} • ${latest.detail}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class UpcomingMatchCard extends StatelessWidget {
  const UpcomingMatchCard({
    super.key,
    required this.match,
    this.onTap,
    this.onToggleFavorite,
    this.isFavorite = false,
  });

  final SportsMatch match;
  final VoidCallback? onTap;
  final VoidCallback? onToggleFavorite;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppStateScope.of(context);
    final home = state.team(match.homeTeamId);
    final away = state.team(match.awayTeamId);
    final radius = BorderRadius.circular(22);

    return Card(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  SportTag(sport: match.sport),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${match.competition} • ${match.round}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (onToggleFavorite != null)
                    IconButton(
                      onPressed: onToggleFavorite,
                      tooltip: isFavorite
                          ? 'إزالة من المفضلة'
                          : 'إضافة إلى المفضلة',
                      icon: Icon(
                        isFavorite
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: isFavorite
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: _CompactTeam(team: home)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            match.timeLabel,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            match.dayLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(child: _CompactTeam(team: away)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.stadium_outlined,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      match.venue,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FinishedMatchCard extends StatelessWidget {
  const FinishedMatchCard({
    super.key,
    required this.match,
    this.onTap,
    this.onToggleFavorite,
    this.isFavorite = false,
  });

  final SportsMatch match;
  final VoidCallback? onTap;
  final VoidCallback? onToggleFavorite;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppStateScope.of(context);
    final home = state.team(match.homeTeamId);
    final away = state.team(match.awayTeamId);
    final radius = BorderRadius.circular(22);

    return Card(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  SportTag(sport: match.sport),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      match.competition,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (onToggleFavorite != null)
                    IconButton(
                      onPressed: onToggleFavorite,
                      tooltip: isFavorite
                          ? 'إزالة من المفضلة'
                          : 'إضافة إلى المفضلة',
                      icon: Icon(
                        isFavorite
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: isFavorite
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: _CompactTeam(
                      team: home,
                      emphasized: match.homeScore >= match.awayScore,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: _CompactScore(
                        match: match,
                        maxWidth: 100,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _CompactTeam(
                      team: away,
                      emphasized: match.awayScore >= match.homeScore,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.stadium_outlined,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${match.round} • ${match.venue}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    match.dayLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MatchCard extends StatelessWidget {
  const MatchCard({
    super.key,
    required this.match,
    this.onTap,
    this.onToggleFavorite,
    this.isFavorite = false,
  });

  final SportsMatch match;
  final VoidCallback? onTap;
  final VoidCallback? onToggleFavorite;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    return switch (match.status) {
      MatchStatus.live => LiveMatchCard(
          match: match,
          onTap: onTap,
          onToggleFavorite: onToggleFavorite,
          isFavorite: isFavorite,
        ),
      MatchStatus.upcoming => UpcomingMatchCard(
          match: match,
          onTap: onTap,
          onToggleFavorite: onToggleFavorite,
          isFavorite: isFavorite,
        ),
      MatchStatus.finished => FinishedMatchCard(
          match: match,
          onTap: onTap,
          onToggleFavorite: onToggleFavorite,
          isFavorite: isFavorite,
        ),
    };
  }
}

class _CompactTeam extends StatelessWidget {
  const _CompactTeam({required this.team, this.emphasized = true});

  final Team team;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TeamBadge(team: team, size: 40),
        const SizedBox(height: 6),
        Text(
          team.name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelLarge?.copyWith(
            color: emphasized ? scheme.onSurface : scheme.onSurfaceVariant,
            fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _CompactScore extends StatelessWidget {
  const _CompactScore({
    required this.match,
    required this.maxWidth,
    required this.style,
  });

  final SportsMatch match;
  final double maxWidth;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${match.homeScore}',
              style: style?.copyWith(fontWeight: FontWeight.w900, height: 1),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                '-',
                style: style?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ),
            Text(
              '${match.awayScore}',
              style: style?.copyWith(fontWeight: FontWeight.w900, height: 1),
            ),
          ],
        ),
      ),
    );
  }
}

class TeamCard extends StatelessWidget {
  const TeamCard({
    super.key,
    required this.team,
    required this.subtitle,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Team team;
  final String subtitle;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = team.sport.accentFor(theme.brightness);
    final radius = BorderRadius.circular(22);
    return Card(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TeamBadge(team: team, size: 46),
                  const Spacer(),
                  IconButton(
                    onPressed: onToggleFavorite,
                    tooltip: isFavorite
                        ? 'إزالة من المفضلة'
                        : 'إضافة إلى المفضلة',
                    icon: Icon(
                      isFavorite
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: isFavorite ? scheme.primary : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                team.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    team.isPlayer
                        ? Icons.public_rounded
                        : Icons.location_on_outlined,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      team.isPlayer
                          ? '${team.flag ?? ''} ${team.city}'.trim()
                          : team.city,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.leaderboard_outlined, size: 14, color: accent),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        subtitle,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon = Icons.explore_rounded,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(height: 22),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: onAction,
              icon: Icon(actionIcon),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

class InlineNotice extends StatelessWidget {
  const InlineNotice({
    super.key,
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 19, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.bookmark_add_outlined),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

class StatBar extends StatelessWidget {
  const StatBar({
    super.key,
    required this.stat,
    required this.homeColor,
    required this.awayColor,
  });

  final MatchStat stat;
  final Color homeColor;
  final Color awayColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = stat.home + stat.away;
    final homeFlex = total <= 0 ? 1 : math.max(1, (stat.home / total * 1000).round());
    final awayFlex = total <= 0 ? 1 : math.max(1, (stat.away / total * 1000).round());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              stat.format(stat.home),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            Expanded(
              child: Text(
                stat.label,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              stat.format(stat.away),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: homeFlex,
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: homeColor,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              flex: awayFlex,
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: awayColor,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
