import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:islami/data/azkar_api.dart';
import 'package:islami/model/azkar_model.dart';

const _payload = '\uFEFF{"أذكار النوم":['
    '{"ID":1,"ARABIC_TEXT":"بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا","REPEAT":1,"AUDIO":"x.mp3"},'
    '{"ID":2,"ARABIC_TEXT":"  ","REPEAT":3},'
    '{"ID":3,"ARABIC_TEXT":"سُبْحَانَ اللَّهِ","REPEAT":"33"}'
    ']}';

void main() {
  test('strips the UTF-8 BOM the API sends', () {
    expect(AzkarApi.stripBom(_payload).startsWith('{'), isTrue);
    expect(AzkarApi.stripBom('{"a":1}'), '{"a":1}');
  });

  test('parses a chapter title, its zekr text and repeat counts', () {
    final chapter = AzkarApi.parse(jsonDecode(AzkarApi.stripBom(_payload)));

    expect(chapter.titleAr, 'أذكار النوم');
    expect(chapter.items.length, 2, reason: 'the blank item is dropped');
    expect(chapter.items.first.text, 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا');
    expect(chapter.items.first.count, 1);
    expect(chapter.items.last.count, 33, reason: 'repeat arrives as a string');
  });

  test('rejects an unexpected payload instead of showing an empty screen', () {
    expect(() => AzkarApi.parse({'x': 'not a list'}), throwsA(isA<AzkarException>()));
    expect(() => AzkarApi.parse(const []), throwsA(isA<AzkarException>()));
    expect(() => AzkarApi.parse({'empty': []}), throwsA(isA<AzkarException>()));
  });

  test('every card points at a Hisn Almuslim chapter', () {
    for (final category in AzkarCategory.values) {
      expect(category.chapterId, greaterThan(0));
      expect(category.titleAr.trim(), isNotEmpty);
      expect(category.titleEn.trim(), isNotEmpty);
    }
    expect(AzkarApi.endpoint(28).toString(),
        'https://www.hisnmuslim.com/api/ar/28.json');
  });
}
