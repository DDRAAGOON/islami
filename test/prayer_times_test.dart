import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:islami/data/prayer_times_api.dart';

const _payload = '''
{"code":200,"status":"OK","data":{
  "timings":{"Fajr":"05:12","Sunrise":"06:33","Dhuhr":"12:01","Asr":"15:38","Maghrib":"17:57","Isha":"19:14"},
  "date":{"readable":"16 Jul 2024","timestamp":"1721088000",
    "hijri":{"date":"09-01-1446","day":"09","month":{"number":1,"en":"Muharram","ar":"محرم"},"year":"1446","weekday":{"en":"Tuesday","ar":"الثلاثاء"}},
    "gregorian":{"date":"16-07-2024","day":"16","month":{"number":7,"en":"July"},"year":"2024"}}
}}
''';

void main() {
  test('parses prayer times, hijri date and weekday', () {
    final times = PrayerTimesApi.parse(
      jsonDecode(_payload),
      city: 'Cairo',
      country: 'Egypt',
      now: DateTime(2024, 7, 16, 8),
    );

    expect(times.city, 'Cairo');
    expect(times.prayers.length, 5);
    expect(times.prayers.first.nameEn, 'Fajr');
    expect(times.prayers.first.time, DateTime(2024, 7, 16, 5, 12));
    expect(times.prayers.last.time, DateTime(2024, 7, 16, 19, 14));
    expect(times.hijriDay, '09');
    expect(times.hijriMonthAr, 'محرم');
    expect(times.hijriYear, '1446');
    expect(times.weekdayAr, 'الثلاثاء');
    expect(times.gregorianDate, DateTime(2024, 7, 16));
  });

  test('next prayer skips the ones already passed and wraps to Fajr', () {
    final times = PrayerTimesApi.parse(
      jsonDecode(_payload),
      city: 'Cairo',
      country: 'Egypt',
      now: DateTime(2024, 7, 16, 8),
    );

    expect(times.nextPrayer(DateTime(2024, 7, 16, 8))!.nameEn, 'Dhuhr');
    expect(times.nextPrayer(DateTime(2024, 7, 16, 18))!.nameEn, 'Isha');
    final afterIsha = times.nextPrayer(DateTime(2024, 7, 16, 23))!;
    expect(afterIsha.nameEn, 'Fajr');
    expect(afterIsha.time.day, 17);
  });

  test('rejects a payload without data', () {
    expect(
      () => PrayerTimesApi.parse({'code': 400}, city: 'Cairo', country: 'Egypt'),
      throwsA(isA<PrayerTimesException>()),
    );
  });

  test('builds the documented aladhan endpoint', () {
    final uri = PrayerTimesApi.endpoint('Cairo', 'Egypt', date: DateTime(2024, 7, 16));
    expect(uri.host, 'api.aladhan.com');
    expect(uri.path, '/v1/timingsByCity/16-07-2024');
    expect(uri.queryParameters['city'], 'Cairo');
    expect(uri.queryParameters['method'], '5');
  });
}
