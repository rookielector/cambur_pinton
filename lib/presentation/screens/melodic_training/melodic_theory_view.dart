import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/cuatro_audio_service.dart';
import '../../../domain/models/melodic_theory_topic.dart';
import '../../widgets/cuatro_fretboard_widget.dart';

class MelodicTheoryView extends StatefulWidget {
  const MelodicTheoryView({super.key});

  @override
  State<MelodicTheoryView> createState() => _MelodicTheoryViewState();
}

class _MelodicTheoryViewState extends State<MelodicTheoryView> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  int _selectedStringIndex = 0; // 0: 4ª (La), 1: 3ª (Re), 2: 2ª (Fa#), 3: 1ª (Si)
  int _selectedFret = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top Page Indicator & Navigation Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard.withValues(alpha: 0.6),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, size: 18),
                color: _currentPage > 0 ? AppColors.primaryAmber : AppColors.textMuted,
                onPressed: _currentPage > 0
                    ? () => _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        )
                    : null,
              ),

              // Page Title & Dots
              Column(
                children: [
                  Text(
                    _getPageTitle(_currentPage),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: List.generate(3, (idx) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: idx == _currentPage ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: idx == _currentPage
                              ? AppColors.primaryAmber
                              : AppColors.textMuted.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                ],
              ),

              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, size: 18),
                color: _currentPage < 2 ? AppColors.primaryAmber : AppColors.textMuted,
                onPressed: _currentPage < 2
                    ? () => _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        )
                    : null,
              ),
            ],
          ),
        ),

        // Lesson Pages Carousel
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (idx) {
              setState(() {
                _currentPage = idx;
              });
            },
            children: [
              _buildPage1Nomenclatura(),
              _buildPage2FigurasRitmo(),
              _buildPage3MapaCuatro(),
            ],
          ),
        ),
      ],
    );
  }

  String _getPageTitle(int page) {
    switch (page) {
      case 0:
        return '1. Nomenclatura y Alteraciones';
      case 1:
        return '2. Figuras y Tiempos';
      case 2:
        return '3. Notas en el Cuatro (Trastes 0-6)';
      default:
        return '';
    }
  }

  // --- PAGE 1: Nomenclatura Musical y Alteraciones ---
  Widget _buildPage1Nomenclatura() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoBanner(
            title: 'Las 7 Notas Musicales',
            subtitle:
                'Existen 7 notas musicales principales: Do, Re, Mi, Fa, Sol, La y Si. '
                'Algunas de ellas pueden tener alteraciones que modifican su tono: '
                'cuando el tono sube se denomina \u2728 Sostenido (Do\u266f, Re\u266f, Fa\u266f, Sol\u266f, La\u266f) '
                'y cuando el tono baja se denomina \u2b07\ufe0f Bemol (Re\u266d, Mi\u266d, Sol\u266d, La\u266d, Si\u266d). '
                'En los ejercicios de este m\u00f3dulo trabajaremos solo con las 7 notas naturales.',
            icon: Icons.music_note,
          ),
          const SizedBox(height: 16),
          const Text(
            'Las 7 Notas Naturales:',
            style: TextStyle(
              color: AppColors.accentGold,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          ...MelodicTheoryContent.notationPairs.map((pair) {
            return Card(
              color: AppColors.backgroundCard.withValues(alpha: 0.7),
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: AppColors.primaryAmber.withValues(alpha: 0.4),
                  width: 1.2,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    // Spanish note name badge
                    Container(
                      constraints: const BoxConstraints(minWidth: 54),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          pair.es,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // '=' separator
                    const Text(
                      '=',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 10),
                    // International (English) note name badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.accentCyan.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.accentCyan.withValues(alpha: 0.5)),
                      ),
                      child: Text(
                        pair.en,
                        style: const TextStyle(
                          color: AppColors.accentCyan,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        pair.description,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // --- PAGE 2: Figuras Musicales y Tiempos (Redonda a Semifusa) ---
  Widget _buildPage2FigurasRitmo() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoBanner(
            title: 'Figuras Musicales (De Redonda a Semifusa)',
            subtitle:
                'Las figuras representan la duración rítmica de los sonidos respecto al pulso (1 pulso = 1 Negra en tempo 4/4).',
            icon: Icons.timer,
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.15,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: MelodicTheoryContent.figures.map((fig) {
              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.backgroundCard.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primaryAmber.withValues(alpha: 0.4)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      fig.symbol,
                      style: const TextStyle(
                        fontSize: 28,
                        color: AppColors.accentGold,
                      ),
                    ),
                    Text(
                      fig.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryCopper.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        fig.beats,
                        style: const TextStyle(
                          color: AppColors.primaryAmber,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fig.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 9.5,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // --- PAGE 3: Mapa Interactivo de Notas en el Cuatro (Trastes 0 a 6) ---
  Widget _buildPage3MapaCuatro() {
    final selectedFrets = [-1, -1, -1, -1];
    selectedFrets[_selectedStringIndex] = _selectedFret;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildInfoBanner(
            title: 'Mapa de Notas (Trastes 0 al 6)',
            subtitle:
                'Selecciona una cuerda y traste para escuchar el sonido real y ver su ubicación exacta en el diapasón del cuatro.',
            icon: Icons.music_note,
          ),
          const SizedBox(height: 16),

          // String selector pills
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (stringIdx) {
                final names = ['4ª (La)', '3ª (Re)', '2ª (Fa#)', '1ª (Si)'];
                final isSelected = _selectedStringIndex == stringIdx;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(names[stringIdx]),
                    selected: isSelected,
                    selectedColor: AppColors.primaryAmber,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    backgroundColor: AppColors.backgroundCard,
                    onSelected: (val) {
                      if (val) {
                        setState(() {
                          _selectedStringIndex = stringIdx;
                        });
                        CuatroAudioService().playNote(
                          stringIndex: _selectedStringIndex,
                          fret: _selectedFret,
                        );
                      }
                    },
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 10),

          // Fully Scrollable Fret Selector Chips (Aire 0, Traste 1, 2, 3, 4, 5, Traste 6)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: List.generate(7, (fretIdx) {
                final isSelected = _selectedFret == fretIdx;
                final label = fretIdx == 0 ? 'Aire (0)' : 'Traste $fretIdx';
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(label),
                    selected: isSelected,
                    selectedColor: AppColors.secondaryCopper,
                    backgroundColor: AppColors.backgroundCard,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textMuted,
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (val) {
                      setState(() {
                        _selectedFret = fretIdx;
                      });
                      CuatroAudioService().playNote(
                        stringIndex: _selectedStringIndex,
                        fret: _selectedFret,
                      );
                    },
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 16),

          // Graphical Fretboard Widget
          CuatroFretboardWidget(
            frets: selectedFrets,
            isInteractive: true,
            maxFrets: 6,
            onFretTapped: (strIdx, fret) {
              setState(() {
                _selectedStringIndex = strIdx;
                _selectedFret = fret;
              });
              CuatroAudioService().playNote(stringIndex: strIdx, fret: fret);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBanner({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryAmber.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryAmber.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primaryAmber, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
