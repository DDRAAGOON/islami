import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:islami/data/mp3quran_api.dart';
import 'package:islami/model/sura_model.dart';
import 'package:islami/ui/utils/app_assets.dart';
import 'package:islami/ui/utils/app_colors.dart';
import 'package:islami/ui/utils/app_text_styles.dart';
import 'package:just_audio/just_audio.dart';

class SuraDetails extends StatefulWidget {
  static const routename = 'SuraDetails';
  const SuraDetails({super.key});

  @override
  State<SuraDetails> createState() => _SuraDetailsState();
}

class _SuraDetailsState extends State<SuraDetails> {
  final AudioPlayer _player = AudioPlayer();
  late SuraDM sura;
  String suraContent = '';
  bool _loading = true;
  bool _buffering = false;
  bool _playing = false;

  static String? _server;

  @override
  void initState() {
    super.initState();
    _player.playerStateStream.listen((state) {
      if (!mounted) return;
      if (state.processingState == ProcessingState.completed) {
        setState(() => _playing = false);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sura = ModalRoute.of(context)!.settings.arguments as SuraDM;
    if (_loading) _readSuraContent();
  }

  Future<void> _readSuraContent() async {
    try {
      final content =
          await rootBundle.loadString('assets/files/quran/${sura.index}.txt');
      final lines = content.trim().split('\n');
      for (var i = 0; i < lines.length; i++) {
        lines[i] = '${lines[i]}[${i + 1}]';
      }
      if (!mounted) return;
      setState(() {
        suraContent = lines.join();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        suraContent = 'تعذر تحميل السورة';
        _loading = false;
      });
    }
  }

  Future<String> _serverUrl() async {
    if (_server != null) return _server!;
    try {
      final reciters = await Mp3QuranApi.fetchReciters();
      _server = reciters.isNotEmpty
          ? reciters.first.serverUrl
          : Mp3QuranApi.fallbackServer;
    } catch (_) {
      _server = Mp3QuranApi.fallbackServer;
    }
    return _server!;
  }

  Future<void> _toggleAudio() async {
    if (_playing) {
      await _player.pause();
      if (!mounted) return;
      setState(() => _playing = false);
      return;
    }
    setState(() => _buffering = true);
    try {
      if (_player.audioSource == null) {
        final server = await _serverUrl();
        final url = ReciterServer(server).suraUrl(sura.index);
        await _player.setUrl(url);
      }
      await _player.play();
      if (!mounted) return;
      setState(() {
        _playing = true;
        _buffering = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _playing = false;
        _buffering = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تشغيل التلاوة')),
      );
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: AppColors.gold),
        ),
        title: Text(sura.nameEn, style: AppTextStyel.goldBold24),
        actions: [
          IconButton(
            tooltip: 'تشغيل التلاوة',
            onPressed: _buffering ? null : _toggleAudio,
            icon: _buffering
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: AppColors.gold,
                      strokeWidth: 2,
                    ),
                  )
                : Icon(
                    _playing ? Icons.pause_circle : Icons.play_circle,
                    color: AppColors.gold,
                    size: 28,
                  ),
          ),
        ],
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
                    sura.nameAr,
                    style: AppTextStyel.goldBold24,
                    textAlign: TextAlign.center,
                  ),
                ),
                Image.asset(AppAssets.rightPattern),
              ],
            ),
          ),
          if (_loading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: AppColors.gold),
              ),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    suraContent,
                    style: AppTextStyel.goldBold20,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ),
            ),
          Image.asset(AppAssets.mosqueImage),
        ],
      ),
    );
  }
}

class ReciterServer {
  final String serverUrl;
  const ReciterServer(this.serverUrl);
  String suraUrl(int suraIndex) =>
      '$serverUrl${suraIndex.toString().padLeft(3, '0')}.mp3';
}
