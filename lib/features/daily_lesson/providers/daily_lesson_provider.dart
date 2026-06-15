import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:intl/intl.dart';

import '../../../core/config/app_config.dart';
import '../../../core/services/ai_content_service.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/services/mock_ai_content_service.dart';
import '../../../core/services/openai_content_service.dart';
import '../../../core/services/secure_key_service.dart';
import '../../../core/services/speech_service.dart';
import '../../../core/services/tts_service.dart';
import '../models/daily_lesson.dart';
import '../models/vocabulary_item.dart';

final secureKeyServiceProvider = Provider<SecureKeyService>((ref) {
  return SecureKeyService();
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final ttsServiceProvider = Provider<TtsService>((ref) {
  return TtsService();
});

final speechServiceProvider = Provider<SpeechService>((ref) {
  return SpeechService();
});

final apiKeyProvider = FutureProvider<String?>((ref) async {
  final storedKey = await ref.watch(secureKeyServiceProvider).readApiKey();
  if (storedKey != null && storedKey.trim().isNotEmpty) {
    return storedKey.trim();
  }

  final envKey = AppConfig.apiKeyFromEnv.trim();
  return envKey.isEmpty ? null : envKey;
});

final aiContentServiceProvider = FutureProvider<AiContentService>((ref) async {
  final apiKey = await ref.watch(apiKeyProvider.future);
  if (apiKey == null || apiKey.isEmpty) {
    return MockAiContentService();
  }
  return OpenAiContentService(apiKey: apiKey);
});

final dailyLessonControllerProvider =
    ChangeNotifierProvider<DailyLessonController>((ref) {
      final controller = DailyLessonController(ref);
      unawaited(controller.loadInitialLesson());
      return controller;
    });

class DailyLessonController extends ChangeNotifier {
  DailyLessonController(this._ref);

  final Ref _ref;
  AsyncValue<DailyLesson> lesson = const AsyncValue.loading();
  VocabularyItem? selectedVocabulary;
  String? notice;
  bool isGenerating = false;

  DailyLesson? get currentLesson => lesson.value;

  Future<void> loadInitialLesson() async {
    final date = _today();
    try {
      final storage = _ref.read(localStorageServiceProvider);
      final cached = await storage.readLesson(date);
      final loaded = cached ?? MockAiContentService.mockLesson(date: date);
      lesson = AsyncValue.data(loaded);
      await _restoreSelectedVocabulary(loaded);
    } catch (error, stackTrace) {
      lesson = AsyncValue.error(error, stackTrace);
      notice = 'Không tải được bài học. Bạn có thể dùng dữ liệu mẫu.';
    }
    notifyListeners();
  }

  Future<void> refresh() async {
    await loadInitialLesson();
  }

  Future<void> useMockLesson() async {
    final mock = MockAiContentService.mockLesson(date: _today());
    await _ref.read(localStorageServiceProvider).saveLesson(mock);
    lesson = AsyncValue.data(mock);
    selectedVocabulary = mock.vocabulary.first;
    notice = 'Đã dùng dữ liệu mẫu để kiểm thử nhanh.';
    notifyListeners();
  }

  Future<void> generateTodayLesson() async {
    if (isGenerating) {
      return;
    }
    isGenerating = true;
    notice = null;
    lesson = const AsyncValue.loading();
    notifyListeners();

    try {
      final service = await _ref.read(aiContentServiceProvider.future);
      var generated = await service.generateDailyLesson(
        date: _today(),
        level: AppConfig.defaultLevel,
        theme: AppConfig.defaultTheme,
        learnerProfile: AppConfig.learnerProfile,
      );

      if (service is OpenAiContentService) {
        generated = await _attachImages(service, generated);
      }

      generated.validate();
      await _ref.read(localStorageServiceProvider).saveLesson(generated);
      lesson = AsyncValue.data(generated);
      selectedVocabulary = generated.vocabulary.first;
      notice = service is OpenAiContentService
          ? 'Đã tạo bài học mới bằng AI.'
          : 'Chưa có API key, nên app dùng dữ liệu mẫu.';
    } catch (error) {
      final mock = MockAiContentService.mockLesson(date: _today());
      await _ref.read(localStorageServiceProvider).saveLesson(mock);
      lesson = AsyncValue.data(mock);
      selectedVocabulary = mock.vocabulary.first;
      notice =
          'AI chưa tạo được bài học hợp lệ, app đã chuyển sang dữ liệu mẫu để bạn vẫn kiểm thử được.';
    } finally {
      isGenerating = false;
      notifyListeners();
    }
  }

  Future<void> selectVocabulary(VocabularyItem item) async {
    selectedVocabulary = item;
    await _ref
        .read(localStorageServiceProvider)
        .saveSelectedVocabularyWord(item.word);
    notifyListeners();
  }

  Future<DailyLesson> _attachImages(
    OpenAiContentService service,
    DailyLesson lesson,
  ) async {
    final vocabulary = <VocabularyItem>[];
    for (final item in lesson.vocabulary) {
      try {
        final image = await service.generateImageBase64(
          prompt: item.imagePrompt,
        );
        if (image != null && image.startsWith('http')) {
          vocabulary.add(item.copyWith(imageUrl: image));
        } else if (image != null && image.isNotEmpty) {
          vocabulary.add(item.copyWith(imageBase64: image));
        } else {
          vocabulary.add(item);
        }
      } catch (_) {
        vocabulary.add(item);
      }
    }
    return lesson.copyWith(vocabulary: vocabulary);
  }

  Future<void> _restoreSelectedVocabulary(DailyLesson loaded) async {
    final word = await _ref
        .read(localStorageServiceProvider)
        .readSelectedVocabularyWord();
    selectedVocabulary = loaded.vocabulary.firstWhere(
      (item) => item.word == word,
      orElse: () => loaded.vocabulary.first,
    );
  }

  String _today() => DateFormat('yyyy-MM-dd').format(DateTime.now());
}
