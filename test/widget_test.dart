import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islami/ui/screans/intro/intro_screen.dart';
import 'package:islami/ui/screans/splash/splash_screen.dart';

void main() {
  testWidgets('splash shows the designed splash artwork', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    expect(find.byType(Image), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('intro starts on the first page and moves forward',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: IntroScreen()));
    expect(find.text('Welcome To Islami'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome To Islami'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
  });
}
