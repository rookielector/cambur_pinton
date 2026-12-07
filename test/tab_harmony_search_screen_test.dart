import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cambur_pinton/core/constants/app_strings.dart';
import 'package:cambur_pinton/data/repositories/harmony_repository_impl.dart';
import 'package:cambur_pinton/domain/models/harmonic_key_model.dart';
import 'package:cambur_pinton/presentation/providers/harmony_search_provider.dart';
import 'package:cambur_pinton/presentation/screens/tab_credits_screen.dart';
import 'package:cambur_pinton/presentation/screens/tab_harmony_search_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'TabHarmonySearchScreen switches to Progresión Armónica Tonal and shows 4 degrees',
    (WidgetTester tester) async {
      final repo = HarmonyRepositoryImpl();
      await tester.runAsync(() => repo.initialize());
      final provider = HarmonySearchProvider(repo)..init();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: provider,
              builder: (context, _) => TabHarmonySearchScreen(provider: provider),
            ),
          ),
        ),
      );
      await tester.pump();

      // Initially in Escala o Tonalidad mode with 7 degrees
      expect(find.text(AppStrings.selectHarmonyMode), findsOneWidget);
      expect(find.text(AppStrings.harmonyModeScaleOrKey), findsOneWidget);
      expect(find.text(AppStrings.selectKey), findsOneWidget);
      expect(find.text('II'), findsOneWidget);
      expect(find.text('VII'), findsOneWidget);

      // Open Modo de Armonía dropdown and select Progresión Armónica Tonal
      await tester.tap(find.byType(DropdownButton<HarmonySelectionMode>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.harmonyModeTonalProgression).last);
      await tester.pumpAndSettle();

      // Label updates and only 4 degrees are shown
      expect(find.text(AppStrings.selectTonalKey), findsOneWidget);
      expect(find.text('I'), findsOneWidget);
      expect(find.text('V7'), findsOneWidget);
      expect(find.text('IV'), findsOneWidget);
      expect(find.text('V7/IV'), findsOneWidget);
      expect(find.text('II'), findsNothing);
      expect(find.text('VII'), findsNothing);

      // Select Re Mayor
      await tester.tap(find.byType(DropdownButton<HarmonicKeyModel>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Re Mayor').last);
      await tester.pumpAndSettle();

      expect(find.text('D, Re mayor'), findsOneWidget);

      await tester.tap(find.text('V7'));
      await tester.pumpAndSettle();
      expect(find.text('A7, La séptima dominante'), findsOneWidget);

      await tester.tap(find.text('IV'));
      await tester.pumpAndSettle();
      expect(find.text('G, Sol mayor'), findsOneWidget);

      await tester.tap(find.text('V7/IV'));
      await tester.pumpAndSettle();
      expect(find.text('D7, Re séptima dominante'), findsOneWidget);
    },
  );

  testWidgets('TabCreditsScreen displays bumped version 1.2.0', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TabCreditsScreen())),
    );
    expect(find.text('Versión 1.2.0 • Offline Edition'), findsOneWidget);
  });
}
