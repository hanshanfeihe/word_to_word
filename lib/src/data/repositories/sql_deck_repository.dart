import '../database/app_database.dart';
import '../models/deck.dart';
import 'deck_repository.dart';

class SqlDeckRepository implements DeckRepository {
  SqlDeckRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  @override
  Future<List<Deck>> fetchDecks() async {
    final db = await _appDatabase.instance;
    final rows = await db.query('decks', orderBy: 'sort_order ASC');
    return rows.map(Deck.fromMap).toList(growable: false);
  }
}
