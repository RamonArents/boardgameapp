import 'dart:io';

import 'package:boardgame_database/models/boardgame.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  static Database? _db;
  static final DatabaseService instance = DatabaseService._constructor();

  // Table
  final String _boardgameTableName = "boardgames";
  // Columns
  final String _boardgameIdColumnName = "id";
  final String _boardgameNameColumnName = "name";

  DatabaseService._constructor();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await getDatabase();
    return _db!;
  }

  Future<Database> getDatabase() async {
    final databaseDirPath = await getDatabasesPath();
    final databasepath = p.join(databaseDirPath, "boardgames.db");
    final database = await openDatabase(
      databasepath,
      version: 1,
      onCreate: (db, version) {
        db.execute('''
       CREATE TABLE IF NOT EXISTS $_boardgameTableName (
        $_boardgameIdColumnName INTEGER PRIMARY KEY,
        $_boardgameNameColumnName TEXT NOT NULL
       )
      ''');
      },
    );
    return database;
  }

  void addBoardgame(String name) async {
    final db = await database;
    await db.insert(_boardgameTableName, {_boardgameNameColumnName: name});
  }

  void updateBoardgame(int id, String name) async {
    final db = await database;
    await db.update(
      _boardgameTableName,
      {_boardgameNameColumnName: name},
      where: "$_boardgameIdColumnName = ?",
      whereArgs: [id],
    );
  }

  void deleteBoardgame(int id) async {
    final db = await database;
    await db.delete(
      _boardgameTableName,
      where: "$_boardgameIdColumnName = ?",
      whereArgs: [id],
    );
  }

  Future<List<Boardgame>> getBoardGames() async {
    final db = await database;
    final data = await db.query(_boardgameTableName);
    return data
        .map((e) => Boardgame(id: e["id"] as int, name: e["name"] as String))
        .toList();
  }

  Future<void> exportDatabase() async {
    final db = await database;

    // Make sure pending SQLite changes are written to the database.
    await db.rawQuery('PRAGMA wal_checkpoint(FULL)');

    // Create a temporary copy of the database.
    final tempDirectory = await getTemporaryDirectory();

    final exportPath = p.join(tempDirectory.path, '$_boardgameTableName.db');

    final exportFile = await File(db.path).copy(exportPath);

    // Open the sharing menu.
    await SharePlus.instance.share(
      ShareParams(files: [XFile(exportFile.path)], title: 'Database export'),
    );
  }
}
