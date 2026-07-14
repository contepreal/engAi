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

enum ApiKeySource { mockMode, dartDefine, savedOnDevice }

@immutable
class ApiKeyStatus {
  const ApiKeyStatus({required this.source, this.key});

  final ApiKeySource source;
  final String? key;

  bool get hasKey => key != null && key!.trim().isNotEmpty;
}

final apiKeyStatusProvider = FutureProvider<ApiKeyStatus>((ref) async {
  final storedKey = await ref.watch(secureKeyServiceProvider).readApiKey();
  if (storedKey != null && storedKey.trim().isNotEmpty) {
    return ApiKeyStatus(
      source: ApiKeySource.savedOnDevice,
      key: storedKey.trim(),
    );
  }

  final envKey = AppConfig.apiKeyFromEnv.trim();
  if (envKey.isNotEmpty) {
    return ApiKeyStatus(source: ApiKeySource.dartDefine, key: envKey);
  }

  return const ApiKeyStatus(source: ApiKeySource.mockMode);
});

final apiKeyProvider = FutureProvider<String?>((ref) async {
  final status = await ref.watch(apiKeyStatusProvider.future);
  return status.key;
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
  String? lastGenerationError;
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

  Future<bool> generateTodayLesson() async {
    if (isGenerating) {
      return false;
    }
    isGenerating = true;
    lastGenerationError = null;
    notice = 'Đang tạo bài học mới bằng AI. Bạn vẫn có thể xem bài hiện tại.';
    notifyListeners();

    try {
      final service = await _ref.read(aiContentServiceProvider.future);
      final previousWords =
          currentLesson?.vocabulary.map((item) => item.word).toList() ??
          const <String>[];
      final generated = await service.generateDailyLesson(
        date: _today(),
        level: AppConfig.defaultLevel,
        theme: AppConfig.defaultTheme,
        learnerProfile: AppConfig.learnerProfile,
        excludedVocabulary: previousWords,
      );

      generated.validate();
      await _ref.read(localStorageServiceProvider).saveLesson(generated);
      lesson = AsyncValue.data(generated);
      selectedVocabulary = generated.vocabulary.first;
      notice = service is OpenAiContentService
          ? 'Đã tạo bài học mới bằng AI.'
          : 'Chưa có API key, nên app dùng dữ liệu mẫu.';
      return true;
    } catch (error, stackTrace) {
      final errorMessage = _generationErrorMessage(error);
      lastGenerationError = errorMessage;
      debugPrint('Daily lesson generation failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (currentLesson == null) {
        final mock = MockAiContentService.mockLesson(date: _today());
        await _ref.read(localStorageServiceProvider).saveLesson(mock);
        lesson = AsyncValue.data(mock);
        selectedVocabulary = mock.vocabulary.first;
        notice =
            'AI chưa tạo được bài học. App đã dùng dữ liệu mẫu để bạn tiếp tục.';
      } else {
        notice =
            'Không thể tạo bài mới: $errorMessage '
            'Bài hiện tại và tiến độ vẫn được giữ nguyên.';
      }
      return false;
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

  Future<void> _restoreSelectedVocabulary(DailyLesson loaded) async {
    final word = await _ref
        .read(localStorageServiceProvider)
        .readSelectedVocabularyWord();
    selectedVocabulary = loaded.vocabulary.firstWhere(
      (item) => item.word == word,
      orElse: () => loaded.vocabulary.first,
    );
  }

  String _generationErrorMessage(Object error) {
    if (error is AiServiceException) {
      return error.message;
    }
    if (error is FormatException) {
      return 'Dữ liệu AI không đúng cấu trúc: ${error.message}.';
    }
    if (error is StateError) {
      return 'Không lưu được bài học: ${error.message}.';
    }
    return 'Đã xảy ra lỗi không xác định. Hãy thử lại.';
  }

  String _today() => DateFormat('yyyy-MM-dd').format(DateTime.now());
}
