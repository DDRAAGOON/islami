import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:islami/data/app_prefs.dart';
import 'package:islami/data/prayer_times_api.dart';
import 'package:islami/model/azkar_model.dart';
import 'package:islami/model/prayer_times_model.dart';
import 'package:islami/ui/screans/azkar/azkar_details.dart';
import 'package:islami/ui/utils/app_assets.dart';
import 'package:islami/ui/utils/app_colors.dart';
import 'package:islami/ui/utils/app_text_styles.dart';

class TimeTab extends StatefulWidget {
  const TimeTab({super.key});

  @override
  State<TimeTab> createState() => _TimeTabState();
}

class _TimeTabState extends State<TimeTab> {
  PrayerTimesDM? _times;
  String? _error;
  bool _loading = true;
  DateTime? _cachedAt;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final city = await AppPrefs.city();
    final country = await AppPrefs.country();
    try {
      final raw = await PrayerTimesApi.fetchRaw(city, country);
      final times = PrayerTimesApi.parse(raw, city: city, country: country);
      await AppPrefs.savePrayerCache(jsonEncode(raw));
      if (!mounted) return;
      setState(() {
        _times = times;
        _cachedAt = null;
        _loading = false;
      });
    } catch (e) {
      // No connection: fall back to the last good payload so the tab still opens.
      final cached = await AppPrefs.prayerCache();
      PrayerTimesDM? times;
      if (cached != null) {
        try {
          times = PrayerTimesApi.parse(
            jsonDecode(cached.json),
            city: city,
            country: country,
          );
        } catch (_) {
          times = null;
        }
      }
      if (!mounted) return;
      setState(() {
        if (times != null) {
          _times = times;
          _cachedAt = cached!.at;
          _error = null;
        } else {
          _error = e is PrayerTimesException ? e.message : 'تعذر الاتصال بخدمة المواقيت';
        }
        _loading = false;
      });
    }
  }

  Future<void> _changeCity() async {
    final cityController = TextEditingController(text: await AppPrefs.city());
    final countryController =
        TextEditingController(text: await AppPrefs.country());
    if (!mounted) return;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.black,
        title: const Text('المدينة', style: AppTextStyel.goldBold24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: cityController,
              style: AppTextStyel.whiteBold16,
              decoration: const InputDecoration(
                labelText: 'المدينة',
                labelStyle: AppTextStyel.whiteBold14,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: countryController,
              style: AppTextStyel.whiteBold16,
              decoration: const InputDecoration(
                labelText: 'الدولة',
                labelStyle: AppTextStyel.whiteBold14,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء', style: AppTextStyel.whiteBold16),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حفظ', style: AppTextStyel.goldBold20),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final city = cityController.text.trim();
    final country = countryController.text.trim();
    if (city.isEmpty || country.isEmpty) return;
    await AppPrefs.setLocation(city, country);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppAssets.quranBackground),
          fit: BoxFit.fill,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              SizedBox(
                height: 60,
                child: Image.asset(AppAssets.islamiLogo, fit: BoxFit.contain),
              ),
              const SizedBox(height: 12),
              if (_loading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.gold),
                  ),
                )
              else if (_error != null)
                Expanded(child: _buildError())
              else
                Expanded(child: _buildContent(_times!)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_error!, style: AppTextStyel.whiteBold16, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.black,
            ),
            onPressed: _load,
            child: const Text('إعادة المحاولة', style: AppTextStyel.blackBold16),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(PrayerTimesDM times) {
    final next = times.nextPrayer(DateTime.now());
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        if (_cachedAt != null) _buildCachedBanner(_cachedAt!),
        _buildHeaderCard(times),
        const SizedBox(height: 16),
        _buildPrayerRow(times, next),
        const SizedBox(height: 12),
        if (next != null) _buildNextPrayer(next),
        const SizedBox(height: 20),
        const Text('Azkar', style: AppTextStyel.goldBold24),
        const SizedBox(height: 12),
        _buildAzkarGrid(),
      ],
    );
  }

  Widget _buildCachedBanner(DateTime at) {
    final hh = at.hour.toString().padLeft(2, '0');
    final mm = at.minute.toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, color: AppColors.gold, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'بيانات محفوظة · آخر تحديث $hh:$mm',
              style: AppTextStyel.whiteBold12,
            ),
          ),
          TextButton(
            onPressed: _load,
            child: const Text(
              'تحديث',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(PrayerTimesDM times) {
    const days = [
      'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'
    ];
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو',
      'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    final date = times.gregorianDate;
    final dateLabel = '${date.day} ${months[date.month - 1]}, ${date.year}';
    final weekday = times.weekdayAr.isNotEmpty
        ? times.weekdayAr
        : days[date.weekday - 1];

    return InkWell(
      onTap: _changeCity,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.gold,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  Text(dateLabel,
                      style: AppTextStyel.blackBold16, textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(times.city,
                      style: AppTextStyel.blackBold14, textAlign: TextAlign.center),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  const Text('Pray Time', style: AppTextStyel.blackBold24),
                  const SizedBox(height: 2),
                  Text(weekday, style: AppTextStyel.blackBold16),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Text('${times.hijriDay} ${times.hijriMonthAr}',
                      style: AppTextStyel.blackBold16, textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(times.hijriYear,
                      style: AppTextStyel.blackBold14, textAlign: TextAlign.center),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerRow(PrayerTimesDM times, PrayerTimeEntry? next) {
    return Row(
      children: [
        for (final prayer in times.prayers) ...[
          Expanded(child: _buildPrayerPill(prayer, prayer == next)),
          if (prayer != times.prayers.last) const SizedBox(width: 6),
        ],
      ],
    );
  }

  Widget _buildPrayerPill(PrayerTimeEntry prayer, bool isNext) {
    final time = TimeOfDay.fromDateTime(prayer.time);
    final label =
        '${time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod}:${time.minute.toString().padLeft(2, '0')}';
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: isNext ? AppColors.gold : AppColors.blackWithOpacity60,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold, width: 1.5),
      ),
      child: Column(
        children: [
          Text(
            prayer.nameAr,
            style: isNext ? AppTextStyel.blackBold14 : AppTextStyel.whiteBold12,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: isNext ? AppTextStyel.blackBold16 : AppTextStyel.whiteBold16,
            textAlign: TextAlign.center,
          ),
          Text(
            period,
            style: isNext ? AppTextStyel.blackBold14 : AppTextStyel.whiteBold12,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNextPrayer(PrayerTimeEntry next) {
    final remaining = next.time.difference(DateTime.now());
    final hours = remaining.inHours.clamp(0, 99);
    final minutes = (remaining.inMinutes % 60).clamp(0, 59);
    final label =
        '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.blackWithOpacity60,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.gold, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text('Next Pray - $label', style: AppTextStyel.goldBold20),
          ),
          const Icon(Icons.notifications_active, color: AppColors.gold),
        ],
      ),
    );
  }

  Widget _buildAzkarGrid() {
    const categories = AzkarCategory.values;
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: .95,
      children: [
        for (final category in categories) _buildAzkarCard(category),
      ],
    );
  }

  Widget _buildAzkarCard(AzkarCategory category) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.pushNamed(
        context,
        AzkarDetails.routename,
        arguments: category,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.gold, width: 1.5),
          color: AppColors.blackWithOpacity60,
        ),
        child: Stack(
          children: [
            Positioned(
              top: 6,
              right: 6,
              child: Opacity(
                opacity: .35,
                child: Image.asset(AppAssets.leftPattern, width: 46, height: 46),
              ),
            ),
            Center(
              child: Opacity(
                opacity: .9,
                child: Image.asset(AppAssets.islamiLogo, width: 96),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: Text(
                category.titleEn,
                style: AppTextStyel.whiteBold16,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
