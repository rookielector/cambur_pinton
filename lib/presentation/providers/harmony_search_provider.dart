import 'package:flutter/foundation.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/cuatro_audio_service.dart';
import '../../domain/models/chord_model.dart';
import '../../domain/models/harmonic_key_model.dart';
import '../../domain/repositories/harmony_repository.dart';

enum HarmonySelectionMode { scaleOrKey, tonalProgression }

class HarmonySearchProvider extends ChangeNotifier {
  final HarmonyRepository _repository;
  final CuatroAudioService _audioService = CuatroAudioService();

  HarmonySelectionMode _selectionMode = HarmonySelectionMode.scaleOrKey;
  List<HarmonicKeyModel> _scaleKeys = [];
  List<HarmonicKeyModel> _tonalProgressions = [];
  HarmonicKeyModel? _selectedKey;
  String _selectedDegree = 'I';
  ChordModel? _currentChord;

  HarmonySearchProvider(this._repository);

  HarmonySelectionMode get selectionMode => _selectionMode;
  List<HarmonicKeyModel> get allKeys => availableKeys;
  List<HarmonicKeyModel> get availableKeys =>
      _selectionMode == HarmonySelectionMode.scaleOrKey
      ? _scaleKeys
      : _tonalProgressions;
  List<String> get availableDegrees =>
      _selectionMode == HarmonySelectionMode.scaleOrKey
      ? AppStrings.romanDegrees
      : AppStrings.tonalProgressionDegrees;
  HarmonicKeyModel? get selectedKey => _selectedKey;
  String get selectedDegree => _selectedDegree;
  ChordModel? get currentChord => _currentChord;

  void init() {
    _scaleKeys = _repository.getKeys();
    _tonalProgressions = _repository.getTonalProgressions();
    if (availableKeys.isNotEmpty) {
      _selectedKey = availableKeys.first;
      _updateCurrentChord();
    }
  }

  void setSelectionMode(HarmonySelectionMode mode) {
    if (_selectionMode == mode) return;
    final previousKey = _selectedKey;
    _selectionMode = mode;

    final keys = availableKeys;
    if (keys.isEmpty) {
      _selectedKey = null;
    } else if (previousKey != null) {
      final targetId = mode == HarmonySelectionMode.tonalProgression
          ? '${previousKey.id}_tonal_prog'
          : previousKey.id.replaceFirst(RegExp(r'_tonal_prog$'), '');
      _selectedKey = keys.firstWhere(
        (k) => k.id == targetId || k.name == previousKey.name,
        orElse: () => keys.first,
      );
    } else {
      _selectedKey = keys.first;
    }

    if (!availableDegrees.contains(_selectedDegree)) {
      _selectedDegree = availableDegrees.first;
    }

    _updateCurrentChord();
    notifyListeners();
  }

  void selectKey(HarmonicKeyModel key) {
    _selectedKey = key;
    _updateCurrentChord();
    notifyListeners();
  }

  void selectDegree(String degree) {
    _selectedDegree = degree;
    _updateCurrentChord();
    notifyListeners();
  }

  void _updateCurrentChord() {
    if (_selectedKey == null) {
      _currentChord = null;
      return;
    }
    final degreeObj = _selectedKey!.getDegree(_selectedDegree);
    if (degreeObj != null) {
      _currentChord = _repository.getChordById(degreeObj.chordId);
    } else {
      _currentChord = null;
    }
  }

  void playCurrentChord() {
    if (_currentChord != null) {
      _audioService.playChord(_currentChord!.frets);
    }
  }

  void playSingleNote(int stringIndex, int fret) {
    _audioService.playNote(stringIndex: stringIndex, fret: fret);
  }
}
