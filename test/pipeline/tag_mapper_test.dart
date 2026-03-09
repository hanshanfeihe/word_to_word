import 'package:flutter_test/flutter_test.dart';
import 'package:word_to_word/src/domain/pipeline/tag_mapper.dart';

void main() {
  test('map CET tags correctly', () {
    expect(TagMapper.mapToDeckName('oxford cet4 exam'), '四级');
    expect(TagMapper.mapToDeckName('core CET6 list'), '六级');
  });

  test('fallback to 通用 when no known tag', () {
    expect(TagMapper.mapToDeckName('business common'), '通用');
  });
}
