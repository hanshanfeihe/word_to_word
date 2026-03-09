import '../models/review_card.dart';
import '../models/review_log.dart';

abstract class ReviewRepository {
  Future<ReviewCard?> findByWordId(int wordId);
  Future<void> upsertCard(ReviewCard card);
  Future<void> addLog(ReviewLog log);
  Future<int> todayDoneCount();
  Future<int> dueCountByDeck(int deckId);
}
