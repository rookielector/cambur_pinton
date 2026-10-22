import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/melodic_training_provider.dart';
import '../../widgets/cuatro_fretboard_widget.dart';

class MelodicReadingExerciseView extends StatelessWidget {
  final MelodicTrainingProvider provider;

  const MelodicReadingExerciseView({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final note = provider.currentNote;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Execution Mode Selector Bar (Práctica Libre vs Desafío Fácil vs Desafío Experto)
          _buildModeSelectorBar(context),

          const SizedBox(height: 12),

          // Challenge Timer Bar (visible during Challenge Mode)
          if (provider.isChallengeActive) _buildChallengeStatusBar(context),

          // Target Note Display Card
          if (note != null) _buildNoteTargetCard(context, note),

          const SizedBox(height: 12),

          // Action Buttons: Escuchar Tono & Siguiente Nota (Placed BEFORE fretboard so no scroll is needed)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.volume_up, color: Colors.white, size: 18),
                label: const Text('Escuchar Tono'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryCopper,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => provider.playCurrentTargetNoteSound(),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.skip_next, color: Colors.white, size: 18),
                label: const Text('Siguiente Nota'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryAmber,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => provider.nextNote(),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Interactive Metronome Controls Box
          _buildMetronomeBox(context),

          const SizedBox(height: 16),

          // Fretboard Visual Highlight
          CuatroFretboardWidget(
            frets: provider.fretboardSelection,
            isInteractive: false,
            maxFrets: 6,
          ),

          const SizedBox(height: 16),

          // Progressive Note Selector
          _buildNoteSelector(context),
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
            label: 'Desafío (Fácil)',
            mode: ExecutionMode.challengeEasy,
            icon: Icons.speed,
          ),
          _buildModeTab(
            label: 'Desafío (Experto)',
            mode: ExecutionMode.challengeExpert,
            icon: Icons.bolt,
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
          // Remaining Time Counter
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

          // Auto advance indicator notice
          const Flexible(
            child: Text(
              'Las notas cambian con el pulso',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.accentCyan,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Stop Challenge Button
          IconButton(
            icon: const Icon(Icons.stop_circle, color: Colors.redAccent, size: 24),
            onPressed: () => provider.stopChallenge(),
            tooltip: 'Detener Desafío',
          ),
        ],
      ),
    );
  }

  Widget _buildNoteTargetCard(BuildContext context, note) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 340),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryAmber.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'NOTA A ENTONAR / TOCAR',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                note.noteEs,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '(${note.noteEn})',
                style: const TextStyle(
                  color: AppColors.accentGold,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Chip(
                backgroundColor: Colors.black26,
                label: Text(
                  note.stringName,
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
              const SizedBox(width: 8),
              Chip(
                backgroundColor: Colors.black26,
                label: Text(
                  note.fretLabel,
                  style: const TextStyle(color: AppColors.accentGold, fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetronomeBox(BuildContext context) {
    final isFreeMode = provider.executionMode == ExecutionMode.freePractice;

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 340),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Metronome BPM Display
              Row(
                children: [
                  const Icon(Icons.av_timer, color: AppColors.accentCyan, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Metrónomo: ${provider.bpm} BPM',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),

              // Start / Stop Metronome Button
              ElevatedButton.icon(
                icon: Icon(
                  provider.isMetronomeRunning ? Icons.pause : Icons.play_arrow,
                  size: 18,
                ),
                label: Text(provider.isMetronomeRunning ? 'Pausar' : 'Iniciar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: provider.isMetronomeRunning
                      ? Colors.orangeAccent
                      : AppColors.primaryAmber,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => provider.toggleMetronome(),
              ),
            ],
          ),

          // Beats Visualizer (1, 2, 3, 4)
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (beatIdx) {
              final beatNum = beatIdx + 1;
              final isActive = provider.isMetronomeRunning && provider.currentBeat == beatNum;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.symmetric(horizontal: 6),
                width: isActive ? 24 : 16,
                height: isActive ? 24 : 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? (beatNum == 1 ? AppColors.accentCyan : AppColors.primaryAmber)
                      : AppColors.textMuted.withValues(alpha: 0.3),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: (beatNum == 1 ? AppColors.accentCyan : AppColors.primaryAmber)
                                .withValues(alpha: 0.8),
                            blurRadius: 10,
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    '$beatNum',
                    style: TextStyle(
                      color: isActive ? Colors.black : AppColors.textMuted,
                      fontSize: isActive ? 11 : 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }),
          ),

          // BPM Slider for Free Practice Mode
          if (isFreeMode) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('40', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
                Expanded(
                  child: Slider(
                    value: provider.bpm.toDouble(),
                    min: 40,
                    max: 200,
                    divisions: 160,
                    activeColor: AppColors.primaryAmber,
                    inactiveColor: AppColors.cardBorder,
                    label: '${provider.bpm} BPM',
                    onChanged: (val) => provider.setBpm(val.toInt()),
                  ),
                ),
                const Text('200', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
              ],
            ),
          ],

          // Start Challenge Button if in Challenge mode and not running
          if (!isFreeMode && !provider.isChallengeActive) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.play_circle_fill, color: Colors.white),
                label: const Text(
                  'INICIAR DESAFÍO DE LECTURA (1 MIN)',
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
}
