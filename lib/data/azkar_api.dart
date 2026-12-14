import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:islami/model/azkar_model.dart';

class AzkarException implements Exception {
  final String message;
  AzkarException(this.message);
  @override
  String toString() => message;
}

/// Hisn Almuslim's public JSON API. Each chapter is one GET, the response is
/// `{ "<chapter title in Arabic>": [ {ID, ARABIC_TEXT, REPEAT, AUDIO}, ... ] }`
/// and it is served with `Access-Control-Allow-Origin: *`, so the web build can
/// call it directly.
abstract final class AzkarApi {
  static Uri endpoint(int chapterId) =>
      Uri.parse('https://www.hisnmuslim.com/api/ar/$chapterId.json');

  /// The raw chapter payload, so the last good one can be cached on the device.
  static Future<Map<String, dynamic>> fetchRaw(
    int chapterId, {
    http.Client? client,
  }) async {
    final c = client ?? http.Client();
    final response =
        await c.get(endpoint(chapterId)).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw AzkarException('تعذر تحميل الأذكار (${response.statusCode})');
    }
    final decoded = jsonDecode(stripBom(utf8.decode(response.bodyBytes)));
    if (decoded is! Map<String, dynamic>) {
      throw AzkarException('رد غير متوقع من خدمة الأذكار');
    }
    return decoded;
  }

  /// The API answers with a UTF-8 BOM, which jsonDecode refuses.
  static String stripBom(String body) =>
      body.startsWith('\uFEFF') ? body.substring(1) : body;

  static AzkarChapter parse(dynamic decoded) {
    if (decoded is! Map || decoded.isEmpty) {
      throw AzkarException('رد غير متوقع من خدمة الأذكار');
    }
    final title = decoded.keys.first.toString();
    final raw = decoded[title];
    if (raw is! List) {
      throw AzkarException('رد غير متوقع من خدمة الأذكار');
    }
    final items = <Zekr>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final text = (entry['ARABIC_TEXT'] ?? '').toString().trim();
      if (text.isEmpty) continue;
      final repeat =
          int.tryParse((entry['REPEAT'] ?? '1').toString().trim()) ?? 1;
      items.add(Zekr(text: text, count: repeat > 0 ? repeat : 1));
    }
    if (items.isEmpty) {
      throw AzkarException('لا توجد أذكار في هذا القسم');
    }
    return AzkarChapter(titleAr: title, items: items);
  }
}
