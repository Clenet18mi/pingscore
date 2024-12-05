import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/tournament.dart';

class DatabaseService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    String path = join(await getDatabasesPath(), 'pingscore.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tournaments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        status TEXT NOT NULL,
        type TEXT NOT NULL
      )
    ''');
    
    await db.execute('''
      CREATE TABLE players (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        rating INTEGER DEFAULT 1000,
        wins INTEGER DEFAULT 0,
        losses INTEGER DEFAULT 0,
        draws INTEGER DEFAULT 0,
        email TEXT,
        phone TEXT
      )
    ''');
    
    await db.execute('''
      CREATE TABLE matches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tournament_id INTEGER NOT NULL,
        player1_id INTEGER NOT NULL,
        player2_id INTEGER NOT NULL,
        winner_id INTEGER,
        played_at TEXT,
        status TEXT NOT NULL,
        FOREIGN KEY (tournament_id) REFERENCES tournaments(id) ON DELETE CASCADE
      )
    ''');
    
    await db.execute('''
      CREATE TABLE tournament_players (
        tournament_id INTEGER NOT NULL,
        player_id INTEGER NOT NULL,
        PRIMARY KEY (tournament_id, player_id),
        FOREIGN KEY (tournament_id) REFERENCES tournaments(id) ON DELETE CASCADE,
        FOREIGN KEY (player_id) REFERENCES players(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<List<Tournament>> getTournaments() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tournaments', orderBy: 'start_date DESC');
    return List.generate(maps.length, (i) => Tournament.fromMap(maps[i]));
  }

  Future<void> saveTournament(Tournament tournament) async {
    final db = await database;
    if (tournament.id == null) {
      await db.insert('tournaments', tournament.toMap());
    } else {
      await db.update('tournaments', tournament.toMap(), where: 'id = ?', whereArgs: [tournament.id]);
    }
  }

  Future<void> loadTournamentDetails(Tournament tournament) async {
    final db = await database;
    
    // Load players
    final playerMaps = await db.rawQuery('''
      SELECT p.* FROM players p
      INNER JOIN tournament_players tp ON p.id = tp.player_id
      WHERE tp.tournament_id = ?
    ''', [tournament.id]);
    
    tournament.players.clear();
    tournament.players.addAll(playerMaps.map((map) => Player.fromMap(map)));
    
    // Load matches
    final matchMaps = await db.query(
      'matches',
      where: 'tournament_id = ?',
      whereArgs: [tournament.id],
    );
    
    tournament.matches.clear();
    tournament.matches.addAll(matchMaps.map((map) => Match.fromMap(map)));
  }

  Future<List<Player>> getPlayers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('players', orderBy: 'rating DESC');
    return List.generate(maps.length, (i) => Player.fromMap(maps[i]));
  }

  Future<void> savePlayer(Player player) async {
    final db = await database;
    if (player.id == null) {
      await db.insert('players', player.toMap());
    } else {
      await db.update('players', player.toMap(), where: 'id = ?', whereArgs: [player.id]);
    }
  }

  Future<void> updatePlayerRating(int playerId, int newRating) async {
    final db = await database;
    await db.update('players', {'rating': newRating}, where: 'id = ?', whereArgs: [playerId]);
  }

  Future<void> saveMatch(Match match) async {
    final db = await database;
    if (match.id == null) {
      await db.insert('matches', match.toMap());
    } else {
      await db.update('matches', match.toMap(), where: 'id = ?', whereArgs: [match.id]);
    }
  }
}
