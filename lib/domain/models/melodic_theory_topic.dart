class NoteNotationPair {
  final String es; // e.g. "Do# / Re♭"
  final String en; // e.g. "C# / D♭"
  final String description; // e.g. "Do sostenido es igual a Re bemol (C# = D♭)."
  final bool isAlteration;

  const NoteNotationPair({
    required this.es,
    required this.en,
    required this.description,
    this.isAlteration = false,
  });
}

class MusicalFigureInfo {
  final String name;        // e.g. "Fusa"
  final String symbol;      // e.g. "𝅘𝅥𝅰"
  final String beats;       // e.g. "1/8 Tiempo"
  final String description; // e.g. "8 fusas equivalen a 1 pulso de negra."

  const MusicalFigureInfo({
    required this.name,
    required this.symbol,
    required this.beats,
    required this.description,
  });
}

class MelodicTheoryContent {
  static const List<NoteNotationPair> notationPairs = [
    NoteNotationPair(
      es: 'Do',
      en: 'C',
      description: 'Nota natural fundamental. Traste 1 de la 1ª cuerda (Si).',
    ),
    NoteNotationPair(
      es: 'Re',
      en: 'D',
      description: 'Nota natural. Cuerda 3ª al aire y traste 3 de la 1ª cuerda.',
    ),
    NoteNotationPair(
      es: 'Mi',
      en: 'E',
      description: 'Nota natural. Traste 2 de la 3ª cuerda.',
    ),
    NoteNotationPair(
      es: 'Fa',
      en: 'F',
      description: 'Nota natural. Traste 3 de la 3ª cuerda.',
    ),
    NoteNotationPair(
      es: 'Sol',
      en: 'G',
      description: 'Nota natural. Traste 5 de la 3ª cuerda.',
    ),
    NoteNotationPair(
      es: 'La',
      en: 'A',
      description: 'Nota natural. Cuerda 4ª y traste 4 de la 2ª cuerda.',
    ),
    NoteNotationPair(
      es: 'Si',
      en: 'B',
      description: 'Nota natural. Cuerda 1ª y traste 4 de la 3ª cuerda.',
    ),
  ];

  static const List<MusicalFigureInfo> figures = [
    MusicalFigureInfo(
      name: 'Redonda',
      symbol: '𝅝',
      beats: '4 Tiempos',
      description: 'Dura 4 impulsos completos del metrónomo.',
    ),
    MusicalFigureInfo(
      name: 'Blanca',
      symbol: '𝅗𝅥',
      beats: '2 Tiempos',
      description: 'Dura la mitad de una redonda (2 pulsaciones).',
    ),
    MusicalFigureInfo(
      name: 'Negra',
      symbol: '♩',
      beats: '1 Tiempo',
      description: 'Equivale a 1 pulso del metrónomo (Unidad base).',
    ),
    MusicalFigureInfo(
      name: 'Corchea',
      symbol: '♪',
      beats: '1/2 Tiempo',
      description: 'Entran 2 corcheas en 1 pulso de negra.',
    ),
    MusicalFigureInfo(
      name: 'Semicorchea',
      symbol: '𝅘𝅥𝅯',
      beats: '1/4 Tiempo',
      description: 'Entran 4 semicorcheas en 1 pulso de negra.',
    ),
    MusicalFigureInfo(
      name: 'Fusa',
      symbol: '𝅘𝅥𝅰',
      beats: '1/8 Tiempo',
      description: 'Entran 8 fusas en 1 pulso de negra (Rápida).',
    ),
    MusicalFigureInfo(
      name: 'Semifusa',
      symbol: '𝅘𝅥𝅱',
      beats: '1/16 Tiempo',
      description: 'Entran 16 semifusas en 1 pulso de negra (Ultrarrápida).',
    ),
  ];

  static const List<Map<String, String>> stringTuningGuide = [
    {
      'string': '4ª Cuerda',
      'note': 'La (A3)',
      'freq': '220.0 Hz',
      'desc': 'Cuerda superior. Trastes 0 a 6: La, La#, Si, Do, Do#, Re, Re#.'
    },
    {
      'string': '3ª Cuerda',
      'note': 'Re (D4)',
      'freq': '293.66 Hz',
      'desc': 'Cuerda central alta. Trastes 0 a 6: Re, Re#, Mi, Fa, Fa#, Sol, Sol#.'
    },
    {
      'string': '2ª Cuerda',
      'note': 'Fa# (F#4)',
      'freq': '369.99 Hz',
      'desc': 'Cuerda aguda. Trastes 0 a 6: Fa#, Sol, Sol#, La, La#, Si, Do.'
    },
    {
      'string': '1ª Cuerda',
      'note': 'Si (B3)',
      'freq': '246.94 Hz',
      'desc': 'Afinación reentrante (más grave que la 2ª y 3ª). Trastes 0 a 6: Si, Do, Do#, Re, Re#, Mi, Fa.'
    },
  ];
}
