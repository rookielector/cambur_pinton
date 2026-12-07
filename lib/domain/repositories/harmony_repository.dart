import '../models/chord_model.dart';
import '../models/harmonic_key_model.dart';

abstract class HarmonyRepository {
  Future<void> initialize();
  List<ChordModel> getAllChords();
  List<HarmonicKeyModel> getKeys();
  List<HarmonicKeyModel> getMajorKeys();
  List<HarmonicKeyModel> getMinorKeys();
  List<HarmonicKeyModel> getTonalProgressions();
  ChordModel? getChordById(String chordId);
  List<ChordModel> getChordsByFrets(List<int> frets);
  List<HarmonicRoleMatch> findHarmonicRolesForChord(String chordId);
}
