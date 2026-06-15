class PhrasalVerbLesson {
  const PhrasalVerbLesson({
    required this.phrasalVerb,
    required this.meaningVi,
    required this.simpleMeaningEn,
    required this.useCases,
    required this.examples,
    required this.miniDialogue,
    required this.commonMistakeVi,
    required this.memoryTipVi,
    required this.practiceQuestion,
    required this.suggestedAnswer,
    required this.speakingDrillSentence,
  });

  final String phrasalVerb;
  final String meaningVi;
  final String simpleMeaningEn;
  final List<String> useCases;
  final List<String> examples;
  final List<String> miniDialogue;
  final String commonMistakeVi;
  final String memoryTipVi;
  final String practiceQuestion;
  final String suggestedAnswer;
  final String speakingDrillSentence;

  factory PhrasalVerbLesson.fromJson(Map<String, dynamic> json) {
    return PhrasalVerbLesson(
      phrasalVerb: _string(json['phrasalVerb']),
      meaningVi: _string(json['meaningVi']),
      simpleMeaningEn: _string(json['simpleMeaningEn']),
      useCases: _stringList(json['useCases']),
      examples: _stringList(json['examples']),
      miniDialogue: _stringList(json['miniDialogue']),
      commonMistakeVi: _string(json['commonMistakeVi']),
      memoryTipVi: _string(json['memoryTipVi']),
      practiceQuestion: _string(json['practiceQuestion']),
      suggestedAnswer: _string(json['suggestedAnswer']),
      speakingDrillSentence: _string(json['speakingDrillSentence']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phrasalVerb': phrasalVerb,
      'meaningVi': meaningVi,
      'simpleMeaningEn': simpleMeaningEn,
      'useCases': useCases,
      'examples': examples,
      'miniDialogue': miniDialogue,
      'commonMistakeVi': commonMistakeVi,
      'memoryTipVi': memoryTipVi,
      'practiceQuestion': practiceQuestion,
      'suggestedAnswer': suggestedAnswer,
      'speakingDrillSentence': speakingDrillSentence,
    };
  }

  void validate() {
    if (phrasalVerb.trim().isEmpty ||
        meaningVi.trim().isEmpty ||
        simpleMeaningEn.trim().isEmpty ||
        speakingDrillSentence.trim().isEmpty) {
      throw const FormatException(
        'Phrasal verb lesson is missing required fields.',
      );
    }
    if (useCases.isEmpty || examples.isEmpty || miniDialogue.isEmpty) {
      throw const FormatException(
        'Phrasal verb lesson needs examples and use cases.',
      );
    }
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
