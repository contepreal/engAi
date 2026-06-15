class ProfessionalEnglishResult {
  const ProfessionalEnglishResult({
    required this.originalVi,
    required this.natural,
    required this.moreProfessional,
    required this.moreDirect,
    required this.moreDiplomatic,
    required this.explanationVi,
    required this.usefulPhrases,
  });

  final String originalVi;
  final String natural;
  final String moreProfessional;
  final String moreDirect;
  final String moreDiplomatic;
  final String explanationVi;
  final List<String> usefulPhrases;

  factory ProfessionalEnglishResult.fromJson(Map<String, dynamic> json) {
    return ProfessionalEnglishResult(
      originalVi: _string(json['originalVi']),
      natural: _string(json['natural']),
      moreProfessional: _string(json['moreProfessional']),
      moreDirect: _string(json['moreDirect']),
      moreDiplomatic: _string(json['moreDiplomatic']),
      explanationVi: _string(json['explanationVi']),
      usefulPhrases: _stringList(json['usefulPhrases']),
    );
  }

  static String _string(Object? value) => value?.toString().trim() ?? '';

  static List<String> _stringList(Object? value) {
    if (value is List) {
      return value
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    return const [];
  }
}
