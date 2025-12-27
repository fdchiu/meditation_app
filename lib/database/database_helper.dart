import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:io' show Platform;
import '../models/meditation_session.dart';
import 'storage_helper.dart';

// Conditional imports for desktop FFI (Windows, Linux, macOS)
import 'sqflite_ffi_desktop_stub.dart'
    if (dart.library.io) 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper implements StorageHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('meditation.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // Initialize database factory for desktop platforms
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      // For desktop platforms, use sqflite_common_ffi
      databaseFactory = databaseFactoryFfi;
    }
    // For mobile (iOS/Android), use default factory

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        dateTime TEXT NOT NULL,
        durationMinutes INTEGER NOT NULL,
        feedback TEXT,
        rating INTEGER,
        audioType TEXT,
        audioSource TEXT
      )
    ''');
  }

  Future<int> insertSession(MeditationSession session) async {
    final db = await database;
    return await db.insert('sessions', session.toMap());
  }

  Future<List<MeditationSession>> getAllSessions() async {
    final db = await database;
    final result = await db.query(
      'sessions',
      orderBy: 'dateTime DESC',
    );
    return result.map((map) => MeditationSession.fromMap(map)).toList();
  }

  Future<List<MeditationSession>> getSessionsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    final result = await db.query(
      'sessions',
      where: 'dateTime BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'dateTime DESC',
    );
    return result.map((map) => MeditationSession.fromMap(map)).toList();
  }

  Future<int> getTotalSessions() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM sessions');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getTotalMinutes() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(durationMinutes) as total FROM sessions',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> deleteSession(int id) async {
    final db = await database;
    await db.delete('sessions', where: 'id = ?', whereArgs: [id]);
  }
}
