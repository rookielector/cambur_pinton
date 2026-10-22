import '../../core/utils/cuatro_tuner.dart';

class MelodicNote {
  final int stringIndex; // 0: 4ª (La), 1: 3ª (Re), 2: 2ª (Fa#), 3: 1ª (Si)
  final int fret;        // 0 a 6
  final String noteEs;   // e.g. "Do", "Re", "Mi", "Fa#", etc.
  final String noteEn;   // e.g. "C", "D", "E", "F#", etc.
  final String octaveLabel; // e.g. "Sol4", "A3"
  final double frequency; // e.g. 220.0

  const MelodicNote({
    required this.stringIndex,
    required this.fret,
    required this.noteEs,
    required this.noteEn,
    required this.octaveLabel,
    required this.frequency,
  });

  String get stringName {
    switch (stringIndex) {
      case 0:
        return '4ª Cuerda (La)';
      case 1:
        return '3ª Cuerda (Re)';
      case 2:
        return '2ª Cuerda (Fa#)';
      case 3:
        return '1ª Cuerda (Si)';
      default:
        return '';
    }
  }

  String get fretLabel => fret == 0 ? 'Al Aire (Traste 0)' : 'Traste $fret';

  String get fullEsName => '$noteEs ($noteEn)';

  bool isSamePosition(int sIndex, int fIndex) {
    return stringIndex == sIndex && fret == fIndex;
  }

  bool isSameNoteName(String name) {
    return noteEs.toLowerCase() == name.toLowerCase() ||
        noteEn.toLowerCase() == name.toLowerCase();
  }

  /// Generates a complete list of all 28 notes available on the Cuatro
  /// within the first 6 frets (frets 0 to 6).
  static List<MelodicNote> generateFirst6FretsNotes() {
    final List<MelodicNote> notes = [];
    for (int stringIdx = 0; stringIdx < 4; stringIdx++) {
      for (int fretIdx = 0; fretIdx <= 6; fretIdx++) {
        final noteEs = CuatroTuner.getNoteNameEs(stringIdx, fretIdx);
        final noteEn = CuatroTuner.getNoteName(stringIdx, fretIdx);
        final freq = CuatroTuner.getFrequency(stringIdx, fretIdx);

        notes.add(MelodicNote(
          stringIndex: stringIdx,
          fret: fretIdx,
          noteEs: noteEs,
          noteEn: noteEn,
          octaveLabel: '$noteEs (${freq.toStringAsFixed(1)} Hz)',
          frequency: freq,
        ));
      }
    }
    return notes;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MelodicNote &&
          runtimeType == other.runtimeType &&
          stringIndex == other.stringIndex &&
          fret == other.fret;

  @override
  int get hashCode => stringIndex.hashCode ^ fret.hashCode;
}
