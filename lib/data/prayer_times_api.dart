import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:islami/model/prayer_times_model.dart';

class PrayerTimesException implements Exception {
  final String message;
  PrayerTimesException(this.message);
  @override
  String toString() => message;
}

abstract final class PrayerTimesApi {
  /// Aladhan timings-by-city, method 5 is the Egyptian General Authority.
  static Uri endpoint(String city, String country, {DateTime? date}) {
    final d = date ?? DateTime.now();
    final stamp =
        '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';
    return Uri.https('api.aladhan.com', '/v1/timingsByCity/$stamp', {
      'city': city,
      'country': country,
      'method': '5',
    });
  }

  static Future<PrayerTimesDM> fetch(
    String city,
    String country, {
    http.Client? client,
    DateTime? now,
  }) async {
    final decoded = await fetchRaw(city, country, client: client, now: now);
    return parse(decoded, city: city, country: country, now: now);
  }

  /// The raw aladhan payload, so the last good one can be cached on the device.
  static Future<Map<String, dynamic>> fetchRaw(
    String city,
    String country, {
    http.Client? client,
    DateTime? now,
  }) async {
    final c = client ?? http.Client();
    final response = await c.get(endpoint(city, country, date: now)).timeout(
          const Duration(seconds: 15),
        );
    if (response.statusCode != 200) {
      throw PrayerTimesException('تعذر تحميل مواقيت الصلاة (${response.statusCode})');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw PrayerTimesException('رد غير متوقع من خدمة المواقيت');
    }
    return decoded;
  }

  /// Parses the aladhan payload. [now] fixes the date the times belong to.
  static PrayerTimesDM parse(
    dynamic decoded, {
    required String city,
    required String country,
    DateTime? now,
  }) {
    if (decoded is! Map || decoded['data'] is! Map) {
      throw PrayerTimesException('رد غير متوقع من خدمة المواقيت');
    }
    final data = decoded['data'] as Map;
    final timings = data['timings'];
    final date = data['date'];
    if (timings is! Map || date is! Map) {
      throw PrayerTimesException('رد غير متوقع من خدمة المواقيت');
    }

    final base = now ?? DateTime.now();
    final hijri = date['hijri'] is Map ? date['hijri'] as Map : const {};
    final weekday = hijri['weekday'] is Map ? hijri['weekday'] as Map : const {};
    final month = hijri['month'] is Map ? hijri['month'] as Map : const {};

    final gregorianRaw = date['gregorian'];
    DateTime gregorian = DateTime(base.year, base.month, base.day);
    if (gregorianRaw is Map && gregorianRaw['date'] is String) {
      final parts = (gregorianRaw['date'] as String).split('-');
      if (parts.length == 3) {
        final day = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        final y = int.tryParse(parts[2]);
        if (day != null && m != null && y != null) {
          gregorian = DateTime(y, m, day);
        }
      }
    }

    DateTime at(String key) {
      final raw = (timings[key] ?? '').toString().split(' ').first;
      final bits = raw.split(':');
      if (bits.length < 2) return gregorian;
      final hour = int.tryParse(bits[0]) ?? 0;
      final minute = int.tryParse(bits[1]) ?? 0;
      return DateTime(gregorian.year, gregorian.month, gregorian.day, hour, minute);
    }

    return PrayerTimesDM(
      city: city,
      country: country,
      gregorianDate: gregorian,
      hijriDay: (hijri['day'] ?? '').toString(),
      hijriMonthAr: (month['ar'] ?? '').toString(),
      hijriYear: (hijri['year'] ?? '').toString(),
      weekdayAr: (weekday['ar'] ?? '').toString(),
      prayers: [
        PrayerTimeEntry('الفجر', 'Fajr', at('Fajr')),
        PrayerTimeEntry('الظهر', 'Dhuhr', at('Dhuhr')),
        PrayerTimeEntry('العصر', 'Asr', at('Asr')),
        PrayerTimeEntry('المغرب', 'Maghrib', at('Maghrib')),
        PrayerTimeEntry('العشاء', 'Isha', at('Isha')),
      ],
    );
  }
}
