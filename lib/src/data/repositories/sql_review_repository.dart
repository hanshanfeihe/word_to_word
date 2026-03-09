import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/review_card.dart';
import '../models/review_enums.dart';
import '../models/review_log.dart';
import 'review_repository.dart';

class SqlReviewRepository implements ReviewRepository {
  SqlReviewRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  @override
  Future<ReviewCard?> findByWordId(int wordId) async {
    final db = await _appDatabase.instance;
    final rows = await db.query(
      'review_cards',
      where: 'word_id = ?',
      whereArgs: [wordId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return ReviewCard.fromMap(rows.first);
  }

  @override
  Future<void> upsertCard(ReviewCard card) async {
    final db = await _appDatabase.instance;
    await db.insert(
      'review_cards',
      card.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> addLog(ReviewLog log) async {
    final db = await _appDatabase.instance;
    await db.insert('review_logs', log.toMap());
  }

  @override
  Future<int> todayDoneCount() async {
    final db = await _appDatabase.instance;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).toIso8601String();
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59).toIso8601String();

    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM review_logs WHERE reviewed_at BETWEEN ? AND ?',
      [start, end],
    );
    return (rows.first['c'] as int?) ?? 0;
  }

  @override
  Future<int> dueCountByDeck(int deckId) async {
    final db = await _appDatabase.instance;
    final now = DateTime.now().toIso8601String();
    final rows = await db.rawQuery(
      '''
      SELECT COUNT(*) AS c
      FROM words w
      LEFT JOIN review_cards rc ON rc.word_id = w.id
      WHERE w.deck_id = ?
        AND (rc.due_at IS NULL OR rc.due_at <= ?)
      ''',
      [deckId, now],
    );

    return (rows.first['c'] as int?) ?? 0;
  }

  ReviewCard newCardForWord(int wordId, DateTime now) {
    return ReviewCard(
      wordId: wordId,
      dueAt: now,
      interval: 1,
      easeFactor: 2.5,
      repetitions: 0,
      lapses: 0,
      state: ReviewState.newCard,
    );
  }
}
