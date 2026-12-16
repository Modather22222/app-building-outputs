import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class MatchDetailsScreen extends StatelessWidget {
  const MatchDetailsScreen({super.key, required this.matchId});

  final String matchId;

  void _toggleFavorite(AppState state, SportsMatch match) {
    state.toggleFavoriteMatch(match.id);
    HapticFeedback.selectionClick();
  }

  void _advance(BuildContext context, AppState state, SportsMatch match) {
    final updated = state.advanceMatch(match.id);
    if (!updated) return;
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(match.isFinished ? 'انتهت المباراة' : 'تم تحديث النتيجة'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final match = state.matchById(matchId);
    if (match == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('تفاصيل المباراة')),
        body: const Center(child: Text('هذه المباراة غير متاحة حالياً.')),
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final home = state.team(match.homeTeamId);
    final away = state.team(match.awayTeamId);
    final isFavorite = state.isMatchFavorite(match.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل المباراة'),
        actions: [
          IconButton(
            onPressed: () => _toggleFavorite(state, match),
            tooltip: isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
            icon: Icon(
              isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: isFavorite ? scheme.primary : scheme.onSurface,
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomAction(
        match: match,
        isFavorite: isFavorite,
        onPressed: match.isLive
            ? () => _advance(context, state, match)
            : () => _toggleFavorite(state, match),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _MatchHeader(match: match, home: home, away: away),
          if (match.isLive) ...[
            const SizedBox(height: 16),
            _LiveProgressPanel(match: match),
          ] else if (match.isUpcoming) ...[
            const SizedBox(height: 16),
            _ScheduleNotice(match: match),
          ],
          if (match.stats.isNotEmpty) ...[
            const SizedBox(height: 24),
            const _SectionTitle(
              title: 'الإحصائيات',
              icon: Icons.bar_chart_rounded,
            ),
            const SizedBox(height: 12),
            Card(
              color: scheme.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StatsLegend(homeName: home.name, awayName: away.name),
                    const SizedBox(height: 18),
                    for (var i = 0; i < match.stats.length; i++)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: i == match.stats.length - 1 ? 0 : 18,
                        ),
                        child: StatBar(
                          stat: match.stats[i],
                          homeColor: scheme.primary,
                          awayColor: scheme.tertiary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          const _SectionTitle(
            title: 'أحداث المباراة',
            icon: Icons.timeline_rounded,
          ),
          const SizedBox(height: 12),
          if (match.events.isEmpty)
            _EmptyEvents(upcoming: match.isUpcoming)
          else
            Card(
              color: scheme.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    for (var i = 0; i < match.events.length; i++)
                      _EventRow(
                        event: match.events[i],
                        showDivider: i != match.events.length - 1,
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BottomAction extends StatelessWidget {
  const _BottomAction({
    required this.match,
    required this.isFavorite,
    required this.onPressed,
  });

  final SportsMatch match;
  final bool isFavorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final removeFavorite = !match.isLive && isFavorite;
    final label = match.isLive
        ? 'تحديث النتيجة الآن'
        : isFavorite
            ? 'إزالة من المفضلة'
            : 'متابعة المباراة';
    final icon = match.isLive
        ? Icons.sync_rounded
        : isFavorite
            ? Icons.star_rounded
            : Icons.star_outline_rounded;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onPressed,
              style: removeFavorite
                  ? FilledButton.styleFrom(
                      backgroundColor: scheme.secondaryContainer,
                      foregroundColor: scheme.onSecondaryContainer,
                    )
                  : null,
              icon: Icon(icon),
              label: Text(label),
            ),
          ),
        ),
      ),
    );
  }
}

class _MatchHeader extends StatelessWidget {
  const _MatchHeader({
    required this.match,
    required this.home,
    required this.away,
  });

  final SportsMatch match;
  final Team home;
  final Team away;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimaryContainer;
    final gradientStart = scheme.primaryContainer;
    final gradientEnd =
        Color.lerp(scheme.primaryContainer, scheme.secondaryContainer, 0.65) ??
            gradientStart;
    final schedule = match.isLive
        ? '${match.dayLabel} • انطلقت ${match.timeLabel}'
        : '${match.dayLabel} • ${match.timeLabel}';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [gradientStart, gradientEnd],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              StatusBadge(status: match.status),
              const Spacer(),
              SportTag(sport: match.sport),
            ],
          ),
          const SizedBox(height: 12),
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
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: _DetailTeam(team: home, foreground: foreground)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _DetailCenter(match: match, foreground: foreground),
              ),
              Expanded(child: _DetailTeam(team: away, foreground: foreground)),
            ],
          ),
          const SizedBox(height: 18),
          _InfoLine(
            icon: Icons.stadium_outlined,
            text: match.venue,
            foreground: foreground,
          ),
          const SizedBox(height: 8),
          _InfoLine(
            icon: Icons.schedule_rounded,
            text: schedule,
            foreground: foreground,
          ),
        ],
      ),
    );
  }
}

