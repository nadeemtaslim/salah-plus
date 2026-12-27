import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salah_plus/app.dart';

void main() {
  testWidgets('Salah Plus boots with animated Splash branding and zero crashes', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SalahPlusApp()));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('SALAH PLUS'), findsOneWidget);
    expect(find.text('By Haji Nadeem Taslim'), findsOneWidget);
    expect(find.text('One App for Every Muslim'), findsOneWidget);
    // Advance past the 1850ms animated splash timer to navigate to onboarding/home
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
