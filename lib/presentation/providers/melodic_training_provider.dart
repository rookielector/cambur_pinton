import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/services/cuatro_audio_service.dart';
import '../../domain/models/melodic_note.dart';

enum ExerciseType { theory, readingSinging, earTraining }
enum ExecutionMode { freePractice, challengeEasy, challengeExpert, earChallenge }

class MelodicTrainingProvider extends ChangeNotifier {
  final CuatroAudioService _audioService = CuatroAudioService();

  ExerciseType _currentExercise = ExerciseType.theory;
  ExecutionMode _executionMode = ExecutionMode.freePractice;

  // Notes state
  // All 28 positions (frets 0-6 x 4 strings), filtered to natural notes only
  final List<MelodicNote> _allNotes = MelodicNote.generateFirst6FretsNotes()
      .where((n) => !n.noteEs.contains('#') && !n.noteEs.contains('♭') && !n.noteEs.contains('/'))
      .toList();

  // Progressive note selection: default Sol + Mi. Order for progressive unlock:
  static const List<String> noteProgressionOrder = ['Sol', 'Mi', 'La', 'Do', 'Re', 'Fa', 'Si'];
  List<String> _activeNoteNames = ['Sol', 'Mi'];
  MelodicNote? _currentNote;
  List<int> _fretboardSelection = [-1, -1, -1, -1];

  // Metronome State
  int _bpm = 60;
  bool _isMetronomeRunning = false;
  Timer? _metronomeTimer;
  int _currentBeat = 1;
  bool _autoAdvanceOnBeat = false;
  final int _beatsPerNote = 4;
  int _beatsRemainingForNote = 4;

  // Challenge (1 min evaluation) State
  bool _isChallengeActive = false;
  bool _isChallengeFinished = false;
  int _remainingSeconds = 60;
  Timer? _challengeTimer;
  int _correctCount = 0;
  int _incorrectCount = 0;
  int _currentStreak = 0;
  int _maxStreak = 0;
  int _score = 0;

  // Question Answer Feedback State
  bool _answeredCurrentQuestion = false;
  bool? _lastAnswerCorrect;
  String? _feedbackMessage;

  // Theory Tab Index
  int _theoryPageIndex = 0;

  // Getters
  ExerciseType get currentExercise => _currentExercise;
  ExecutionMode get executionMode => _executionMode;
  List<MelodicNote> get allNotes => _allNotes;
  MelodicNote? get currentNote => _currentNote;
  List<int> get fretboardSelection => _fretboardSelection;

  int get bpm => _bpm;
  bool get isMetronomeRunning => _isMetronomeRunning;
  int get currentBeat => _currentBeat;
  bool get autoAdvanceOnBeat => _autoAdvanceOnBeat;

  bool get isChallengeActive => _isChallengeActive;
  bool get isChallengeFinished => _isChallengeFinished;
  int get remainingSeconds => _remainingSeconds;
  int get correctCount => _correctCount;
  int get incorrectCount => _incorrectCount;
  int get currentStreak => _currentStreak;
  int get maxStreak => _maxStreak;
  int get score => _score;

  bool get answeredCurrentQuestion => _answeredCurrentQuestion;
  bool? get lastAnswerCorrect => _lastAnswerCorrect;
  String? get feedbackMessage => _feedbackMessage;
  int get theoryPageIndex => _theoryPageIndex;

  List<String> get activeNoteNames => List.unmodifiable(_activeNoteNames);

  /// Toggles a note in/out of the active selection.
  /// Enforces a minimum of 1 active note (cannot deselect last note).
  void toggleNoteInSelection(String noteName) {
    if (_activeNoteNames.contains(noteName)) {
      if (_activeNoteNames.length <= 1) return; // Keep at least 1 active
      _activeNoteNames = List.from(_activeNoteNames)..remove(noteName);
    } else {
      _activeNoteNames = List.from(_activeNoteNames)..add(noteName);
    }
    // Regenerate current note so it falls within the new active set
    _generateNextNote();
    notifyListeners();
  }

  double get accuracyPercentage {
    final total = _correctCount + _incorrectCount;
    if (total == 0) return 0.0;
    return (_correctCount / total) * 100.0;
  }

  /// Calculates the performance level obtained in 1-minute Ear Training challenge.
  /// Thresholds based on 60 BPM: max 60 notes/minute, but realistic reactions
  /// give: Principiante = 1-15, Intermedio = 16-30, Experto = 31+.
  String get evaluatedLevelName {
    if (_correctCount >= 31) {
      return '🥇 Nivel Experto';
    } else if (_correctCount >= 16) {
      return '🥈 Nivel Intermedio';
    } else if (_correctCount >= 1) {
      return '🥉 Nivel Principiante';
    } else {
      return '💭 Sin clasificar (0 aciertos)';
    }
  }

