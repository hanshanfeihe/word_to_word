import 'package:flutter_test/flutter_test.dart';
import 'package:word_to_word/src/data/models/review_card.dart';
import 'package:word_to_word/src/data/models/review_enums.dart';
import 'package:word_to_word/src/domain/srs/srs_engine.dart';

void main() {
  const engine = SrsEngine();
  final now = DateTime(2026, 3, 9, 12);

  test('again should reset repetitions and increase lapses', () {
    final card = ReviewCard(
      wordId: 1,
      dueAt: now,
      interval: 5,
      easeFactor: 2.5,
      repetitions: 3,
      lapses: 0,
      state: ReviewState.review,
    );

    final result = engine.grade(card: card, grade: ReviewGrade.again, now: now);

    expect(result.card.repetitions, 0);
    expect(result.card.interval, 1);
    expect(result.card.lapses, 1);
    expect(result.card.easeFactor, lessThan(2.5));
  });

  test('good should increase interval based on ease', () {
    final card = ReviewCard(
      wordId: 1,
      dueAt: now,
      interval: 4,
      easeFactor: 2.5,
      repetitions: 1,
      lapses: 0,
      state: ReviewState.learning,
    );

    final result = engine.grade(card: card, grade: ReviewGrade.good, now: now);

    expect(result.card.interval, 10);
    expect(result.card.repetitions, 2);
    expect(result.card.state, ReviewState.review);
  });

  test('easy should increase ease factor', () {
    final card = ReviewCard(
      wordId: 1,
      dueAt: now,
      interval: 3,
      easeFactor: 2.5,
      repetitions: 2,
      lapses: 0,
      state: ReviewState.review,
    );

    final result = engine.grade(card: card, grade: ReviewGrade.easy, now: now);

    expect(result.card.easeFactor, greaterThan(2.5));
    expect(result.card.interval, greaterThan(3));
  });
}
