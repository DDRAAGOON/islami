import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:islami/data/mp3quran_api.dart';
import 'package:islami/model/radio_model.dart';

void main() {
  test('parses radios and drops incomplete entries', () {
    final radios = Mp3QuranApi.parseRadios(jsonDecode('''
      {"radios":[
        {"id":1,"name":"إذاعة القرآن الكريم","url":"https://example.test/a.mp3"},
        {"id":2,"name":"","url":"https://example.test/b.mp3"},
        {"id":3,"name":"إذاعة السنة","url":""}
      ]}
    '''));

    expect(radios.length, 1);
    expect(radios.single.name, 'إذاعة القرآن الكريم');
    expect(radios.single.url, 'https://example.test/a.mp3');
  });

  test('parses reciters using the first moshaf server', () {
    final reciters = Mp3QuranApi.parseReciters(jsonDecode('''
      {"reciters":[
        {"id":1,"name":"مشاري العفاسي","moshaf":[{"id":1,"server":"https://server8.mp3quran.net/afs/"}]},
        {"id":2,"name":"بدون سيرفر","moshaf":[{"id":2,"server":""}]}
      ]}
    '''));

    expect(reciters.length, 1);
    expect(reciters.single.serverUrl, 'https://server8.mp3quran.net/afs/');
  });

  test('sura urls are zero padded to three digits', () {
    const reciter = Reciter(name: 'x', serverUrl: 'https://server8.mp3quran.net/afs/');
    expect(reciter.suraUrl(1), 'https://server8.mp3quran.net/afs/001.mp3');
    expect(reciter.suraUrl(114), 'https://server8.mp3quran.net/afs/114.mp3');
  });

  test('rejects an unexpected payload', () {
    expect(
      () => Mp3QuranApi.parseRadios(jsonDecode('{"error":"nope"}')),
      throwsA(isA<Mp3QuranException>()),
    );
  });
}
