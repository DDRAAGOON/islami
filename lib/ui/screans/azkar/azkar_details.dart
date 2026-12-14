import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:islami/data/app_prefs.dart';
import 'package:islami/data/azkar_api.dart';
import 'package:islami/model/azkar_model.dart';
import 'package:islami/ui/utils/app_assets.dart';
import 'package:islami/ui/utils/app_colors.dart';
import 'package:islami/ui/utils/app_text_styles.dart';

class AzkarDetails extends StatefulWidget {
  static const routename = 'AzkarDetails';
  const AzkarDetails({super.key});

  @override
  State<AzkarDetails> createState() => _AzkarDetailsState();
}

class _AzkarDetailsState extends State<AzkarDetails> {
  AzkarChapter? _chapter;
  String? _error;
  bool _loading = true;
  bool _started = false;
  DateTime? _cachedAt;
  late AzkarCategory _category;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _category = ModalRoute.of(context)?.settings.arguments as AzkarCategory? ??
        AzkarCategory.morning;
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final raw = await AzkarApi.fetchRaw(_category.chapterId);
      final chapter = AzkarApi.parse(raw);
      await AppPrefs.saveAzkarCache(_category.chapterId, jsonEncode(raw));
      if (!mounted) return;
      setState(() {
        _chapter = chapter;
        _cachedAt = null;
        _loading = false;
      });
    } catch (e) {
      // No connection: fall back to the last good chapter so the card still opens.
      final cached = await AppPrefs.azkarCache(_category.chapterId);
      AzkarChapter? chapter;
      if (cached != null) {
        try {
          chapter = AzkarApi.parse(jsonDecode(cached.json));
        } catch (_) {
          chapter = null;
        }
      }
      if (!mounted) return;
      setState(() {
        if (chapter != null) {
          _chapter = chapter;
          _cachedAt = cached!.at;
          _error = null;
        } else {
          _error = e is AzkarException ? e.message : 'تعذر الاتصال بخدمة الأذكار';
        }
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _chapter?.titleAr ?? _category.titleAr;
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: AppColors.gold),
        ),
        title: Text(title, style: AppTextStyel.goldBold24),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Image.asset(AppAssets.leftPattern),
                Expanded(
                  child: Text(
                    _category.titleEn,
                    style: AppTextStyel.goldBold20,
                    textAlign: TextAlign.center,
                  ),
                ),
                Image.asset(AppAssets.rightPattern),
              ],
            ),
          ),
          if (_cachedAt != null) _buildCachedBanner(_cachedAt!),
          Expanded(child: _buildBody()),
          Image.asset(AppAssets.mosqueImage),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.gold),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                style: AppTextStyel.whiteBold16,
                textAlign: TextAlign.center,
              ),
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
        ),
      );
    }
    final items = _chapter!.items;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final zekr = items[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.black,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.gold, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                zekr.text,
                style: AppTextStyel.goldBold20,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('التكرار: ${zekr.count}', style: AppTextStyel.whiteBold14),
                  if (zekr.source.trim().isNotEmpty)
                    Flexible(
                      child: Text(
                        zekr.source,
                        style: AppTextStyel.whiteBold12,
                        textAlign: TextAlign.end,
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCachedBanner(DateTime at) {
    final hh = at.hour.toString().padLeft(2, '0');
    final mm = at.minute.toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
}
