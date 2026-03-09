class WordEntry {
  const WordEntry({
    required this.id,
    required this.word,
    required this.phonetic,
    required this.meaning,
    required this.example,
    required this.tags,
    required this.deckId,
  });

  final int id;
  final String word;
  final String phonetic;
  final String meaning;
  final String example;
  final String tags;
  final int deckId;

  factory WordEntry.fromMap(Map<String, Object?> map) {
    return WordEntry(
      id: map['id'] as int,
      word: map['word'] as String,
      phonetic: map['phonetic'] as String? ?? '',
      meaning: map['meaning'] as String,
      example: map['example'] as String? ?? '',
      tags: map['tags'] as String? ?? '',
      deckId: map['deck_id'] as int,
    );
  }
}
