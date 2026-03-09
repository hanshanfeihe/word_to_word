class TagMapper {
  static const Map<String, String> _deckByTagKeyword = {
    'zk': '中考',
    'gk': '高考',
    'cet4': '四级',
    'cet6': '六级',
    'ky': '考研',
    'toefl': '托福',
    'ielts': '雅思',
  };

  static String mapToDeckName(String rawTags) {
    final normalized = rawTags.toLowerCase();
    for (final entry in _deckByTagKeyword.entries) {
      if (normalized.contains(entry.key)) {
        return entry.value;
      }
    }
    return '通用';
  }
}
