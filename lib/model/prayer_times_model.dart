class PrayerTimeEntry {
  final String nameAr;
  final String nameEn;
  final DateTime time;
  const PrayerTimeEntry(this.nameAr, this.nameEn, this.time);
}

class PrayerTimesDM {
  final String city;
  final String country;
  final DateTime gregorianDate;
  final String hijriDay;
  final String hijriMonthAr;
  final String hijriYear;
  final String weekdayAr;
  final List<PrayerTimeEntry> prayers;

  const PrayerTimesDM({
    required this.city,
    required this.country,
    required this.gregorianDate,
    required this.hijriDay,
    required this.hijriMonthAr,
    required this.hijriYear,
    required this.weekdayAr,
    required this.prayers,
  });

  /// The next prayer after [now], falling back to tomorrow's Fajr.
  PrayerTimeEntry? nextPrayer(DateTime now) {
    for (final p in prayers) {
      if (p.time.isAfter(now)) return p;
    }
    if (prayers.isEmpty) return null;
    final fajr = prayers.first;
    return PrayerTimeEntry(fajr.nameAr, fajr.nameEn, fajr.time.add(const Duration(days: 1)));
  }
}
