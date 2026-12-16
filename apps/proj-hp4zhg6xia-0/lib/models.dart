import 'package:flutter/material.dart';

enum Sport { football, basketball, tennis, volleyball }

extension SportX on Sport {
  String get label => switch (this) {
        Sport.football => 'كرة القدم',
        Sport.basketball => 'كرة السلة',
        Sport.tennis => 'التنس',
        Sport.volleyball => 'الكرة الطائرة',
      };

  String get shortLabel => switch (this) {
        Sport.football => 'القدم',
        Sport.basketball => 'السلة',
        Sport.tennis => 'التنس',
        Sport.volleyball => 'الطائرة',
      };

  IconData get icon => switch (this) {
        Sport.football => Icons.sports_soccer_rounded,
        Sport.basketball => Icons.sports_basketball_rounded,
        Sport.tennis => Icons.sports_tennis_rounded,
        Sport.volleyball => Icons.sports_volleyball_rounded,
      };

  Color accentFor(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (this) {
      Sport.football =>
        dark ? const Color(0xFF7BE8AB) : const Color(0xFF0F6B32),
      Sport.basketball =>
        dark ? const Color(0xFFFFA36B) : const Color(0xFFA33A0C),
      Sport.tennis =>
        dark ? const Color(0xFFF2C94C) : const Color(0xFF755600),
      Sport.volleyball =>
        dark ? const Color(0xFFBFAAFF) : const Color(0xFF5B2DBD),
    };
  }

  bool get hasStandings => this != Sport.tennis;
}

Color onColorFor(Color background) =>
    background.computeLuminance() > 0.38 ? const Color(0xFF101828) : Colors.white;

String formatCount(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return value < 0 ? '-$buffer' : buffer.toString();
}

enum MatchStatus { live, upcoming, finished }

enum FormResult { win, draw, loss }

extension FormResultX on FormResult {
  String get letter => switch (this) {
        FormResult.win => 'ف',
        FormResult.draw => 'ت',
        FormResult.loss => 'خ',
      };

  String get label => switch (this) {
        FormResult.win => 'فوز',
        FormResult.draw => 'تعادل',
        FormResult.loss => 'خسارة',
      };
}

enum EventKind { goal, card, period, info, result }

class Team {
  const Team({
    required this.id,
    required this.sport,
    required this.name,
    required this.shortName,
    required this.city,
    required this.coach,
    required this.founded,
    required this.venue,
    required this.color,
    this.players = const [],
    this.ranking,
    this.rankingPoints,
    this.rankingTrend = 0,
    this.flag,
  });

  final String id;
  final Sport sport;
  final String name;
  final String shortName;
  final String city;
  final String coach;
  final int founded;
  final String venue;
  final Color color;
  final List<String> players;
  final int? ranking;
  final int? rankingPoints;
  final int rankingTrend;
  final String? flag;

  bool get isPlayer => sport == Sport.tennis;
  String get cityLabel => isPlayer ? 'الدولة' : 'المدينة';
  String get foundedLabel => isPlayer ? 'الميلاد' : 'التأسيس';
  String get highlightsLabel => isPlayer ? 'لمحة عن المسيرة' : 'أبرز اللاعبين';
}

class StandingRow {
  const StandingRow({
    required this.teamId,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.scored,
    required this.conceded,
    required this.points,
    required this.form,
  });

  final String teamId;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int scored;
  final int conceded;
  final int points;
  final List<FormResult> form;

  int get difference => scored - conceded;
}

class MatchEvent {
  const MatchEvent({
    required this.clock,
    required this.title,
    required this.kind,
    this.detail,
    this.teamId,
  });

  final String clock;
  final String title;
  final String? detail;
  final EventKind kind;
  final String? teamId;
}

class LiveUpdate {
  const LiveUpdate({
    required this.clock,
    required this.progress,
    required this.homeScore,
    required this.awayScore,
    this.event,
    this.finish = false,
  });

  final String clock;
  final double progress;
  final int homeScore;
  final int awayScore;
  final MatchEvent? event;
  final bool finish;
}

class MatchStat {
  const MatchStat({
    required this.label,
    required this.home,
    required this.away,
    this.percent = false,
  });

  final String label;
  final double home;
  final double away;
  final bool percent;

  String format(double value) =>
      percent ? '${value.round()}%' : value.round().toString();
}

class SportsMatch {
  SportsMatch({
    required this.id,
    required this.sport,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.competition,
    required this.round,
    required this.venue,
    required this.status,
    this.homeScore = 0,
    this.awayScore = 0,
    this.clock = '',
    this.progress = 0,
    this.dayLabel = '',
    this.timeLabel = '',
    List<MatchEvent> events = const [],
    this.updates = const [],
    this.stats = const [],
  }) : events = List<MatchEvent>.of(events);

  final String id;
  final Sport sport;
  final String homeTeamId;
  final String awayTeamId;
  final String competition;
  final String round;
  final String venue;
  final String dayLabel;
  final String timeLabel;
  final List<LiveUpdate> updates;
  final List<MatchEvent> events;
  final List<MatchStat> stats;

  MatchStatus status;
  int homeScore;
  int awayScore;
  String clock;
  double progress;
  int _step = 0;

  bool get isLive => status == MatchStatus.live;
  bool get isUpcoming => status == MatchStatus.upcoming;
  bool get isFinished => status == MatchStatus.finished;

  int get remainingUpdates =>
      status == MatchStatus.live ? updates.length - _step : 0;

  String get statusLabel => switch (status) {
        MatchStatus.live => 'مباشر',
        MatchStatus.upcoming => 'قادمة',
        MatchStatus.finished => 'انتهت',
      };

  String get scheduleLabel => isUpcoming ? '$dayLabel • $timeLabel' : clock;

  bool advance() {
    if (status != MatchStatus.live) return false;
    if (_step >= updates.length) {
      clock = 'انتهت';
      progress = 1;
      status = MatchStatus.finished;
      return true;
    }
    final update = updates[_step];
    _step += 1;
    clock = update.clock;
    progress = update.progress;
    homeScore = update.homeScore;
    awayScore = update.awayScore;
    if (update.event != null) {
      events.insert(0, update.event!);
    }
    if (update.finish) {
      progress = 1;
      status = MatchStatus.finished;
    }
    return true;
  }
}
