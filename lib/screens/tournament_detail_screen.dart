import 'package:flutter/material.dart';
import '../models/tournament.dart';

class TournamentDetailScreen extends StatelessWidget {
  final Tournament tournament;

  const TournamentDetailScreen({super.key, required this.tournament});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tournament.name),
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.people), text: 'Joueurs'),
              Tab(icon: Icon(Icons.sports), text: 'Matchs'),
              Tab(icon: Icon(Icons.leaderboard), text: 'Classement'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildPlayersTab(),
            _buildMatchesTab(),
            _buildRankingTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayersTab() {
    if (tournament.players.isEmpty) {
      return const Center(child: Text('Aucun joueur inscrit'));
    }
    return ListView.builder(
      itemCount: tournament.players.length,
      itemBuilder: (context, index) {
        final player = tournament.players[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.blue.shade700,
            child: Text(player.name[0].toUpperCase(), style: const TextStyle(color: Colors.white)),
          ),
          title: Text(player.name),
          subtitle: Text('Rating: ${player.rating}'),
          trailing: Text('${player.wins}W - ${player.losses}L'),
        );
      },
    );
  }

  Widget _buildMatchesTab() {
    if (tournament.matches.isEmpty) {
      return const Center(child: Text('Aucun match programmé'));
    }
    return ListView.builder(
      itemCount: tournament.matches.length,
      itemBuilder: (context, index) {
        final match = tournament.matches[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text('Match ${index + 1}'),
            subtitle: Text('${_getPlayerName(match.player1Id)} vs ${_getPlayerName(match.player2Id)}'),
            trailing: match.winnerId != null
                ? Icon(Icons.check_circle, color: Colors.green)
                : Icon(Icons.schedule, color: Colors.orange),
          ),
        );
      },
    );
  }

  Widget _buildRankingTab() {
    final sortedPlayers = List<Player>.from(tournament.players)
      ..sort((a, b) => b.rating.compareTo(a.rating));
    
    return ListView.builder(
      itemCount: sortedPlayers.length,
      itemBuilder: (context, index) {
        final player = sortedPlayers[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getRankColor(index),
              child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            title: Text(player.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${player.wins}W - ${player.losses}L'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${player.rating}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('ELO', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getPlayerName(int playerId) {
    return tournament.players.firstWhere((p) => p.id == playerId, orElse: () => Player(name: 'Inconnu')).name;
  }

  Color _getRankColor(int rank) {
    if (rank == 0) return Colors.amber;
    if (rank == 1) return Colors.grey.shade400;
    if (rank == 2) return Colors.brown.shade300;
    return Colors.blue.shade300;
  }
}
