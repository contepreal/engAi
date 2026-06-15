import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../features/daily_lesson/models/daily_lesson.dart';
import '../../features/daily_lesson/models/roleplay_scenario.dart';
import '../../features/roleplay/models/chat_message.dart';
import '../../features/search/models/professional_english_result.dart';
import '../../features/search/models/vocabulary_lookup_result.dart';
import '../config/ai_prompts.dart';
import '../config/app_config.dart';
import '../utils/json_utils.dart';
import 'ai_content_service.dart';

class OpenAiContentService implements AiContentService {
  OpenAiContentService({required String apiKey, http.Client? client})
    : _apiKey = apiKey,
      _client = client ?? http.Client();

  final String _apiKey;
  final http.Client _client;

  @override
  Future<DailyLesson> generateDailyLesson({
    required String date,
    required String level,
    required String theme,
    required String learnerProfile,
  }) async {
    final text = await _generateText(
      system: AiPrompts.dailyLessonSystem,
      user: AiPrompts.dailyLessonUser(
        date: date,
        theme: theme,
        learnerProfile: learnerProfile,
      ),
      temperature: 0.7,
    );
    return DailyLesson.fromJson(JsonUtils.decodeObjectFromText(text));
  }

  @override
  Future<String?> generateImageBase64({required String prompt}) async {
    final uri = Uri.parse('${AppConfig.openAiBaseUrl}/images/generations');
    final response = await _client.post(
      uri,
      headers: _headers,
      body: jsonEncode({
        'model': AppConfig.imageModel,
        'prompt': AiPrompts.imagePrompt(prompt),
        'size': '1024x1024',
        'n': 1,
      }),
    );
    final json = _decodeResponse(response);
    final data = json['data'];
    if (data is List && data.isNotEmpty && data.first is Map) {
      final first = Map<String, dynamic>.from(data.first as Map);
      final base64 = first['b64_json']?.toString();
      if (base64 != null && base64.isNotEmpty) {
        return base64;
      }
      final url = first['url']?.toString();
      if (url != null && url.isNotEmpty) {
        return url;
      }
    }
    return null;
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
  }) async {
    final uri = Uri.parse('${AppConfig.openAiBaseUrl}/responses');
    final response = await _client.post(
      uri,
      headers: _headers,
      body: jsonEncode({
        'model': AppConfig.textModel,
        'temperature': temperature,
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
      }),
    );

    final json = _decodeResponse(response);
    return _extractOutputText(json);
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final decoded = jsonDecode(response.body);
    final json = decoded is Map<String, dynamic>
        ? decoded
        : Map<String, dynamic>.from(decoded as Map);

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
