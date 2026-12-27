import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salah_plus/app.dart';

void main() {
  testWidgets('Salah Plus boots with Splash branding and zero crashes', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SalahPlusApp()));
    expect(find.text('SALAH PLUS'), findsOneWidget);
    expect(find.text('One App for Every Muslim'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
