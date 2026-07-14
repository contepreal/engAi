import 'package:fluent_loop_ai/core/services/local_storage_service.dart';
import 'package:fluent_loop_ai/core/services/mock_ai_content_service.dart';
import 'package:fluent_loop_ai/features/daily_lesson/models/daily_lesson.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'legacy image payload is discarded before lesson is saved again',
    () async {
      SharedPreferences.setMockInitialValues({});
      final lessonJson = MockAiContentService.mockLesson(
        date: '2026-07-13',
      ).toJson();
      final vocabulary = lessonJson['vocabulary'] as List<dynamic>;
      final firstWord = vocabulary.first as Map<String, dynamic>;
      firstWord['imageBase64'] = 'large-legacy-image';
      firstWord['imageUrl'] = 'https://example.com/legacy.png';

      final lesson = DailyLesson.fromJson(lessonJson);
      await LocalStorageService().saveLesson(lesson);

      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('daily_lesson_2026_07_13')!;
      expect(saved, isNot(contains('imageBase64')));
      expect(saved, isNot(contains('imageUrl')));
    },
  );

  test(
    'rejects a lesson payload that is unsafe for SharedPreferences',
    () async {
      SharedPreferences.setMockInitialValues({});
      final lesson = MockAiContentService.mockLesson(
        date: '2026-07-13',
      ).copyWith(theme: List.filled(2 * 1024 * 1024, 'x').join());

      expect(
        () => LocalStorageService().saveLesson(lesson),
        throwsA(isA<StateError>()),
      );
    },
  );
}