  MelodicTrainingProvider() {
    _generateNextNote();
  }

  void setExercise(ExerciseType type) {
    if (_currentExercise == type) return;
    _stopTimers();
    _currentExercise = type;
    _answeredCurrentQuestion = false;
    _lastAnswerCorrect = null;
    _feedbackMessage = null;
    _isChallengeFinished = false;

    if (_currentExercise != ExerciseType.theory) {
      _generateNextNote();
      if (_currentExercise == ExerciseType.earTraining) {
        Future.delayed(const Duration(milliseconds: 300), () {
          playCurrentTargetNoteSound();
        });
      }
    }
    notifyListeners();
  }

  void setTheoryPageIndex(int index) {
    _theoryPageIndex = index;
    notifyListeners();
  }

  void setExecutionMode(ExecutionMode mode) {
    _stopTimers();
    _executionMode = mode;
    _isChallengeActive = false;
    _isChallengeFinished = false;

    if (_executionMode == ExecutionMode.challengeEasy) {
      _bpm = 60;
    } else if (_executionMode == ExecutionMode.challengeExpert) {
      _bpm = 120;
    }
    notifyListeners();
  }

  void setBpm(int newBpm) {
    if (_executionMode != ExecutionMode.freePractice) return;
    _bpm = newBpm.clamp(40, 200);
    if (_isMetronomeRunning) {
      _restartMetronome();
    } else {
      notifyListeners();
    }
  }

  void toggleAutoAdvance() {
    _autoAdvanceOnBeat = !_autoAdvanceOnBeat;
    notifyListeners();
  }

  void toggleMetronome() {
    if (_isMetronomeRunning) {
      _stopMetronome();
    } else {
      _startMetronome();
    }
    notifyListeners();
  }

