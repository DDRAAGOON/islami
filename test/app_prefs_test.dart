import 'package:flutter_test/flutter_test.dart';
import 'package:islami/data/app_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('prayer times cache round trips with its timestamp', () async {
    expect(await AppPrefs.prayerCache(), isNull);

    await AppPrefs.savePrayerCache('{"code":200}');

    final cached = await AppPrefs.prayerCache();
    expect(cached, isNotNull);
    expect(cached!.json, '{"code":200}');
    expect(
      cached.at.isAfter(DateTime.now().subtract(const Duration(minutes: 1))),
      isTrue,
    );
  });

  test('prayer city defaults to Cairo and is remembered once changed', () async {
    expect(await AppPrefs.city(), 'Cairo');
    expect(await AppPrefs.country(), 'Egypt');

    await AppPrefs.setLocation('Alexandria', 'Egypt');

    expect(await AppPrefs.city(), 'Alexandria');
    expect(await AppPrefs.country(), 'Egypt');
  });

  test('intro is unseen until it is marked seen', () async {
    expect(await AppPrefs.hasSeenIntro(), isFalse);
    await AppPrefs.setIntroSeen();
    expect(await AppPrefs.hasSeenIntro(), isTrue);
  });

  test('azkar cache is kept per chapter with its timestamp', () async {
    expect(await AppPrefs.azkarCache(28), isNull);

    await AppPrefs.saveAzkarCache(28, '{"أذكار النوم":[]}');

    final cached = await AppPrefs.azkarCache(28);
    expect(cached, isNotNull);
    expect(cached!.json, '{"أذكار النوم":[]}');
    expect(await AppPrefs.azkarCache(1), isNull, reason: 'per chapter, not global');
  });
}
