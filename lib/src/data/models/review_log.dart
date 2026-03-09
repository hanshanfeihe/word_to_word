import 'review_enums.dart';

class ReviewLog {
  const ReviewLog({
    required this.wordId,
    required this.reviewedAt,
    required this.grade,
    required this.responseMs,
  });

  final int wordId;
  final DateTime reviewedAt;
  final ReviewGrade grade;
  final int responseMs;

  Map<String, Object?> toMap() {
    return {
      'word_id': wordId,
      'reviewed_at': reviewedAt.toIso8601String(),
      'grade': grade.name,
      'response_ms': responseMs,
    };
  }
}
