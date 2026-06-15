import '../../features/daily_lesson/models/daily_lesson.dart';
import '../../features/daily_lesson/models/roleplay_scenario.dart';
import '../../features/roleplay/models/chat_message.dart';
import '../../features/search/models/professional_english_result.dart';
import '../../features/search/models/vocabulary_lookup_result.dart';

abstract class AiContentService {
  Future<DailyLesson> generateDailyLesson({
    required String date,
    required String level,
    required String theme,
    required String learnerProfile,
  });

  Future<String?> generateImageBase64({required String prompt});

  Future<PronunciationFeedback> evaluatePronunciation({
    required String targetText,
    required String userTranscript,
  });

  Future<RoleplayReply> generateRoleplayReply({
    required RoleplayScenario scenario,
    required List<ChatMessage> messages,
    required int userTurnCount,
  });

  Future<VocabularyLookupResult> lookupVocabulary({
    required String query,
    required String learnerProfile,
  });

  Future<ProfessionalEnglishResult> transformVietnameseToProfessionalEnglish({
    required String vietnameseIdea,
    required String learnerProfile,
  });
}

class PronunciationFeedback {
  const PronunciationFeedback({
    required this.score,
    required this.positiveFeedback,
    required this.correction,
    required this.practiceTip,
    required this.shouldRepeat,
  });

  final int score;
  final String positiveFeedback;
  final String correction;
  final String practiceTip;
  final bool shouldRepeat;

  factory PronunciationFeedback.fromJson(Map<String, dynamic> json) {
    return PronunciationFeedback(
      score: _int(json['score']).clamp(0, 100),
      positiveFeedback: _string(json['positiveFeedback']),
      correction: _string(json['correction']),
      practiceTip: _string(json['practiceTip']),
      shouldRepeat: json['shouldRepeat'] == true,
    );
  }

  static String _string(Object? value) => value?.toString().trim() ?? '';

  static int _int(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.round();
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class RoleplayReply {
  const RoleplayReply({
    required this.reply,
    required this.isFinished,
    this.feedbackVi,
    this.suggestedBetterAnswer,
    required this.usefulPhrases,
  });

  final String reply;
  final bool isFinished;
  final String? feedbackVi;
  final String? suggestedBetterAnswer;
  final List<String> usefulPhrases;

  factory RoleplayReply.fromJson(Map<String, dynamic> json) {
    final rawPhrases = json['usefulPhrases'];
    return RoleplayReply(
      reply: json['reply']?.toString().trim() ?? '',
      isFinished: json['isFinished'] == true,
      feedbackVi: _nullable(json['feedbackVi']),
      suggestedBetterAnswer: _nullable(json['suggestedBetterAnswer']),
      usefulPhrases: rawPhrases is List
          ? rawPhrases
                .map((item) => item.toString().trim())
                .where((item) => item.isNotEmpty)
                .toList()
          : const [],
    );
  }

  static String? _nullable(Object? value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty || text == 'null') {
      return null;
    }
    return text;
  }
}
