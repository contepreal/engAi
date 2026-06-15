class VocabularyLookupResult {
  const VocabularyLookupResult({
    required this.query,
    required this.word,
    required this.ipa,
    required this.partOfSpeech,
    required this.meaningVi,
    required this.simpleMeaningEn,
    required this.examples,
    required this.workplaceExamples,
    required this.collocations,
    required this.commonMistakeVi,
    required this.memoryTipVi,
  });

  final String query;
  final String word;
  final String ipa;
  final String partOfSpeech;
  final String meaningVi;
  final String simpleMeaningEn;
  final List<String> examples;
  final List<String> workplaceExamples;
  final List<String> collocations;
  final String commonMistakeVi;
  final String memoryTipVi;

  factory VocabularyLookupResult.fromJson(Map<String, dynamic> json) {
    return VocabularyLookupResult(
      query: _string(json['query']),
      word: _string(json['word']),
      ipa: _string(json['ipa']),
      partOfSpeech: _string(json['partOfSpeech']),
      meaningVi: _string(json['meaningVi']),
      simpleMeaningEn: _string(json['simpleMeaningEn']),
      examples: _stringList(json['examples']),
      workplaceExamples: _stringList(json['workplaceExamples']),
      collocations: _stringList(json['collocations']),
      commonMistakeVi: _string(json['commonMistakeVi']),
      memoryTipVi: _string(json['memoryTipVi']),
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
