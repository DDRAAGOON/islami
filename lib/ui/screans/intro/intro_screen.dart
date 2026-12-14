import 'package:flutter/material.dart';
import 'package:islami/data/app_prefs.dart';
import 'package:islami/ui/screans/home/home.dart';
import 'package:islami/ui/utils/app_assets.dart';
import 'package:islami/ui/utils/app_colors.dart';
import 'package:islami/ui/utils/app_text_styles.dart';

class IntroScreen extends StatefulWidget {
  static const routeName = 'IntroScreen';
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const List<String> _art = [
    AppAssets.islamiLogo,
    AppAssets.sebhaBd,
    AppAssets.hadethBg,
    AppAssets.mosque,
    AppAssets.splashImage,
  ];

  bool get _isLast => _page == _art.length - 1;

  Future<void> _finish() async {
    await AppPrefs.setIntroSeen();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, Home.routeName);
  }

  void _next() {
    if (_isLast) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  void _back() {
    if (_page == 0) return;
    _controller.previousPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _art.length,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: Image.asset(_art[index], fit: BoxFit.contain),
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Text(
                          'Welcome To Islami',
                          style: AppTextStyel.goldBold24,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Row(
                children: [
                  TextButton(
                    onPressed: _page == 0 ? null : _back,
                    child: Text(
                      'Back',
                      style: _page == 0
                          ? AppTextStyel.whiteBold16.copyWith(
                              color: AppColors.white.withValues(alpha: .35))
                          : AppTextStyel.goldBold20,
                    ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_art.length, (i) {
                        final selected = i == _page;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: selected ? 18 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.gold
                                : AppColors.white.withValues(alpha: .5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                  ),
                  TextButton(
                    onPressed: _next,
                    child: Text(
                      _isLast ? 'Start' : 'Next',
                      style: AppTextStyel.goldBold20,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
