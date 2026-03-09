import '../models/deck.dart';

abstract class DeckRepository {
  Future<List<Deck>> fetchDecks();
}
