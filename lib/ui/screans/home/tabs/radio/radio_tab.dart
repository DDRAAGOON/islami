import 'package:flutter/material.dart';
import 'package:islami/data/mp3quran_api.dart';
import 'package:islami/model/radio_model.dart';
import 'package:islami/ui/utils/app_assets.dart';
import 'package:islami/ui/utils/app_colors.dart';
import 'package:islami/ui/utils/app_text_styles.dart';
import 'package:just_audio/just_audio.dart';

class RadioTab extends StatefulWidget {
  const RadioTab({super.key});

  @override
  State<RadioTab> createState() => _RadioTabState();
}

class _RadioTabState extends State<RadioTab> {
  final AudioPlayer _player = AudioPlayer();
  int selectedTab = 0; // 0 = Radio, 1 = Reciters

  List<RadioStation> _radios = const [];
  List<Reciter> _reciters = const [];
  bool _loading = true;
  String? _error;

  String? _playingUrl;
  bool _buffering = false;

  @override
  void initState() {
    super.initState();
    _load();
    _player.playerStateStream.listen((state) {
      if (!mounted) return;
      if (state.processingState == ProcessingState.completed) {
        setState(() {
          _playingUrl = null;
          _buffering = false;
        });
      }
    });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final radios = await Mp3QuranApi.fetchRadios();
      final reciters = await Mp3QuranApi.fetchReciters();
      if (!mounted) return;
      setState(() {
        _radios = radios;
        _reciters = reciters;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is Mp3QuranException ? e.message : 'تعذر تحميل الإذاعات';
        _loading = false;
      });
    }
  }

  Future<void> _toggle(String url) async {
    if (_playingUrl == url) {
      await _player.pause();
      if (!mounted) return;
      setState(() {
        _playingUrl = null;
        _buffering = false;
      });
      return;
    }
    setState(() {
      _buffering = true;
      _playingUrl = url;
    });
    try {
      await _player.setUrl(url);
      await _player.play();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _playingUrl = null;
        _error = 'تعذر تشغيل هذا البث';
      });
    } finally {
      if (mounted) setState(() => _buffering = false);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppAssets.quranBackground),
          fit: BoxFit.cover,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            SizedBox(
              height: 100,
              child: Image.asset(AppAssets.islamiLogo, fit: BoxFit.contain),
            ),
            const SizedBox(height: 20),
            _buildTabButtons(),
            const SizedBox(height: 20),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.gold),
      );
    }
    if (_error != null && _radios.isEmpty && _reciters.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: AppTextStyel.whiteBold16),
            const SizedBox(height: 12),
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
    if (selectedTab == 0) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _radios.length,
        itemBuilder: (context, index) => _buildStationCard(
          name: _radios[index].name,
          url: _radios[index].url,
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _reciters.length,
      itemBuilder: (context, index) => _buildStationCard(
        name: _reciters[index].name,
        url: _reciters[index].suraUrl(1),
        subtitle: 'سورة الفاتحة',
      ),
    );
  }

  Widget _buildTabButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(child: _buildTabButton('Radio', 0)),
          const SizedBox(width: 10),
          Expanded(child: _buildTabButton('Reciters', 1)),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    final isSelected = selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() {
        selectedTab = index;
        _player.pause();
        _playingUrl = null;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.gold : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.gold, width: 2),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.black : AppColors.gold,
          ),
        ),
      ),
    );
  }

  Widget _buildStationCard({
    required String name,
    required String url,
    String? subtitle,
  }) {
    final isPlaying = _playingUrl == url;
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              fontFamily: 'JannaLT',
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black87,
                fontFamily: 'JannaLT',
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                if (!isPlaying)
                  Opacity(
                    opacity: 0.9,
                    child: Image.asset(
                      AppAssets.mosqueImage,
                      fit: BoxFit.fitWidth,
                      color: Colors.black,
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(child: _buildSoundWaves()),
                      const SizedBox(width: 100),
                      Expanded(
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: _buildSoundWaves(),
                        ),
                      ),
                    ],
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () => _toggle(url),
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.7),
                          shape: BoxShape.circle,
                        ),
                        child: _buffering && isPlaying
                            ? const Padding(
                                padding: EdgeInsets.all(14),
                                child: CircularProgressIndicator(
                                  color: AppColors.gold,
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                isPlaying ? Icons.pause : Icons.play_arrow,
                                color: AppColors.gold,
                                size: 30,
                              ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.volume_up,
                        color: AppColors.gold,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSoundWaves() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(15, (index) {
        final height = (10 + (index % 4) * 8).toDouble();
        return AnimatedContainer(
          duration: Duration(milliseconds: 300 + (index * 50)),
          curve: Curves.easeInOut,
          width: 3,
          height: height,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}
