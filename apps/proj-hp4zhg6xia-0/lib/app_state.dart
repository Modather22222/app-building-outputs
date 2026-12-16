import 'package:flutter/widgets.dart';

import 'data.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  AppState() {
    final seed = buildSeedData();
    _teams = seed.teams;
    _matches = seed.matches;
    _standings = seed.standings;
    _teamById = {for (final team in _teams) team.id: team};
    _matchById = {for (final match in _matches) match.id: match};
  }

  late final List<Team> _teams;
  late final List<SportsMatch> _matches;
  late final Map<Sport, List<StandingRow>> _standings;
  late final Map<String, Team> _teamById;
  late final Map<String, SportsMatch> _matchById;

  final Set<String> _favoriteTeamIds = {};
  final Set<String> _favoriteMatchIds = {};

  List<Team> get teams => List.unmodifiable(_teams);
  List<SportsMatch> get matches => List.unmodifiable(_matches);

  Team team(String id) => _teamById[id]!;
  SportsMatch? matchById(String id) => _matchById[id];

  List<SportsMatch> get liveMatches => matchesByStatus(null, MatchStatus.live);
  List<SportsMatch> get upcomingMatches =>
      matchesByStatus(null, MatchStatus.upcoming);
  List<SportsMatch> get finishedMatches =>
      matchesByStatus(null, MatchStatus.finished);

  List<SportsMatch> matchesByStatus(Sport? sport, MatchStatus status) => _matches
      .where((match) =>
          (sport == null || match.sport == sport) && match.status == status)
      .toList();

  List<StandingRow> standingsFor(Sport sport) {
    final rows = List<StandingRow>.of(_standings[sport] ?? const []);
    rows.sort((a, b) {
      final byPoints = b.points.compareTo(a.points);
      if (byPoints != 0) return byPoints;
      final byDifference = b.difference.compareTo(a.difference);
      if (byDifference != 0) return byDifference;
      return b.scored.compareTo(a.scored);
    });
    return rows;
  }

  StandingRow? standingFor(String teamId, Sport sport) {
    for (final row in _standings[sport] ?? const <StandingRow>[]) {
      if (row.teamId == teamId) return row;
    }
    return null;
  }

  int? standingRankFor(String teamId, Sport sport) {
    final rows = standingsFor(sport);
    final index = rows.indexWhere((row) => row.teamId == teamId);
    return index == -1 ? null : index + 1;
  }

  List<Team> get tennisRanking {
    final players = _teams.where((team) => team.sport == Sport.tennis).toList();
    players.sort((a, b) => (a.ranking ?? 99).compareTo(b.ranking ?? 99));
    return players;
  }

  List<Team> filteredTeams(Sport? sport, String query) {
    final normalized = query.trim().toLowerCase();
    final filtered = _teams.where((team) {
      if (sport != null && team.sport != sport) return false;
      if (normalized.isEmpty) return true;
      return team.name.toLowerCase().contains(normalized) ||
          team.city.toLowerCase().contains(normalized) ||
          team.shortName.toLowerCase().contains(normalized) ||
          team.coach.toLowerCase().contains(normalized);
    }).toList();

    if (sport == Sport.tennis) {
      filtered.sort(
          (a, b) => (a.ranking ?? 99).compareTo(b.ranking ?? 99));
    } else {
      int rankOf(Team team) {
        if (team.sport == Sport.tennis) {
          return team.ranking ?? 99;
        }
        return standingRankFor(team.id, team.sport) ?? 99;
      }

      filtered.sort((a, b) {
        final bySport = a.sport.index.compareTo(b.sport.index);
        if (bySport != 0) return bySport;
        return rankOf(a).compareTo(rankOf(b));
      });
    }
    return filtered;
  }

  bool isTeamFavorite(String id) => _favoriteTeamIds.contains(id);
  bool isMatchFavorite(String id) => _favoriteMatchIds.contains(id);

  bool toggleFavoriteTeam(String id) {
    final added = _favoriteTeamIds.add(id);
    if (!added) _favoriteTeamIds.remove(id);
    notifyListeners();
    return added;
  }

  bool toggleFavoriteMatch(String id) {
    final added = _favoriteMatchIds.add(id);
    if (!added) _favoriteMatchIds.remove(id);
    notifyListeners();
    return added;
  }

  int get favoriteCount => _favoriteTeamIds.length + _favoriteMatchIds.length;

  List<Team> get favoriteTeams =>
      _teams.where((team) => _favoriteTeamIds.contains(team.id)).toList();

  List<SportsMatch> get favoriteMatches => [
        ...matchesByStatus(null, MatchStatus.live)
            .where((match) => _favoriteMatchIds.contains(match.id)),
        ...matchesByStatus(null, MatchStatus.upcoming)
            .where((match) => _favoriteMatchIds.contains(match.id)),
        ...matchesByStatus(null, MatchStatus.finished)
            .where((match) => _favoriteMatchIds.contains(match.id)),
      ];

  SportsMatch? nextMatchFor(String teamId) {
    for (final status in const [
      MatchStatus.live,
      MatchStatus.upcoming,
    ]) {
      for (final match in _matches) {
        if (match.status == status &&
            (match.homeTeamId == teamId || match.awayTeamId == teamId)) {
          return match;
        }
      }
    }
    return null;
  }

  int advanceLiveMatches() {
    var updated = 0;
    for (final match in _matches) {
      if (match.isLive && match.advance()) {
        updated += 1;
      }
    }
    if (updated > 0) notifyListeners();
    return updated;
  }

  bool advanceMatch(String id) {
    final match = _matchById[id];
    if (match == null || !match.isLive) return false;
    final updated = match.advance();
    if (updated) notifyListeners();
    return updated;
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope is missing above this context.');
    return scope!.notifier!;
  }

  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope is missing above this context.');
    return scope!.notifier!;
  }
}
