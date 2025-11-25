import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('habitswap.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE habit_swaps (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        bad_habit TEXT NOT NULL,
        good_swap TEXT NOT NULL,
        duration_minutes INTEGER DEFAULT 10,
        logged_at TEXT NOT NULL,
        completed INTEGER DEFAULT 0,
        FOREIGN KEY(user_id) REFERENCES users(id)
      )
    ''');
  }

  String _hash(String password) => sha256.convert(utf8.encode(password)).toString();

  Future<bool> register(String username, String password) async {
    final db = await database;
    try {
      await db.insert('users', {'username': username, 'password': _hash(password)});
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<int?> login(String username, String password) async {
    final db = await database;
    final maps = await db.query('users',
        where: 'username = ? AND password = ?',
        whereArgs: [username, _hash(password)]);
    if (maps.isNotEmpty) return maps.first['id'] as int;
    return null;
  }

  Future<int> logSwap({
    required int userId,
    required String bad,
    required String good,
    required int minutes,
    required String date,
  }) async {
    final db = await database;
    return await db.insert('habit_swaps', {
      'user_id': userId,
      'bad_habit': bad,
      'good_swap': good,
      'duration_minutes': minutes,
      'logged_at': date,
      'completed': 0,
    });
  }

  Future<void> completeSwap(int swapId) async {
    final db = await database;
    await db.update('habit_swaps', {'completed': 1}, where: 'id = ?', whereArgs: [swapId]);
  }

  Future<List<Map<String, dynamic>>> getAllSwaps(int userId) async {
    final db = await database;
    return await db.query('habit_swaps',
        where: 'user_id = ?', whereArgs: [userId], orderBy: 'logged_at DESC');
  }

  // FIXED STREAK CALCULATION (null-safe)
  Future<int> getStreak(int userId) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT DISTINCT logged_at FROM habit_swaps
      WHERE user_id = ? AND completed = 1
      ORDER BY logged_at DESC
    ''', [userId]);

    if (rows.isEmpty) return 0;

    int streak = 0;
    DateTime? previous; // will hold the previous date we checked

    for (var row in rows) {
      final currentDate = DateTime.parse(row['logged_at'] as String);
      final currentDateOnly = DateTime(currentDate.year, currentDate.month, currentDate.day);

      if (previous == null) {
        // first completed day
        streak = 1;
      } else {
        final diff = previous.difference(currentDateOnly).inDays;
        if (diff == 1) {
          streak++;
        } else {
          break; // streak broken
        }
      }
      previous = currentDateOnly;
    }
    return streak;
  }
}