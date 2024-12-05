import 'package:flutter/foundation.dart';
import '../models/tournament.dart';
import '../services/database_service.dart';

class TournamentProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  List<Tournament> _tournaments = [];
  Tournament? _currentTournament;
  bool _isLoading = false;

  List<Tournament> get tournaments => _tournaments;
  Tournament? get currentTournament => _currentTournament;
  bool get isLoading => _isLoading;

  Future<void> loadTournaments() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _tournaments = await _db.getTournaments();
    } catch (e) {
      debugPrint('Error loading tournaments: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createTournament(Tournament tournament) async {
    try {
      await _db.saveTournament(tournament);
      await loadTournaments();
    } catch (e) {
      debugPrint('Error creating tournament: $e');
      rethrow;
    }
  }

  Future<void> setCurrentTournament(Tournament tournament) async {
    _currentTournament = tournament;
    await _db.loadTournamentDetails(tournament);
    notifyListeners();
  }

  void calculateRankings(Tournament tournament) {
    // Calcul du classement ELO en temps réel
    for (var player in tournament.players) {
      int wins = tournament.matches
          .where((m) => m.winnerId == player.id && m.status == MatchStatus.completed)
          .length;
      int losses = tournament.matches
          .where((m) => (m.player1Id == player.id || m.player2Id == player.id) && 
                       m.winnerId != null && m.winnerId != player.id &&
                       m.status == MatchStatus.completed)
          .length;
      
      // Calcul ELO simplifié
      int eloChange = (wins * 20) - (losses * 15);
      int newRating = (player.rating + eloChange).clamp(0, 3000);
      
      player = Player(
        id: player.id,
        name: player.name,
        rating: newRating,
        wins: wins,
        losses: losses,
        email: player.email,
        phone: player.phone,
      );
    }
    
    // Trier par rating
    tournament.players.sort((a, b) => b.rating.compareTo(a.rating));
    notifyListeners();
  }

  Future<void> recordMatchResult(Match match) async {
    try {
      await _db.saveMatch(match);
      if (_currentTournament != null) {
        await _db.loadTournamentDetails(_currentTournament!);
        calculateRankings(_currentTournament!);
      }
      await loadTournaments();
    } catch (e) {
      debugPrint('Error recording match: $e');
      rethrow;
    }
  }
}
