import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/melodic_training_provider.dart';
import 'melodic_ear_training_exercise_view.dart';
import 'melodic_reading_exercise_view.dart';
import 'melodic_theory_view.dart';

class TabMelodicTrainingScreen extends StatefulWidget {
  final MelodicTrainingProvider? provider;

  const TabMelodicTrainingScreen({
    super.key,
    this.provider,
  });

  @override
  State<TabMelodicTrainingScreen> createState() => _TabMelodicTrainingScreenState();
}

class _TabMelodicTrainingScreenState extends State<TabMelodicTrainingScreen> {
  late final MelodicTrainingProvider _provider;
  bool _ownsProvider = false;

  @override
  void initState() {
    super.initState();
    if (widget.provider != null) {
      _provider = widget.provider!;
    } else {
      _provider = MelodicTrainingProvider();
      _ownsProvider = true;
    }
  }

  @override
  void dispose() {
    if (_ownsProvider) {
      _provider.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) {
        return Column(
          children: [
            // Top Section Segment Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.backgroundCard.withValues(alpha: 0.9),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.school, color: AppColors.primaryAmber, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Entrenamiento Melódico',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Primeros 6 Trastes del Cuatro Venezolano',
                    style: TextStyle(
                      color: AppColors.accentGold,
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Segmented Control Tabs
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black38,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        _buildNavSegment(
                          label: 'Teoría',
                          icon: Icons.menu_book,
                          type: ExerciseType.theory,
                        ),
                        _buildNavSegment(
                          label: 'Lectura',
                          icon: Icons.graphic_eq,
                          type: ExerciseType.readingSinging,
                        ),
                        _buildNavSegment(
                          label: 'Oído',
                          icon: Icons.hearing,
                          type: ExerciseType.earTraining,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Active View Content
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _buildActiveExerciseView(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNavSegment({
    required String label,
    required IconData icon,
    required ExerciseType type,
  }) {
    final isSelected = _provider.currentExercise == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => _provider.setExercise(type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryAmber : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveExerciseView() {
    switch (_provider.currentExercise) {
      case ExerciseType.theory:
        return const MelodicTheoryView();
      case ExerciseType.readingSinging:
        return MelodicReadingExerciseView(provider: _provider);
      case ExerciseType.earTraining:
        return MelodicEarTrainingExerciseView(provider: _provider);
    }
  }
}
