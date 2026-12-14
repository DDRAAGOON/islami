import 'package:shared_preferences/shared_preferences.dart';

abstract final class AppPrefs {
  static const _introKey = 'intro_seen';
  static const _cityKey = 'prayer_city';
  static const _countryKey = 'prayer_country';
  static const _cacheKey = 'prayer_cache_json';
  static const _cacheAtKey = 'prayer_cache_at';

  static const defaultCity = 'Cairo';
  static const defaultCountry = 'Egypt';

  static Future<bool> hasSeenIntro() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_introKey) ?? false;
  }

  static Future<void> setIntroSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_introKey, true);
  }

  static Future<String> city() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_cityKey) ?? defaultCity;
  }

  static Future<String> country() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_countryKey) ?? defaultCountry;
  }

  static Future<void> setLocation(String city, String country) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cityKey, city);
    await prefs.setString(_countryKey, country);
  }

  /// Last successful aladhan payload, kept so the Time tab still opens offline.
  static Future<void> savePrayerCache(String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, json);
    await prefs.setString(_cacheAtKey, DateTime.now().toIso8601String());
  }

  static Future<({String json, DateTime at})?> prayerCache() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_cacheKey);
    final at = prefs.getString(_cacheAtKey);
    if (json == null || at == null) return null;
    final parsed = DateTime.tryParse(at);
    if (parsed == null) return null;
    return (json: json, at: parsed);
  }

  static String _azkarKey(int chapterId) => 'azkar_cache_$chapterId';
  static String _azkarAtKey(int chapterId) => 'azkar_cache_at_$chapterId';

  /// Last successful chapter payload, kept so the azkar screens still open
  /// without a connection.
  static Future<void> saveAzkarCache(int chapterId, String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_azkarKey(chapterId), json);
    await prefs.setString(_azkarAtKey(chapterId), DateTime.now().toIso8601String());
  }

  static Future<({String json, DateTime at})?> azkarCache(int chapterId) async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_azkarKey(chapterId));
    final at = prefs.getString(_azkarAtKey(chapterId));
    if (json == null || at == null) return null;
    final parsed = DateTime.tryParse(at);
    if (parsed == null) return null;
    return (json: json, at: parsed);
  }
}
