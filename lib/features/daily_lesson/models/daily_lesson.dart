import 'phrasal_verb_lesson.dart';
import 'phrase_video_card.dart';
import 'roleplay_scenario.dart';
import 'vocabulary_item.dart';

class DailyLesson {
  const DailyLesson({
    required this.id,
    required this.date,
    required this.level,
    required this.theme,
    required this.vocabulary,
    required this.phrasalVerb,
    required this.phraseVideo,
    required this.roleplayScenario,
  });

  final String id;
  final String date;
  final String level;
  final String theme;
  final List<VocabularyItem> vocabulary;
  final PhrasalVerbLesson phrasalVerb;
  final PhraseVideoCard phraseVideo;
  final RoleplayScenario roleplayScenario;

  factory DailyLesson.fromJson(Map<String, dynamic> json) {
    final rawVocabulary = json['vocabulary'];
    final lesson = DailyLesson(
      id: _string(json['id']),
      date: _string(json['date']),
      level: _string(json['level']),
      theme: _string(json['theme']),
      vocabulary: rawVocabulary is List
          ? rawVocabulary
                .whereType<Map>()
                .map(
                  (item) =>
                      VocabularyItem.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
      phrasalVerb: PhrasalVerbLesson.fromJson(_map(json['phrasalVerb'])),
      phraseVideo: PhraseVideoCard.fromJson(_map(json['phraseVideo'])),
      roleplayScenario: RoleplayScenario.fromJson(
        _map(json['roleplayScenario']),
      ),
    );
    lesson.validate();
    return lesson;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'level': level,
      'theme': theme,
      'vocabulary': vocabulary.map((item) => item.toJson()).toList(),
      'phrasalVerb': phrasalVerb.toJson(),
      'phraseVideo': phraseVideo.toJson(),
      'roleplayScenario': roleplayScenario.toJson(),
    };
  }

  DailyLesson copyWith({
    String? id,
    String? date,
    String? level,
    String? theme,
    List<VocabularyItem>? vocabulary,
    PhrasalVerbLesson? phrasalVerb,
    PhraseVideoCard? phraseVideo,
    RoleplayScenario? roleplayScenario,
  }) {
    return DailyLesson(
      id: id ?? this.id,
      date: date ?? this.date,
      level: level ?? this.level,
      theme: theme ?? this.theme,
      vocabulary: vocabulary ?? this.vocabulary,
      phrasalVerb: phrasalVerb ?? this.phrasalVerb,
      phraseVideo: phraseVideo ?? this.phraseVideo,
      roleplayScenario: roleplayScenario ?? this.roleplayScenario,
    );
  }

  void validate() {
    if (id.trim().isEmpty ||
        date.trim().isEmpty ||
        level.trim().isEmpty ||
        theme.trim().isEmpty) {
      throw const FormatException('Daily lesson is missing required fields.');
    }
    if (vocabulary.length != 5) {
      throw const FormatException(
        'Daily lesson must include exactly 5 vocabulary items.',
      );
    }
    for (final item in vocabulary) {
      item.validate();
    }
    phrasalVerb.validate();
    phraseVideo.validate();
    roleplayScenario.validate();
  }

  static String _string(Object? value) => value?.toString().trim() ?? '';

  static Map<String, dynamic> _map(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return const {};
  }
}
