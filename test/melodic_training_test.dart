import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cambur_pinton/domain/models/melodic_note.dart';
import 'package:cambur_pinton/presentation/providers/melodic_training_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'),
      (MethodCall methodCall) async => null,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'),
      (MethodCall methodCall) async => null,
    );
  });

  group('Melodic Note Model Tests', () {
    test('generateFirst6FretsNotes generates exactly 28 note positions', () {
      final notes = MelodicNote.generateFirst6FretsNotes();
      expect(notes.length, equals(28));
    });

    test('Note string names and fret labels are correct', () {
      final notes = MelodicNote.generateFirst6FretsNotes();
      final openLa = notes.firstWhere((n) => n.stringIndex == 0 && n.fret == 0);
      expect(openLa.noteEs, equals('La'));
      expect(openLa.stringName, contains('4ª Cuerda'));
      expect(openLa.fretLabel, contains('Al Aire'));
    });
  });

  group('Melodic Training Provider Unit Tests', () {
    late MelodicTrainingProvider provider;

    setUp(() {
      provider = MelodicTrainingProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('Initial state is theory exercise and free practice', () {
      expect(provider.currentExercise, equals(ExerciseType.theory));
      expect(provider.executionMode, equals(ExecutionMode.freePractice));
      expect(provider.bpm, equals(60));
    });

    test('Changing execution mode updates BPM and resets challenge state', () {
      provider.setExecutionMode(ExecutionMode.challengeEasy);
      expect(provider.executionMode, equals(ExecutionMode.challengeEasy));
      expect(provider.bpm, equals(60));

      provider.setExecutionMode(ExecutionMode.challengeExpert);
      expect(provider.executionMode, equals(ExecutionMode.challengeExpert));
      expect(provider.bpm, equals(120));
    });

    test('Submitting correct fretboard answer increases score and streak', () {
      provider.setExercise(ExerciseType.earTraining);
      final currentTargetNote = provider.currentNote!;

      provider.submitFretboardAnswer(
        currentTargetNote.stringIndex,
        currentTargetNote.fret,
      );

      expect(provider.answeredCurrentQuestion, isTrue);
      expect(provider.lastAnswerCorrect, isTrue);
      expect(provider.correctCount, equals(1));
      expect(provider.currentStreak, equals(1));
      expect(provider.score, greaterThan(0));
    });

    test('Submitting incorrect note name answer resets streak', () {
      provider.setExercise(ExerciseType.earTraining);
      final currentTargetNote = provider.currentNote!;

      final wrongNoteName = currentTargetNote.noteEs == 'Do' ? 'Sol' : 'Do';

      provider.submitNoteNameAnswer(wrongNoteName);

      expect(provider.answeredCurrentQuestion, isTrue);
      expect(provider.lastAnswerCorrect, isFalse);
      expect(provider.incorrectCount, equals(1));
      expect(provider.currentStreak, equals(0));
    });
  });
}
