class Zekr {
  final String text;
  final int count;

  /// Not published by the API we read from; kept so a source can be shown when
  /// one is available.
  final String source;

  const Zekr({required this.text, required this.count, this.source = ''});
}

class AzkarChapter {
  final String titleAr;
  final List<Zekr> items;

  const AzkarChapter({required this.titleAr, required this.items});
}

/// The four azkar cards on the Time tab, and the Hisn Almuslim chapter each
/// one reads. Chapter ids come from https://www.hisnmuslim.com/api/ar/husn_ar.json
/// and every card is one GET to /api/ar/<chapterId>.json.
enum AzkarCategory {
  morning('Morning Azkar', 'أذكار الصباح والمساء', 27),
  evening('Evening Azkar', 'أذكار الصباح والمساء', 27),
  sleeping('Sleeping Azkar', 'أذكار النوم', 28),
  waking('Waking Azkar', 'أذكار الاستيقاظ من النوم', 1);

  final String titleEn;

  /// Used while loading or when the API cannot be reached; the API's own title
  /// replaces it once the chapter arrives.
  final String titleAr;

  final int chapterId;

  const AzkarCategory(this.titleEn, this.titleAr, this.chapterId);
}
