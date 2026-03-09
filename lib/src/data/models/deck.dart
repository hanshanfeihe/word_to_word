class Deck {
  const Deck({
    required this.id,
    required this.name,
    required this.sourceTag,
    required this.sortOrder,
  });

  final int id;
  final String name;
  final String sourceTag;
  final int sortOrder;

  factory Deck.fromMap(Map<String, Object?> map) {
    return Deck(
      id: map['id'] as int,
      name: map['name'] as String,
      sourceTag: map['source_tag'] as String,
      sortOrder: map['sort_order'] as int,
    );
  }
}
