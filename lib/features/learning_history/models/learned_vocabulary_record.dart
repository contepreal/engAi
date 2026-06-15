class LearnedVocabularyRecord {
  const LearnedVocabularyRecord({
    required this.id,
    required this.lessonDate,
    required this.learnedAt,
    required this.theme,
    required this.level,
    required this.word,
    required this.ipa,
    required this.partOfSpeech,
    required this.meaningVi,
    required this.simpleMeaningEn,
    required this.workplaceSentence,
    required this.tags,
    required this.practiceCount,
  });

  final String id;
  final String lessonDate;
  final DateTime learnedAt;
  final String theme;
  final String level;
  final String word;
  final String ipa;
  final String partOfSpeech;
  final String meaningVi;
  final String simpleMeaningEn;
  final String workplaceSentence;
  final List<String> tags;
  final int practiceCount;

  factory LearnedVocabularyRecord.fromJson(Map<String, dynamic> json) {
    return LearnedVocabularyRecord(
      id: json['id']?.toString() ?? '',
      lessonDate: json['lessonDate']?.toString() ?? '',
      learnedAt:
          DateTime.tryParse(json['learnedAt']?.toString() ?? '') ??
          DateTime.now(),
      theme: json['theme']?.toString() ?? '',
      level: json['level']?.toString() ?? '',
      word: json['word']?.toString() ?? '',
      ipa: json['ipa']?.toString() ?? '',
      partOfSpeech: json['partOfSpeech']?.toString() ?? '',
      meaningVi: json['meaningVi']?.toString() ?? '',
      simpleMeaningEn: json['simpleMeaningEn']?.toString() ?? '',
      workplaceSentence: json['workplaceSentence']?.toString() ?? '',
      tags: _stringList(json['tags']),
      practiceCount: _int(json['practiceCount']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lessonDate': lessonDate,
      'learnedAt': learnedAt.toIso8601String(),
      'theme': theme,
      'level': level,
      'word': word,
      'ipa': ipa,
      'partOfSpeech': partOfSpeech,
      'meaningVi': meaningVi,
      'simpleMeaningEn': simpleMeaningEn,
      'workplaceSentence': workplaceSentence,
      'tags': tags,
      'practiceCount': practiceCount,
    };
  }

  LearnedVocabularyRecord copyWith({
    DateTime? learnedAt,
    List<String>? tags,
    int? practiceCount,
  }) {
    return LearnedVocabularyRecord(
      id: id,
      lessonDate: lessonDate,
      learnedAt: learnedAt ?? this.learnedAt,
      theme: theme,
      level: level,
      word: word,
      ipa: ipa,
      partOfSpeech: partOfSpeech,
      meaningVi: meaningVi,
      simpleMeaningEn: simpleMeaningEn,
      workplaceSentence: workplaceSentence,
      tags: tags ?? this.tags,
      practiceCount: practiceCount ?? this.practiceCount,
    );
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

  static int _int(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.round();
    }
    return int.tryParse(value?.toString() ?? '') ?? 1;
  }
}
