import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../features/daily_lesson/models/daily_lesson.dart';
import '../../features/daily_lesson/models/roleplay_scenario.dart';
import '../../features/roleplay/models/chat_message.dart';
import '../../features/search/models/professional_english_result.dart';
import '../../features/search/models/vocabulary_lookup_result.dart';
import '../config/ai_prompts.dart';
import '../config/ai_schemas.dart';
import '../config/app_config.dart';
import '../utils/json_utils.dart';
import 'ai_content_service.dart';

class OpenAiContentService implements AiContentService {
  OpenAiContentService({required String apiKey, http.Client? client})
    : _apiKey = apiKey,
      _client = client ?? http.Client();

  static const _textRequestTimeout = Duration(seconds: 45);
  static const _lessonRequestTimeout = Duration(seconds: 120);
  final String _apiKey;
  final http.Client _client;

  @override
  Future<DailyLesson> generateDailyLesson({
    required String date,
    required String level,
    required String theme,
    required String learnerProfile,
    required List<String> excludedVocabulary,
  }) async {
    final excluded = excludedVocabulary
        .map(_normalizeVocabulary)
        .where((word) => word.isNotEmpty)
        .toSet();

    for (var attempt = 0; attempt < 2; attempt++) {
      final text = await _generateText(
        system: AiPrompts.dailyLessonSystem,
        user: AiPrompts.dailyLessonUser(
          date: date,
          theme: theme,
          learnerProfile: learnerProfile,
          excludedVocabulary: excludedVocabulary,
          isRetry: attempt > 0,
        ),
        temperature: attempt == 0 ? 0.7 : 0.9,
        jsonSchemaName: 'daily_lesson',
        jsonSchema: AiSchemas.dailyLesson,
        maxOutputTokens: 10000,
        timeout: _lessonRequestTimeout,
      );
      final generated =
          DailyLesson.fromJson(JsonUtils.decodeObjectFromText(text)).copyWith(
            id: 'ai-${DateTime.now().microsecondsSinceEpoch}',
            date: date,
            level: level,
            theme: theme,
          );
      final repeatedWords = generated.vocabulary
          .map((item) => item.word)
          .where((word) => excluded.contains(_normalizeVocabulary(word)))
          .toList();
      if (repeatedWords.isEmpty) {
        return generated;
      }
      if (attempt == 1) {
        throw AiServiceException(
          'OpenAI vẫn trả lại từ đã có: ${repeatedWords.join(', ')}.',
        );
      }
    }

    throw const AiServiceException('Không tạo được bộ từ vựng mới.');
  }

