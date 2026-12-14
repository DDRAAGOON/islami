import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:islami/model/radio_model.dart';

class Mp3QuranException implements Exception {
  final String message;
  Mp3QuranException(this.message);
  @override
  String toString() => message;
}

abstract final class Mp3QuranApi {
  static final Uri radiosUri =
      Uri.parse('https://mp3quran.net/api/v3/radios?language=ar');
  static final Uri recitersUri =
      Uri.parse('https://www.mp3quran.net/api/v3/reciters?language=ar');

  /// Used when the reciters request fails, so Quran audio still works.
  static const fallbackServer = 'https://server8.mp3quran.net/afs/';

  static Future<List<RadioStation>> fetchRadios({http.Client? client}) async {
    final body = await _getJson(radiosUri, client);
    return parseRadios(body);
  }

  static Future<List<Reciter>> fetchReciters({http.Client? client}) async {
    final body = await _getJson(recitersUri, client);
    return parseReciters(body);
  }

  static Future<dynamic> _getJson(Uri uri, http.Client? client) async {
    final c = client ?? http.Client();
    final response = await c.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Mp3QuranException('تعذر تحميل البيانات (${response.statusCode})');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  static List<RadioStation> parseRadios(dynamic decoded) {
    final raw = decoded is Map ? decoded['radios'] : decoded;
    if (raw is! List) throw Mp3QuranException('رد غير متوقع من خدمة الإذاعات');
    return raw
        .whereType<Map>()
        .map((e) => RadioStation(
              name: (e['name'] ?? '').toString().trim(),
              url: (e['url'] ?? '').toString().trim(),
            ))
        .where((e) => e.name.isNotEmpty && e.url.isNotEmpty)
        .toList();
  }

  static List<Reciter> parseReciters(dynamic decoded) {
    final raw = decoded is Map ? decoded['reciters'] : decoded;
    if (raw is! List) throw Mp3QuranException('رد غير متوقع من خدمة القراء');
    final reciters = <Reciter>[];
    for (final entry in raw.whereType<Map>()) {
      final moshaf = entry['moshaf'];
      if (moshaf is! List || moshaf.isEmpty) continue;
      final first = moshaf.whereType<Map>().firstWhere(
            (m) => (m['server'] ?? '').toString().isNotEmpty,
            orElse: () => const {},
          );
      final server = (first['server'] ?? '').toString();
      final name = (entry['name'] ?? '').toString().trim();
      if (server.isEmpty || name.isEmpty) continue;
      reciters.add(Reciter(name: name, serverUrl: server));
    }
    return reciters;
  }
}
