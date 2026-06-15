class VocabularyItem {
  const VocabularyItem({
    required this.word,
    required this.ipa,
    required this.partOfSpeech,
    required this.meaningVi,
    required this.simpleMeaningEn,
    required this.exampleSentence,
    required this.workplaceSentence,
    required this.collocations,
    required this.commonMistakeVi,
    required this.memoryTipVi,
    required this.imagePrompt,
    this.imageBase64,
    this.imageUrl,
    required this.speakLoop,
    required this.quizQuestion,
    required this.quizOptions,
    required this.correctAnswer,
  });

  final String word;
  final String ipa;
  final String partOfSpeech;
  final String meaningVi;
  final String simpleMeaningEn;
  final String exampleSentence;
  final String workplaceSentence;
  final List<String> collocations;
  final String commonMistakeVi;
  final String memoryTipVi;
  final String imagePrompt;
  final String? imageBase64;
  final String? imageUrl;
  final List<String> speakLoop;
  final String quizQuestion;
  final List<String> quizOptions;
  final String correctAnswer;

  factory VocabularyItem.fromJson(Map<String, dynamic> json) {
    return VocabularyItem(
      word: _string(json['word']),
      ipa: _string(json['ipa']),
      partOfSpeech: _string(json['partOfSpeech']),
      meaningVi: _string(json['meaningVi']),
      simpleMeaningEn: _string(json['simpleMeaningEn']),
      exampleSentence: _string(json['exampleSentence']),
      workplaceSentence: _string(json['workplaceSentence']),
      collocations: _stringList(json['collocations']),
      commonMistakeVi: _string(json['commonMistakeVi']),
      memoryTipVi: _string(json['memoryTipVi']),
      imagePrompt: _string(json['imagePrompt']),
      imageBase64: _nullableString(json['imageBase64']),
      imageUrl: _nullableString(json['imageUrl']),
      speakLoop: _stringList(json['speakLoop']),
      quizQuestion: _string(json['quizQuestion']),
      quizOptions: _stringList(json['quizOptions']),
      correctAnswer: _string(json['correctAnswer']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'word': word,
      'ipa': ipa,
      'partOfSpeech': partOfSpeech,
      'meaningVi': meaningVi,
      'simpleMeaningEn': simpleMeaningEn,
      'exampleSentence': exampleSentence,
      'workplaceSentence': workplaceSentence,
      'collocations': collocations,
      'commonMistakeVi': commonMistakeVi,
      'memoryTipVi': memoryTipVi,
      'imagePrompt': imagePrompt,
      'imageBase64': imageBase64,
      'imageUrl': imageUrl,
      'speakLoop': speakLoop,
      'quizQuestion': quizQuestion,
      'quizOptions': quizOptions,
      'correctAnswer': correctAnswer,
    };
  }

  VocabularyItem copyWith({
    String? word,
    String? ipa,
    String? partOfSpeech,
    String? meaningVi,
    String? simpleMeaningEn,
    String? exampleSentence,
    String? workplaceSentence,
    List<String>? collocations,
    String? commonMistakeVi,
    String? memoryTipVi,
    String? imagePrompt,
    String? imageBase64,
    String? imageUrl,
    List<String>? speakLoop,
    String? quizQuestion,
    List<String>? quizOptions,
    String? correctAnswer,
  }) {
    return VocabularyItem(
      word: word ?? this.word,
      ipa: ipa ?? this.ipa,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      meaningVi: meaningVi ?? this.meaningVi,
      simpleMeaningEn: simpleMeaningEn ?? this.simpleMeaningEn,
      exampleSentence: exampleSentence ?? this.exampleSentence,
      workplaceSentence: workplaceSentence ?? this.workplaceSentence,
      collocations: collocations ?? this.collocations,
      commonMistakeVi: commonMistakeVi ?? this.commonMistakeVi,
      memoryTipVi: memoryTipVi ?? this.memoryTipVi,
      imagePrompt: imagePrompt ?? this.imagePrompt,
      imageBase64: imageBase64 ?? this.imageBase64,
      imageUrl: imageUrl ?? this.imageUrl,
      speakLoop: speakLoop ?? this.speakLoop,
      quizQuestion: quizQuestion ?? this.quizQuestion,
      quizOptions: quizOptions ?? this.quizOptions,
      correctAnswer: correctAnswer ?? this.correctAnswer,
    );
  }

  void validate() {
    final fields = {
      'word': word,
      'ipa': ipa,
      'partOfSpeech': partOfSpeech,
      'meaningVi': meaningVi,
      'simpleMeaningEn': simpleMeaningEn,
      'exampleSentence': exampleSentence,
      'workplaceSentence': workplaceSentence,
      'imagePrompt': imagePrompt,
      'quizQuestion': quizQuestion,
      'correctAnswer': correctAnswer,
    };

    for (final entry in fields.entries) {
      if (entry.value.trim().isEmpty) {
        throw FormatException('Vocabulary field ${entry.key} is empty.');
      }
    }
    if (collocations.length != 3) {
      throw const FormatException('Each vocabulary item needs 3 collocations.');
    }
    if (speakLoop.length != 10) {
      throw const FormatException(
        'Each vocabulary item needs 10 speak loop items.',
      );
    }
    if (quizOptions.length != 4) {
      throw const FormatException('Each vocabulary item needs 4 quiz options.');
    }
  }

  static String _string(Object? value) => value?.toString().trim() ?? '';

  static String? _nullableString(Object? value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) {
      return null;
    }
    return text;
  }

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
