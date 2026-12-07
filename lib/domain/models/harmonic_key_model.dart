import 'harmonic_degree.dart';

class HarmonicKeyModel {
  static const String typeScale = 'scale';
  static const String typeTonalProgression = 'tonal_progression';

  final String id;
  final String name; // e.g. "Do Mayor", "La Menor"
  final String mode; // "major" or "minor"
  final String harmonyType; // "scale" or "tonal_progression"
  final List<HarmonicDegree> degrees;

  const HarmonicKeyModel({
    required this.id,
    required this.name,
    required this.mode,
    this.harmonyType = typeScale,
    required this.degrees,
  });

  factory HarmonicKeyModel.fromJson(Map<String, dynamic> json) {
    return HarmonicKeyModel(
      id: json['id'] as String,
      name: json['name'] as String,
      mode: json['mode'] as String,
      harmonyType: json['harmony_type'] as String? ?? typeScale,
      degrees: (json['degrees'] as List)
          .map((d) => HarmonicDegree.fromJson(d as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'mode': mode,
      if (harmonyType != typeScale) 'harmony_type': harmonyType,
      'degrees': degrees.map((d) => d.toJson()).toList(),
    };
  }

  HarmonicDegree? getDegree(String degreeName) {
    try {
      return degrees.firstWhere((d) => d.degree == degreeName);
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HarmonicKeyModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class HarmonicRoleMatch {
  final HarmonicKeyModel key;
  final HarmonicDegree degree;
  final String chordDisplayTitle;

  const HarmonicRoleMatch({
    required this.key,
    required this.degree,
    required this.chordDisplayTitle,
  });
}
