import 'package:flutter/foundation.dart';
import '../models/tournament.dart';
import '../services/database_service.dart';

class PlayerProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  List<Player> _players = [];
  bool _isLoading = false;

  List<Player> get players => _players;
  bool get isLoading => _isLoading;

  Future<void> loadPlayers() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _players = await _db.getPlayers();
    } catch (e) {
      debugPrint('Error loading players: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addPlayer(Player player) async {
    try {
      await _db.savePlayer(player);
      await loadPlayers();
    } catch (e) {
      debugPrint('Error adding player: $e');
      rethrow;
    }
  }

  Future<void> updatePlayerRating(int playerId, int newRating) async {
    try {
      await _db.updatePlayerRating(playerId, newRating);
      await loadPlayers();
    } catch (e) {
      debugPrint('Error updating player rating: $e');
      rethrow;
    }
  }
}