  void _startMetronome() {
    _isMetronomeRunning = true;
    _currentBeat = 1;
    _beatsRemainingForNote = _beatsPerNote;

    final intervalMs = (60000 / _bpm).round();
    _metronomeTimer?.cancel();
    _metronomeTimer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) {
      _onMetronomeTick();
    });
  }

  void _restartMetronome() {
    if (!_isMetronomeRunning) return;
    final intervalMs = (60000 / _bpm).round();
    _metronomeTimer?.cancel();
    _metronomeTimer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) {
      _onMetronomeTick();
    });
    notifyListeners();
  }

  void _stopMetronome() {
    _isMetronomeRunning = false;
    _metronomeTimer?.cancel();
    _metronomeTimer = null;
  }

  void _onMetronomeTick() {
    _currentBeat = (_currentBeat % 4) + 1;
    _audioService.playMetronomeClick(isAccent: _currentBeat == 1);

    // Auto-advance notes in Exercise 1 (Reading) on beat cycle in Challenge mode or when autoAdvanceOnBeat is true
    if (_currentExercise == ExerciseType.readingSinging) {
      if (_autoAdvanceOnBeat || _isChallengeActive) {
        _beatsRemainingForNote--;
        if (_beatsRemainingForNote <= 0) {
          _beatsRemainingForNote = _beatsPerNote;
          _generateNextNote();
        }
      }
    }

    notifyListeners();
  }

  // --- Challenge Mode Logic (1 Minute Evaluation) ---

  void startChallenge() {
    _stopTimers();
    _isChallengeActive = true;
    _isChallengeFinished = false;
    _remainingSeconds = 60;
    _correctCount = 0;
    _incorrectCount = 0;
    _currentStreak = 0;
    _maxStreak = 0;
    _score = 0;
    _answeredCurrentQuestion = false;
    _lastAnswerCorrect = null;
    _feedbackMessage = null;

    if (_executionMode == ExecutionMode.earChallenge) {
      _bpm = 60;
    }

    _generateNextNote();

    // Start metronome ONLY in Reading Exercise, NOT in Ear Training
    if (_currentExercise == ExerciseType.readingSinging) {
      _startMetronome();
    } else {
      _stopMetronome();
    }

    _challengeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 1) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _remainingSeconds = 0;
        stopChallenge();
      }
    });

    if (_currentExercise == ExerciseType.earTraining) {
      Future.delayed(const Duration(milliseconds: 300), () {
        playCurrentTargetNoteSound();
      });
    }

    notifyListeners();
  }

  void stopChallenge() {
    _stopTimers();
    _isChallengeActive = false;

    // Show results dialog ONLY for Ear Training challenge
    if (_currentExercise == ExerciseType.earTraining) {
      _isChallengeFinished = true;
    } else {
      _isChallengeFinished = false;
    }
    notifyListeners();
  }

  /// Consumes the challenge finished flag after the dialog is shown so it doesn't re-trigger on tab switch
  void consumeChallengeFinished() {
    _isChallengeFinished = false;
  }

  void _stopTimers() {
    _stopMetronome();
    _challengeTimer?.cancel();
    _challengeTimer = null;
  }

  // --- Note Generation & Answer Validation ---

  void _generateNextNote() {
    // Only pick from notes whose Spanish name is in the active selection
    final activeNotes = _allNotes
        .where((n) => _activeNoteNames.any((name) => n.noteEs.toLowerCase() == name.toLowerCase()))
        .toList();
    if (activeNotes.isEmpty) return;

    final random = Random();
    MelodicNote newNote;
    do {
      newNote = activeNotes[random.nextInt(activeNotes.length)];
    } while (activeNotes.length > 1 && newNote == _currentNote);

    _currentNote = newNote;
    _fretboardSelection = [-1, -1, -1, -1];

    if (_currentExercise == ExerciseType.readingSinging) {
      // In reading exercise, show target position on fretboard
      _fretboardSelection[_currentNote!.stringIndex] = _currentNote!.fret;
    }

    _answeredCurrentQuestion = false;
    _lastAnswerCorrect = null;
    _feedbackMessage = null;
  }

  void nextNote() {
    _generateNextNote();
    if (_currentExercise == ExerciseType.earTraining) {
      playCurrentTargetNoteSound();
    }
    notifyListeners();
  }

  void playCurrentTargetNoteSound() {
    if (_currentNote != null) {
      _audioService.playNote(
        stringIndex: _currentNote!.stringIndex,
        fret: _currentNote!.fret,
      );
    }
  }

  /// Called when user taps a fret on the CuatroFretboardWidget
  void submitFretboardAnswer(int stringIndex, int fret) {
    if (_currentNote == null || _answeredCurrentQuestion) return;

    _fretboardSelection = [-1, -1, -1, -1];
    _fretboardSelection[stringIndex] = fret;

    // Check exact position or same note pitch/name
    final isExactPos = _currentNote!.isSamePosition(stringIndex, fret);
    final tappedNoteEs = _allNotes
        .firstWhere(
          (n) => n.stringIndex == stringIndex && n.fret == fret,
          orElse: () => _currentNote!,
        )
        .noteEs;

    final isSameNoteName = _currentNote!.isSameNoteName(tappedNoteEs);

    final isCorrect = isExactPos || isSameNoteName;

    _processAnswer(isCorrect, tappedNoteEs);
  }

  /// Called when user taps a note name button (e.g. Do, Re, Mi...)
  void submitNoteNameAnswer(String noteNameEs) {
    if (_currentNote == null || _answeredCurrentQuestion) return;

    final isCorrect = _currentNote!.isSameNoteName(noteNameEs);
    _processAnswer(isCorrect, noteNameEs);
  }

  void _processAnswer(bool isCorrect, String userChoice) {
    _answeredCurrentQuestion = true;
    _lastAnswerCorrect = isCorrect;

    // Show correct note on fretboard
    _fretboardSelection = [-1, -1, -1, -1];
    _fretboardSelection[_currentNote!.stringIndex] = _currentNote!.fret;

    if (isCorrect) {
      _correctCount++;
      _currentStreak++;
      if (_currentStreak > _maxStreak) {
        _maxStreak = _currentStreak;
      }
      _score += 10 + (_currentStreak >= 3 ? 5 : 0);
      _feedbackMessage = '¡Correcto! 🎉 Es la nota ${_currentNote!.fullEsName}';
      _audioService.playCorrectFeedback();
    } else {
      _incorrectCount++;
      _currentStreak = 0;
      _feedbackMessage = '¡Fallo! ❌ La nota era ${_currentNote!.fullEsName} (${_currentNote!.stringName}, ${_currentNote!.fretLabel})';
      _audioService.playIncorrectFeedback();
    }

    notifyListeners();

    // Auto-advance after feedback in challenge mode or interactive practice.
    // In free practice, incorrect feedback shows longer (3s) so the player can read it.
    // In challenge mode it stays short (1.5s) to keep the rhythm.
    int delayMs;
    if (isCorrect) {
      delayMs = 900;
    } else if (_isChallengeActive) {
      delayMs = 1500; // Challenge: quick feedback
    } else {
      delayMs = 3000; // Free practice: more time to read the correct note
    }
    Future.delayed(Duration(milliseconds: delayMs), () {
      if ((_isChallengeActive || _currentExercise == ExerciseType.earTraining) &&
          !_isChallengeFinished) {
        nextNote();
      }
    });
  }

  @override
  void dispose() {
    _stopTimers();
    super.dispose();
  }
}
