import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/melodic_training_provider.dart';
import '../../widgets/cuatro_fretboard_widget.dart';
import 'challenge_results_dialog.dart';

class MelodicEarTrainingExerciseView extends StatelessWidget {
  final MelodicTrainingProvider provider;

  const MelodicEarTrainingExerciseView({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    if (provider.isChallengeFinished) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        provider.consumeChallengeFinished();
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => ChallengeResultsDialog(
            provider: provider,
            onRetry: () => provider.startChallenge(),
          ),
        );
      });
    }

    final isAnswered = provider.answeredCurrentQuestion;
    final isCorrect = provider.lastAnswerCorrect;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Mode Bar (Libre vs Desafío Fácil vs Desafío Experto)
          _buildModeSelectorBar(context),

          const SizedBox(height: 12),

          // Challenge Timer & Score Header (if challenge active)
          if (provider.isChallengeActive) _buildChallengeStatusBar(context),

          // Sound Play & Listening Card (Without Metronome)
          _buildAudioCard(context),

          const SizedBox(height: 12),

          // Feedback Banner (Shown when user answers)
          if (isAnswered && provider.feedbackMessage != null)
            _buildFeedbackBanner(context, isCorrect ?? false),

          const SizedBox(height: 12),

          const Text(
            'Identifica la nota tocando en el diapasón o en los botones:',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),

          // Quick Note Buttons Selector (Do, Re, Mi, Fa, Sol, La, Si)
          _buildNoteButtonsGrid(context),

          const SizedBox(height: 16),

          // Interactive Fretboard Widget (Tap string & fret to answer)
          CuatroFretboardWidget(
            frets: provider.fretboardSelection,
            isInteractive: !isAnswered,
            maxFrets: 6,
            markerColor: isAnswered
                ? (isCorrect == true ? Colors.greenAccent : Colors.redAccent)
                : null,
            onFretTapped: (stringIndex, fret) {
              provider.submitFretboardAnswer(stringIndex, fret);
            },
          ),

          const SizedBox(height: 12),

          // Progressive Note Selector
          _buildNoteSelector(context),

          const SizedBox(height: 16),
          _buildPerformanceLegend(context),
        ],
      ),
    );
  }

  Widget _buildNoteSelector(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🎵 Notas del ejercicio (toca para agregar/quitar):',
            style: TextStyle(
              color: AppColors.accentGold,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: MelodicTrainingProvider.noteProgressionOrder.map((noteName) {
              final isActive = provider.activeNoteNames.contains(noteName);
              return GestureDetector(
                onTap: () => provider.toggleNoteInSelection(noteName),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.primaryAmber
                        : AppColors.backgroundCard.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isActive
                          ? AppColors.primaryAmber
                          : AppColors.textMuted.withValues(alpha: 0.4),
                      width: 1.5,
                    ),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: AppColors.primaryAmber.withValues(alpha: 0.4),
                              blurRadius: 6,
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    noteName,
                    style: TextStyle(
                      color: isActive ? Colors.white : AppColors.textMuted,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 4),
          const Text(
            'Sol y Mi son el punto de partida. Agrega notas progresivamente para aumentar el nivel.',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 10,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceLegend(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📊 Niveles del Desafío Auditivo (1 minuto / 60 BPM)',
            style: TextStyle(
              color: AppColors.accentGold,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          _buildLegendRow('🥉 Principiante', '1 – 15 aciertos',
              'Reconocimiento en desarrollo. ¡Sigue practicando!', Colors.orangeAccent),
          const SizedBox(height: 6),
          _buildLegendRow('🥈 Intermedio', '16 – 30 aciertos',
              'Buen oído musical. Respuesta rápida y precisa.', AppColors.accentCyan),
          const SizedBox(height: 6),
          _buildLegendRow('🥇 Experto', '31+ aciertos',
              'Oído absoluto. Identificación casi instantánea.', AppColors.accentGold),
        ],
      ),
    );
  }

  Widget _buildLegendRow(String level, String range, String desc, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                level,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                range,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            desc,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModeSelectorBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          _buildModeTab(
            label: 'Libre',
            mode: ExecutionMode.freePractice,
            icon: Icons.tune,
          ),
          _buildModeTab(
            label: 'Desafío Auditivo',
            mode: ExecutionMode.earChallenge,
            icon: Icons.hearing,
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab({
    required String label,
    required ExecutionMode mode,
    required IconData icon,
  }) {
    final isSelected = provider.executionMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => provider.setExecutionMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryAmber : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: isSelected ? Colors.white : AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChallengeStatusBar(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accentGold.withValues(alpha: 0.8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.timer, color: AppColors.accentGold, size: 20),
              const SizedBox(width: 6),
              Text(
                '${provider.remainingSeconds}s',
                style: const TextStyle(
                  color: AppColors.accentGold,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Icon(Icons.star, color: AppColors.primaryAmber, size: 18),
              const SizedBox(width: 4),
              Text(
                '${provider.score} pts',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.local_fire_department, color: Colors.orangeAccent, size: 18),
              Text(
                '${provider.currentStreak}',
                style: const TextStyle(
                  color: Colors.orangeAccent,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.stop_circle, color: Colors.redAccent, size: 24),
            onPressed: () => provider.stopChallenge(),
            tooltip: 'Detener Desafío',
          ),
        ],
      ),
    );
  }

  Widget _buildAudioCard(BuildContext context) {
    final isFreeMode = provider.executionMode == ExecutionMode.freePractice;

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 340),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'RECONOCIMIENTO AUDITIVO',
            style: TextStyle(
              color: AppColors.accentGold,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),

          // Big Sound Play Pulse Button
          GestureDetector(
            onTap: () => provider.playCurrentTargetNoteSound(),
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryAmber.withValues(alpha: 0.6),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.volume_up,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),
          const Text(
            'Toca para escuchar la nota',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),

          if (!isFreeMode && !provider.isChallengeActive) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.play_circle_fill, color: Colors.white),
                label: const Text(
                  'INICIAR DESAFÍO AUDITIVO (1 MIN)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryCopper,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => provider.startChallenge(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeedbackBanner(BuildContext context, bool isCorrect) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 340),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isCorrect
            ? Colors.green.withValues(alpha: 0.2)
            : Colors.red.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCorrect ? Colors.greenAccent : Colors.redAccent,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isCorrect ? Icons.check_circle : Icons.cancel,
            color: isCorrect ? Colors.greenAccent : Colors.redAccent,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              provider.feedbackMessage ?? '',
              style: TextStyle(
                color: isCorrect ? Colors.greenAccent : Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteButtonsGrid(BuildContext context) {
    final notes = ['Do', 'Re', 'Mi', 'Fa', 'Sol', 'La', 'Si'];
    final isAnswered = provider.answeredCurrentQuestion;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: notes.map((noteName) {
        return ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.backgroundCard,
            foregroundColor: AppColors.textPrimary,
            side: BorderSide(
              color: AppColors.primaryAmber.withValues(alpha: 0.5),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: isAnswered
              ? null
              : () => provider.submitNoteNameAnswer(noteName),
          child: Text(
            noteName,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        );
      }).toList(),
    );
  }
}
