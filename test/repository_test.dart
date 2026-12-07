import 'package:flutter_test/flutter_test.dart';
import 'package:cambur_pinton/data/repositories/harmony_repository_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('HarmonyRepositoryImpl loads 300 chords and 72 harmonies', () async {
    final repo = HarmonyRepositoryImpl();
    await repo.initialize();

    final chords = repo.getAllChords();
    expect(chords.length, 300);

    final keys = repo.getKeys();
    expect(keys.length, 72);

    final majorKeys = repo.getMajorKeys();
    expect(majorKeys.length, 12);

    final minorKeys = repo.getMinorKeys();
    expect(minorKeys.length, 12);
  });

  test('returns every chord that shares the same fret position', () async {
    final repo = HarmonyRepositoryImpl();
    await repo.initialize();

    final matches = repo.getChordsByFrets([2, 3, 1, 4]);

    expect(matches.length, 19);
    expect(matches.map((chord) => chord.id), contains('e_m7'));
    expect(matches.map((chord) => chord.id), contains('a_sharp_9'));
  });

  test('loads 24 tonal progressions without altering existing scale harmonies', () async {
    final repo = HarmonyRepositoryImpl();
    await repo.initialize();

    final progressions = repo.getTonalProgressions();
    expect(progressions.length, 24);
    expect(progressions.where((k) => k.mode == 'major').length, 12);
    expect(progressions.where((k) => k.mode == 'minor').length, 12);

    // Existing scale keys remain 72 and unaffected
    expect(repo.getKeys().length, 72);

    final dMajProg = progressions.firstWhere((k) => k.id == 'd_maj_tonal_prog');
    expect(dMajProg.name, 'Re Mayor');
    expect(dMajProg.degrees.map((d) => d.degree).toList(), ['I', 'V7', 'IV', 'V7/IV']);
    expect(dMajProg.getDegree('I')?.chordId, 'd_major');
    expect(dMajProg.getDegree('V7')?.chordId, 'a_dom7');
    expect(dMajProg.getDegree('IV')?.chordId, 'g_major');
    expect(dMajProg.getDegree('V7/IV')?.chordId, 'd_dom7');

    final bMinProg = progressions.firstWhere((k) => k.id == 'b_min_tonal_prog');
    expect(bMinProg.name, 'Si Menor');
    expect(bMinProg.getDegree('I')?.chordId, 'b_minor');
    expect(bMinProg.getDegree('V7')?.chordId, 'f_sharp_dom7');
    expect(bMinProg.getDegree('IV')?.chordId, 'e_minor');
    expect(bMinProg.getDegree('V7/IV')?.chordId, 'b_dom7');

    // Verify all chord_ids in all 24 progressions resolve to real chords
    for (final prog in progressions) {
      for (final deg in prog.degrees) {
        expect(repo.getChordById(deg.chordId), isNotNull, reason: '${prog.id} -> ${deg.chordId}');
      }
    }
  });
}
