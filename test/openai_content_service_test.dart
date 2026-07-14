import 'dart:convert';

import 'package:fluent_loop_ai/core/services/mock_ai_content_service.dart';
import 'package:fluent_loop_ai/core/services/openai_content_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'daily lesson uses strict structured output without image generation',
    () async {
      late Map<String, dynamic> requestBody;
      final expectedLesson = MockAiContentService.mockLesson(
        date: '2026-07-13',
      );
      final client = MockClient((request) async {
        requestBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'status': 'completed',
            'output': [
              {
                'type': 'message',
                'content': [
                  {
                    'type': 'output_text',
                    'text': jsonEncode(expectedLesson.toJson()),
                  },
                ],
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = OpenAiContentService(apiKey: 'test-key', client: client);
      final lesson = await service.generateDailyLesson(
        date: '2026-07-13',
        level: 'B2',
        theme: 'Project Communication',
        learnerProfile: 'Test learner',
        excludedVocabulary: const [],
      );

      expect(lesson.vocabulary, hasLength(5));
      expect(requestBody['model'], isNotEmpty);
      expect(requestBody['max_output_tokens'], 10000);
      final text = requestBody['text'] as Map<String, dynamic>;
      final format = text['format'] as Map<String, dynamic>;
      expect(format['type'], 'json_schema');
      expect(format['strict'], isTrue);
      expect(format['name'], 'daily_lesson');
      expect(jsonEncode(requestBody), isNot(contains('image')));
    },
  );

  test('surfaces the OpenAI API error message', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'error': {'message': 'Incorrect API key provided.'},
        }),
        401,
      ),
    );
    final service = OpenAiContentService(apiKey: 'test-key', client: client);

    expect(
      () => service.generateDailyLesson(
        date: '2026-07-13',
        level: 'B2',
        theme: 'Project Communication',
        learnerProfile: 'Test learner',
        excludedVocabulary: const [],
      ),
      throwsA(
        isA<AiServiceException>().having(
          (error) => error.message,
          'message',
          'Incorrect API key provided.',
        ),
      ),
    );
  });

  test('retries once when OpenAI reuses current vocabulary', () async {
    final staleLesson = MockAiContentService.mockLesson(date: '2026-07-13');
    final freshLesson = staleLesson.copyWith(
      vocabulary: [
        for (var index = 0; index < staleLesson.vocabulary.length; index++)
          staleLesson.vocabulary[index].copyWith(word: 'fresh-word-$index'),
      ],
    );
    var requestCount = 0;
    final requestBodies = <Map<String, dynamic>>[];
    final client = MockClient((request) async {
      requestCount++;
      requestBodies.add(jsonDecode(request.body) as Map<String, dynamic>);
      final lesson = requestCount == 1 ? staleLesson : freshLesson;
      return http.Response(
        jsonEncode({
          'status': 'completed',
          'output': [
            {
              'type': 'message',
              'content': [
                {'type': 'output_text', 'text': jsonEncode(lesson.toJson())},
              ],
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final service = OpenAiContentService(apiKey: 'test-key', client: client);
    final excluded = staleLesson.vocabulary.map((item) => item.word).toList();

    final result = await service.generateDailyLesson(
      date: '2026-07-13',
      level: 'B2',
      theme: 'Project Communication',
      learnerProfile: 'Test learner',
      excludedVocabulary: excluded,
    );

    expect(requestCount, 2);
    expect(result.vocabulary.map((item) => item.word), [
      'fresh-word-0',
      'fresh-word-1',
      'fresh-word-2',
      'fresh-word-3',
      'fresh-word-4',
    ]);
    final retryPrompt = jsonEncode(requestBodies.last);
    expect(retryPrompt, contains('previous response reused old vocabulary'));
    for (final word in excluded) {
      expect(retryPrompt, contains(word));
    }
  });
}
