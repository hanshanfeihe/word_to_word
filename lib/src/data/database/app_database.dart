import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase();

  static const _dbName = 'word_to_word.db';
  static const _assetDbPath = 'assets/database/app_dictionary.db';

  Database? _database;

  Future<Database> get instance async {
    if (_database != null) {
      return _database!;
    }

    final dbPath = await getDatabasesPath();
    final targetPath = p.join(dbPath, _dbName);

    await _bootstrapWithAsset(targetPath);

    _database = await openDatabase(
      targetPath,
      version: 1,
      onCreate: (db, version) async {
        await _createReviewTables(db);
      },
      onOpen: (db) async {
        await _createReviewTables(db);
      },
    );

    return _database!;
  }

  Future<void> _bootstrapWithAsset(String targetPath) async {
    final file = File(targetPath);
    if (await file.exists()) {
      return;
    }

    await file.parent.create(recursive: true);
    final data = await rootBundle.load(_assetDbPath);
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    await file.writeAsBytes(bytes, flush: true);
  }

  Future<void> _createReviewTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS review_cards (
        word_id INTEGER PRIMARY KEY,
        due_at TEXT NOT NULL,
        interval_days INTEGER NOT NULL,
        ease_factor REAL NOT NULL,
        repetitions INTEGER NOT NULL,
        lapses INTEGER NOT NULL,
        state TEXT NOT NULL,
        FOREIGN KEY(word_id) REFERENCES words(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS review_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        word_id INTEGER NOT NULL,
        reviewed_at TEXT NOT NULL,
        grade TEXT NOT NULL,
        response_ms INTEGER NOT NULL,
        FOREIGN KEY(word_id) REFERENCES words(id)
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_review_cards_due_at ON review_cards(due_at)',
    );
  }
}
