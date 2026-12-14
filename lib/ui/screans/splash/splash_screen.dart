import 'dart:async';

import 'package:flutter/material.dart';
import 'package:islami/data/app_prefs.dart';
import 'package:islami/ui/screans/home/home.dart';
import 'package:islami/ui/screans/intro/intro_screen.dart';
import 'package:islami/ui/utils/app_assets.dart';

class SplashScreen extends StatefulWidget {
  static const routeName = 'SplashScreen';
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2200), _goNext);
  }

  Future<void> _goNext() async {
    final seenIntro = await AppPrefs.hasSeenIntro();
    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      seenIntro ? Home.routeName : IntroScreen.routeName,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox.expand(
        child: Image.asset(AppAssets.splashImage, fit: BoxFit.cover),
      ),
    );
  }
}
