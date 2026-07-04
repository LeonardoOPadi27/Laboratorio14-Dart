import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab14/main.dart';

void main() {
  testWidgets('Saboria muestra su navegación principal', (tester) async {
    await tester.pumpWidget(const SaboriaApp());
    await tester.pump();

    expect(find.text('SABORIA'), findsOneWidget);
    expect(find.text('Descubrir'), findsOneWidget);
    expect(find.text('Mi recetario'), findsOneWidget);
    expect(find.byIcon(Icons.search_rounded), findsOneWidget);
  });
}