  String _normalizeVocabulary(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  @override
  Future<PronunciationFeedback> evaluatePronunciation({
    required String targetText,
    required String userTranscript,
  }) async {
    final text = await _generateText(
      system: AiPrompts.pronunciationSystem,
      user: AiPrompts.pronunciationUser(
        targetText: targetText,
        userTranscript: userTranscript,
      ),
      temperature: 0.2,
    );
    return PronunciationFeedback.fromJson(JsonUtils.decodeObjectFromText(text));
  }

  @override
  Future<RoleplayReply> generateRoleplayReply({
    required RoleplayScenario scenario,
    required List<ChatMessage> messages,
    required int userTurnCount,
  }) async {
    final text = await _generateText(
      system: AiPrompts.roleplaySystem,
      user: AiPrompts.roleplayUser(
        scenario: scenario,
        messages: messages,
        userTurnCount: userTurnCount,
      ),
      temperature: 0.6,
    );
    return RoleplayReply.fromJson(JsonUtils.decodeObjectFromText(text));
  }

  @override
  Future<VocabularyLookupResult> lookupVocabulary({
    required String query,
    required String learnerProfile,
  }) async {
    final text = await _generateText(
      system: AiPrompts.vocabularyLookupSystem,
      user: AiPrompts.vocabularyLookupUser(
        query: query,
        learnerProfile: learnerProfile,
      ),
      temperature: 0.3,
    );
    return VocabularyLookupResult.fromJson(
      JsonUtils.decodeObjectFromText(text),
    );
  }

  @override
  Future<ProfessionalEnglishResult> transformVietnameseToProfessionalEnglish({
    required String vietnameseIdea,
    required String learnerProfile,
  }) async {
    final text = await _generateText(
      system: AiPrompts.professionalEnglishSystem,
      user: AiPrompts.professionalEnglishUser(
        vietnameseIdea: vietnameseIdea,
        learnerProfile: learnerProfile,
      ),
      temperature: 0.45,
    );
    return ProfessionalEnglishResult.fromJson(
      JsonUtils.decodeObjectFromText(text),
    );
  }

  Future<String> _generateText({
    required String system,
    required String user,
    required double temperature,
    String? jsonSchemaName,
    Map<String, dynamic>? jsonSchema,
    int? maxOutputTokens,
    Duration timeout = _textRequestTimeout,
  }) async {
    final uri = Uri.parse('${AppConfig.openAiBaseUrl}/responses');
    final requestBody = <String, dynamic>{
      'model': AppConfig.textModel,
      'temperature': temperature,
      if (maxOutputTokens != null) 'max_output_tokens': maxOutputTokens,
      if (jsonSchema != null)
        'text': {
          'format': {
            'type': 'json_schema',
            'name': jsonSchemaName ?? 'structured_response',
            'strict': true,
            'schema': jsonSchema,
          },
        },
      'input': [
        {
          'role': 'system',
          'content': [
            {'type': 'input_text', 'text': system},
          ],
        },
        {
          'role': 'user',
          'content': [
            {'type': 'input_text', 'text': user},
          ],
        },
      ],
    };
    final response = await _client
        .post(uri, headers: _headers, body: jsonEncode(requestBody))
        .timeout(
          timeout,
          onTimeout: () {
            throw AiServiceException(
              'OpenAI request timed out after ${timeout.inSeconds} seconds.',
            );
          },
        );

    final json = _decodeResponse(response);
    return _extractOutputText(json);
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    late final Map<String, dynamic> json;
    try {
      final decoded = jsonDecode(response.body);
      json = decoded is Map<String, dynamic>
          ? decoded
          : Map<String, dynamic>.from(decoded as Map);
    } on Object {
      throw AiServiceException(
        'OpenAI returned an invalid response (HTTP ${response.statusCode}).',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = json['error'] is Map
          ? (json['error'] as Map)['message']
          : null;
      throw AiServiceException(
        message?.toString() ??
            'OpenAI request failed with status ${response.statusCode}.',
      );
    }
    return json;
  }

  String _extractOutputText(Map<String, dynamic> json) {
    if (json['status'] == 'incomplete') {
      final details = json['incomplete_details'];
      final reason = details is Map ? details['reason']?.toString() : null;
      throw AiServiceException(
        'OpenAI response was incomplete${reason == null ? '' : ': $reason'}.',
      );
    }

    final outputText = json['output_text'];
    if (outputText is String && outputText.trim().isNotEmpty) {
      return outputText;
    }

    final buffer = StringBuffer();
    final output = json['output'];
    if (output is List) {
      for (final item in output) {
        if (item is! Map) {
          continue;
        }
        final content = item['content'];
        if (content is List) {
          for (final part in content) {
            if (part is! Map) {
              continue;
            }
            final refusal = part['refusal'];
            if (refusal is String && refusal.trim().isNotEmpty) {
              throw AiServiceException('OpenAI refused the request: $refusal');
            }
            final text = part['text'] ?? part['output_text'];
            if (text is String && text.trim().isNotEmpty) {
              buffer.write(text);
            }
          }
        }
      }
    }

    final text = buffer.toString().trim();
    if (text.isNotEmpty) {
      return text;
    }

    throw const AiServiceException(
      'Không đọc được phản hồi AI. Vui lòng thử lại hoặc dùng dữ liệu mẫu.',
    );
  }

  Map<String, String> get _headers => {
    'Authorization': 'Bearer $_apiKey',
    'Content-Type': 'application/json',
  };
}

class AiServiceException implements Exception {
  const AiServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
