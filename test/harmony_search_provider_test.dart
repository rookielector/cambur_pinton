import 'package:flutter_test/flutter_test.dart';
import 'package:cambur_pinton/core/constants/app_strings.dart';
import 'package:cambur_pinton/data/repositories/harmony_repository_impl.dart';
import 'package:cambur_pinton/presentation/providers/harmony_search_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('HarmonySearchProvider switches between scaleOrKey and tonalProgression', () async {
    final repo = HarmonyRepositoryImpl();
    await repo.initialize();

    final provider = HarmonySearchProvider(repo);
    provider.init();

    // Default mode: Escala o Tonalidad
    expect(provider.selectionMode, HarmonySelectionMode.scaleOrKey);
    expect(provider.availableKeys.length, 72);
    expect(provider.availableDegrees, AppStrings.romanDegrees);
    expect(provider.selectedKey?.id, 'c_maj');
    expect(provider.selectedDegree, 'I');
    expect(provider.currentChord?.id, 'c_major');

    // Select a degree that does not exist in tonalProgression (e.g., II)
    provider.selectDegree('II');
    expect(provider.currentChord?.id, 'd_minor');

    // Switch to Progresión Armónica Tonal
    provider.setSelectionMode(HarmonySelectionMode.tonalProgression);
    expect(provider.selectionMode, HarmonySelectionMode.tonalProgression);
    expect(provider.availableKeys.length, 24);
    expect(provider.availableDegrees, AppStrings.tonalProgressionDegrees);
    expect(provider.selectedKey?.id, 'c_maj_tonal_prog');
    expect(provider.selectedDegree, 'I');
    expect(provider.currentChord?.id, 'c_major');

    // Test Re Mayor tonal progression (D, A7, G, D7)
    final dMaj = provider.availableKeys.firstWhere((k) => k.id == 'd_maj_tonal_prog');
    provider.selectKey(dMaj);
    expect(provider.currentChord?.id, 'd_major');

    provider.selectDegree('V7');
    expect(provider.currentChord?.id, 'a_dom7');

    provider.selectDegree('IV');
    expect(provider.currentChord?.id, 'g_major');

    provider.selectDegree('V7/IV');
    expect(provider.currentChord?.id, 'd_dom7');

    // Test Si Menor tonal progression (Bm, F#7, Em, B7)
    final bMin = provider.availableKeys.firstWhere((k) => k.id == 'b_min_tonal_prog');
    provider.selectKey(bMin);
    provider.selectDegree('I');
    expect(provider.currentChord?.id, 'b_minor');

    provider.selectDegree('V7');
    expect(provider.currentChord?.id, 'f_sharp_dom7');

    provider.selectDegree('IV');
    expect(provider.currentChord?.id, 'e_minor');

    provider.selectDegree('V7/IV');
    expect(provider.currentChord?.id, 'b_dom7');

    // Switch back to Escala o Tonalidad: preserves equivalent key (b_min) and resets invalid degree V7/IV -> I
    provider.setSelectionMode(HarmonySelectionMode.scaleOrKey);
    expect(provider.availableKeys.length, 72);
    expect(provider.selectedKey?.id, 'b_min');
    expect(provider.selectedDegree, 'I');
    expect(provider.currentChord?.id, 'b_minor');
  });
}
