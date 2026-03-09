import '../../data/models/review_card.dart';
import '../../data/models/review_enums.dart';

class SrsResult {
  const SrsResult({required this.card, required this.nextDueAt});

  final ReviewCard card;
  final DateTime nextDueAt;
}

class SrsConfig {
  const SrsConfig({
    this.initialEase = 2.5,
    this.minEase = 1.3,
  });

  final double initialEase;
  final double minEase;
}

class SrsEngine {
  const SrsEngine({this.config = const SrsConfig()});

  final SrsConfig config;

  SrsResult grade({
    required ReviewCard card,
    required ReviewGrade grade,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();

    var ease = card.easeFactor <= 0 ? config.initialEase : card.easeFactor;
    var reps = card.repetitions;
    var interval = card.interval;
    var lapses = card.lapses;

    switch (grade) {
      case ReviewGrade.again:
        interval = 1;
        reps = 0;
        lapses += 1;
        ease = (ease - 0.2).clamp(config.minEase, 3.0);
        break;
      case ReviewGrade.hard:
        reps += 1;
        interval = (interval <= 1 ? 2 : (interval * 1.2).round()).clamp(1, 36500);
        ease = (ease - 0.15).clamp(config.minEase, 3.0);
        break;
      case ReviewGrade.good:
        reps += 1;
        interval = interval <= 1 ? 3 : (interval * ease).round();
        interval = interval.clamp(1, 36500);
        break;
      case ReviewGrade.easy:
        reps += 1;
        ease = (ease + 0.15).clamp(config.minEase, 3.0);
        interval = interval <= 1 ? 4 : (interval * ease * 1.3).round();
        interval = interval.clamp(1, 36500);
        break;
    }

    final next = current.add(Duration(days: interval));
    final nextState = reps < 2 ? ReviewState.learning : ReviewState.review;

    final updated = card.copyWith(
      dueAt: next,
      interval: interval,
      easeFactor: ease,
      repetitions: reps,
      lapses: lapses,
      state: nextState,
    );

    return SrsResult(card: updated, nextDueAt: next);
  }
}
