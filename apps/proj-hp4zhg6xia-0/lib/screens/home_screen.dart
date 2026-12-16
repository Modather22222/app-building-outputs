import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import '../sheets.dart';
import '../widgets.dart';
import 'match_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Sport? _sport;

  void _refreshLive() {
    final state = AppStateScope.read(context);
    final updated = state.advanceLiveMatches();
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final message = updated == 0
        ? 'لا توجد مباريات مباشرة لتحديثها الآن'
        : state.liveMatches.isEmpty
            ? 'اكتملت جميع المباريات المباشرة'
            : 'تم تحديث النتائج المباشرة';
    messenger.showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  void _openMatch(SportsMatch match) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MatchDetailsScreen(matchId: match.id),
      ),
    );
  }

  void _toggleFavorite(AppState state, SportsMatch match) {
    state.toggleFavoriteMatch(match.id);
    HapticFeedback.selectionClick();
  }

  Future<void> _openResults() async {
    final matchId = await showResultsSheet(context, sport: _sport);
    if (!mounted || matchId == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MatchDetailsScreen(matchId: matchId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final live = state.matchesByStatus(_sport, MatchStatus.live);
    final upcoming = state.matchesByStatus(_sport, MatchStatus.upcoming);
    final finished = state.matchesByStatus(_sport, MatchStatus.finished);

    final SportsMatch? featured = live.isNotEmpty
        ? live.first
        : upcoming.isNotEmpty
            ? upcoming.first
            : finished.isNotEmpty
                ? finished.first
                : null;
    final moreLive =
        live.length > 1 ? live.sublist(1) : const <SportsMatch>[];
    final upcomingList = featured != null && featured.isUpcoming
        ? upcoming.where((match) => match.id != featured.id).toList()
        : upcoming;
    final finishedList = featured != null && featured.isFinished
        ? finished.where((match) => match.id != featured.id).toList()
        : finished;
    final shownResults = finishedList.take(4).toList();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => _refreshLive(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar.large(
              pinned: true,
              backgroundColor: scheme.surface,
              surfaceTintColor: Colors.transparent,
              scrolledUnderElevation: 0,
              title: const Text('مباريات'),
              actions: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: IconButton.filledTonal(
                    onPressed: _refreshLive,
                    tooltip: 'تحديث النتائج المباشرة',
                    icon: const Icon(Icons.sync_rounded),
                  ),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: _GreetingStrip(liveCount: state.liveMatches.length),
            ),
            SliverToBoxAdapter(
              child: SportFilterBar(
                selected: _sport,
                onChanged: (sport) => setState(() => _sport = sport),
              ),
            ),
            if (featured == null)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.sports_score_outlined,
                  title: 'لا توجد مباريات هنا',
                  message: 'جرّب اختيار رياضة أخرى لمتابعة أحدث المباريات والنتائج.',
                ),
              )
            else ...[
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: featured.isLive
                      ? 'مباشر الآن'
                      : featured.isUpcoming
                          ? 'المباراة القادمة'
                          : 'آخر النتائج',
                  icon: featured.isLive
                      ? Icons.sensors_rounded
                      : featured.isUpcoming
                          ? Icons.calendar_month_rounded
                          : Icons.history_rounded,
                  trailing: featured.isLive
                      ? const CountPill(label: 'يجري الآن')
                      : null,
                ),
              ),
              SliverToBoxAdapter(
                child: MatchHeroCard(
                  match: featured,
                  isFavorite: state.isMatchFavorite(featured.id),
                  onToggleFavorite: () => _toggleFavorite(state, featured),
                  onTap: () => _openMatch(featured),
                ),
              ),
              if (moreLive.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'مباريات جارية',
                    subtitle: 'نتائج تتغير لحظة بلحظة',
                    icon: Icons.bolt_rounded,
                    trailing: CountPill(label: '${moreLive.length}'),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < moreLive.length; i++) ...[
                          if (i > 0) const SizedBox(width: 12),
                          SizedBox(
                            width: 286,
                            child: LiveMatchCard(
                              match: moreLive[i],
                              isFavorite:
                                  state.isMatchFavorite(moreLive[i].id),
                              onToggleFavorite: () =>
                                  _toggleFavorite(state, moreLive[i]),
                              onTap: () => _openMatch(moreLive[i]),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'مباريات قادمة',
                  subtitle: 'احفظ موعدها قبل الانطلاق',
                  icon: Icons.event_available_rounded,
                  trailing: upcomingList.isNotEmpty
                      ? CountPill(label: '${upcomingList.length}')
                      : null,
                ),
              ),
              if (upcomingList.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: InlineNotice(
                      icon: Icons.event_busy_rounded,
                      text: 'لا توجد مباريات قادمة لهذه الرياضة حالياً.',
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.builder(
                    itemCount: upcomingList.length,
                    itemBuilder: (context, index) {
                      final match = upcomingList[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: UpcomingMatchCard(
                          match: match,
                          isFavorite: state.isMatchFavorite(match.id),
                          onToggleFavorite: () =>
                              _toggleFavorite(state, match),
                          onTap: () => _openMatch(match),
                        ),
                      );
                    },
                  ),
                ),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'آخر النتائج',
                  subtitle: 'ملخص ما انتهى مؤخراً',
                  icon: Icons.history_rounded,
                  actionLabel: finishedList.length > 4 ? 'كل النتائج' : null,
                  onAction: finishedList.length > 4 ? _openResults : null,
                ),
              ),
              if (shownResults.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: InlineNotice(
                      icon: Icons.sports_score_outlined,
                      text: 'لا توجد نتائج منتهية لهذه الرياضة بعد.',
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.builder(
                    itemCount: shownResults.length,
                    itemBuilder: (context, index) {
                      final match = shownResults[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: FinishedMatchCard(
                          match: match,
                          isFavorite: state.isMatchFavorite(match.id),
                          onToggleFavorite: () =>
                              _toggleFavorite(state, match),
                          onTap: () => _openMatch(match),
                        ),
                      );
                    },
                  ),
                ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _GreetingStrip extends StatelessWidget {
  const _GreetingStrip({required this.liveCount});

  final int liveCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasLive = liveCount > 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('أهلاً بك 👋', style: theme.textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(
                  'كل الرياضات، لحظة بلحظة',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  hasLive ? Icons.sensors_rounded : Icons.today_rounded,
                  size: 16,
                  color: hasLive ? scheme.error : scheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  hasLive ? '$liveCount مباشر' : 'اليوم',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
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