class _DetailTeam extends StatelessWidget {
  const _DetailTeam({required this.team, required this.foreground});

  final Team team;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TeamBadge(team: team, size: 58),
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

class _DetailCenter extends StatelessWidget {
  const _DetailCenter({required this.match, required this.foreground});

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

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.text,
    required this.foreground,
  });

  final IconData icon;
  final String text;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 16, color: foreground),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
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

class _LiveProgressPanel extends StatelessWidget {
  const _LiveProgressPanel({required this.match});

  final SportsMatch match;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.sensors_rounded,
                  size: 19,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تقدم المباراة',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      match.clock,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(match.progress * 100).round()}%',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: match.progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(99),
          ),
        ],
      ),
    );
  }
}

class _ScheduleNotice extends StatelessWidget {
  const _ScheduleNotice({required this.match});

  final SportsMatch match;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.event_available_rounded,
              size: 21,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'موعد الانطلاق',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${match.dayLabel} • ${match.timeLabel}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 19, color: scheme.onPrimaryContainer),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _StatsLegend extends StatelessWidget {
  const _StatsLegend({required this.homeName, required this.awayName});

  final String homeName;
  final String awayName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = theme.textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w800,
    );
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  homeName,
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  awayName,
                  style: style,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: scheme.tertiary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyEvents extends StatelessWidget {
  const _EmptyEvents({required this.upcoming});

  final bool upcoming;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.hourglass_empty_rounded,
              size: 21,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  upcoming ? 'لا توجد أحداث بعد' : 'لا توجد أحداث مسجلة',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  upcoming
                      ? 'ستظهر الأحداث هنا فور انطلاق المباراة.'
                      : 'لم تُسجل أحداث تفصيلية لهذه المباراة.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event, required this.showDivider});

  final MatchEvent event;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final visual = _eventVisual(event.kind, scheme, context);
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: visual.background,
                shape: BoxShape.circle,
              ),
              child: Icon(visual.icon, size: 20, color: visual.foreground),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.clock,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    event.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (event.detail != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        event.detail!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (showDivider)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
      ],
    );
  }
}

({Color background, Color foreground, IconData icon}) _eventVisual(
  EventKind kind,
  ColorScheme scheme,
  BuildContext context,
) {
  return switch (kind) {
    EventKind.goal => (
        background: scheme.primaryContainer,
        foreground: scheme.onPrimaryContainer,
        icon: eventIconFor(kind),
      ),
    EventKind.card => (
        background: Color.alphaBlend(
          warningColor(context).withValues(alpha: 0.16),
          scheme.surfaceContainerHigh,
        ),
        foreground: warningColor(context),
        icon: eventIconFor(kind),
      ),
    EventKind.period => (
        background: scheme.secondaryContainer,
        foreground: scheme.onSecondaryContainer,
        icon: eventIconFor(kind),
      ),
    EventKind.info => (
        background: scheme.surfaceContainerHigh,
        foreground: scheme.onSurfaceVariant,
        icon: eventIconFor(kind),
      ),
    EventKind.result => (
        background: scheme.tertiaryContainer,
        foreground: scheme.onTertiaryContainer,
        icon: eventIconFor(kind),
      ),
  };
}
