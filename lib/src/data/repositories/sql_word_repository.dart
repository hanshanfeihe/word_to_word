import '../database/app_database.dart';
import '../models/word_entry.dart';
import 'word_repository.dart';

class SqlWordRepository implements WordRepository {
  SqlWordRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  @override
  Future<List<WordEntry>> fetchDueWordsByDeck(int deckId, {int limit = 30}) async {
    final db = await _appDatabase.instance;
    final now = DateTime.now().toIso8601String();

    final rows = await db.rawQuery(
      '''
      SELECT w.id, w.word, w.phonetic, w.meaning, w.example, w.tags, w.deck_id
      FROM words w
      LEFT JOIN review_cards rc ON rc.word_id = w.id
      WHERE w.deck_id = ?
        AND (rc.due_at IS NULL OR rc.due_at <= ?)
      ORDER BY COALESCE(rc.due_at, '1970-01-01T00:00:00.000') ASC
      LIMIT ?
      ''',
      [deckId, now, limit],
    );

    return rows.map(WordEntry.fromMap).toList(growable: false);
  }
}
