class Tournament {
  final int? id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final List<Player> players;
  final List<Match> matches;
  final TournamentStatus status;
  final TournamentType type;

  Tournament({
    this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.players,
    required this.matches,
    this.status = TournamentStatus.upcoming,
    this.type = TournamentType.roundRobin,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'status': status.toString().split('.').last,
      'type': type.toString().split('.').last,
    };
  }

  factory Tournament.fromMap(Map<String, dynamic> map) {
    return Tournament(
      id: map['id'],
      name: map['name'],
      startDate: DateTime.parse(map['start_date']),
      endDate: DateTime.parse(map['end_date']),
      players: [],
      matches: [],
      status: TournamentStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => TournamentStatus.upcoming,
      ),
      type: TournamentType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => TournamentType.roundRobin,
      ),
    );
  }
}

enum TournamentStatus {
  upcoming,
  ongoing,
  completed,
  cancelled,
}

enum TournamentType {
  roundRobin,
  singleElimination,
  doubleElimination,
}

class Player {
  final int? id;
  final String name;
  final int rating;
  final int wins;
  final int losses;
  final int draws;
  final String? email;
  final String? phone;

  Player({
    this.id,
    required this.name,
    this.rating = 1000,
    this.wins = 0,
    this.losses = 0,
    this.draws = 0,
    this.email,
    this.phone,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'rating': rating,
      'wins': wins,
      'losses': losses,
      'draws': draws,
      'email': email,
      'phone': phone,
    };
  }

  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      id: map['id'],
      name: map['name'],
      rating: map['rating'] ?? 1000,
      wins: map['wins'] ?? 0,
      losses: map['losses'] ?? 0,
      draws: map['draws'] ?? 0,
      email: map['email'],
      phone: map['phone'],
    );
  }

  double get winRate {
    final total = wins + losses + draws;
    return total > 0 ? wins / total : 0.0;
  }
}

class Match {
  final int? id;
  final int tournamentId;
  final int player1Id;
  final int player2Id;
  final int? winnerId;
  final DateTime? playedAt;
  final List<SetScore> sets;
  final MatchStatus status;

  Match({
    this.id,
    required this.tournamentId,
    required this.player1Id,
    required this.player2Id,
    this.winnerId,
    this.playedAt,
    this.sets = const [],
    this.status = MatchStatus.scheduled,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tournament_id': tournamentId,
      'player1_id': player1Id,
      'player2_id': player2Id,
      'winner_id': winnerId,
      'played_at': playedAt?.toIso8601String(),
      'status': status.toString().split('.').last,
    };
  }

  factory Match.fromMap(Map<String, dynamic> map) {
    return Match(
      id: map['id'],
      tournamentId: map['tournament_id'],
      player1Id: map['player1_id'],
      player2Id: map['player2_id'],
      winnerId: map['winner_id'],
      playedAt: map['played_at'] != null ? DateTime.parse(map['played_at']) : null,
      sets: [],
      status: MatchStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => MatchStatus.scheduled,
      ),
    );
  }
}

enum MatchStatus {
  scheduled,
  inProgress,
  completed,
  cancelled,
}

class SetScore {
  final int player1Score;
  final int player2Score;

  SetScore({
    required this.player1Score,
    required this.player2Score,
  });

  Map<String, dynamic> toMap() {
    return {
      'player1_score': player1Score,
      'player2_score': player2Score,
    };
  }

  factory SetScore.fromMap(Map<String, dynamic> map) {
    return SetScore(
      player1Score: map['player1_score'],
      player2Score: map['player2_score'],
    );
  }
}
