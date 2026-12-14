import 'package:flutter/material.dart';
import 'package:islami/ui/screans/azkar/azkar_details.dart';
import 'package:islami/ui/screans/hadeth_details/hadeth_details.dart';
import 'package:islami/ui/screans/home/home.dart';
import 'package:islami/ui/screans/intro/intro_screen.dart';
import 'package:islami/ui/screans/splash/splash_screen.dart';
import 'package:islami/ui/screans/sura_details/sura_details.dart';
import 'package:islami/ui/utils/app_colors.dart';
import 'ui/utils/app_constants.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppConstants.fillSuras();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(canvasColor: AppColors.gold),
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
      routes: {
        SplashScreen.routeName: (_) => const SplashScreen(),
        IntroScreen.routeName: (_) => const IntroScreen(),
        Home.routeName: (_) => const Home(),
        SuraDetails.routename: (_) => const SuraDetails(),
        HadethDetails.routename: (_) => const HadethDetails(),
        AzkarDetails.routename: (_) => const AzkarDetails(),
      },
    );
  }
}
