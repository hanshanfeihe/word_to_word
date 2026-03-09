import '../models/word_entry.dart';

abstract class WordRepository {
  Future<List<WordEntry>> fetchDueWordsByDeck(int deckId, {int limit = 30});
}
