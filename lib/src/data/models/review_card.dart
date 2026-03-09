import 'review_enums.dart';

class ReviewCard {
  const ReviewCard({
    required this.wordId,
    required this.dueAt,
    required this.interval,
    required this.easeFactor,
    required this.repetitions,
    required this.lapses,
    required this.state,
  });

  final int wordId;
  final DateTime dueAt;
  final int interval;
  final double easeFactor;
  final int repetitions;
  final int lapses;
  final ReviewState state;

  factory ReviewCard.fromMap(Map<String, Object?> map) {
    return ReviewCard(
      wordId: map['word_id'] as int,
      dueAt: DateTime.parse(map['due_at'] as String),
      interval: map['interval_days'] as int,
      easeFactor: (map['ease_factor'] as num).toDouble(),
      repetitions: map['repetitions'] as int,
      lapses: map['lapses'] as int,
      state: ReviewState.values.firstWhere(
        (s) => s.name == map['state'] as String,
        orElse: () => ReviewState.newCard,
      ),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'word_id': wordId,
      'due_at': dueAt.toIso8601String(),
      'interval_days': interval,
      'ease_factor': easeFactor,
      'repetitions': repetitions,
      'lapses': lapses,
      'state': state.name,
    };
  }

  ReviewCard copyWith({
    DateTime? dueAt,
    int? interval,
    double? easeFactor,
    int? repetitions,
    int? lapses,
    ReviewState? state,
  }) {
    return ReviewCard(
      wordId: wordId,
      dueAt: dueAt ?? this.dueAt,
      interval: interval ?? this.interval,
      easeFactor: easeFactor ?? this.easeFactor,
      repetitions: repetitions ?? this.repetitions,
      lapses: lapses ?? this.lapses,
      state: state ?? this.state,
    );
  }
}
