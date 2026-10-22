import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cambur_pinton/presentation/widgets/cuatro_fretboard_widget.dart';

void main() {
  testWidgets('suggests a full barre for C major fingering', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CuatroFretboardWidget(frets: [3, 2, 1, 1])),
      ),
    );

    expect(find.byKey(const ValueKey('barre-indicator-1')), findsOneWidget);
  });

  testWidgets('suggests a barre when all strings share fret 2', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CuatroFretboardWidget(frets: [2, 2, 2, 2])),
      ),
    );

    expect(find.byKey(const ValueKey('barre-indicator-2')), findsOneWidget);
  });

  testWidgets('does not suggest a barre across an incompatible string', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CuatroFretboardWidget(frets: [2, 3, 1, 3])),
      ),
    );

    expect(find.byKey(const ValueKey('barre-indicator-3')), findsNothing);
  });

  testWidgets('does not suggest a barre when string 1 is open', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CuatroFretboardWidget(frets: [3, 3, 3, 0])),
      ),
    );

    expect(find.byKey(const ValueKey('barre-indicator-3')), findsNothing);
  });
}
