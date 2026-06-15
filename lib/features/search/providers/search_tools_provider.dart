import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/config/app_config.dart';
import '../../daily_lesson/providers/daily_lesson_provider.dart';
import '../models/professional_english_result.dart';
import '../models/vocabulary_lookup_result.dart';

final searchToolsControllerProvider =
    ChangeNotifierProvider<SearchToolsController>((ref) {
      return SearchToolsController(ref);
    });

class SearchToolsController extends ChangeNotifier {
  SearchToolsController(this._ref);

  final Ref _ref;

  VocabularyLookupResult? vocabularyResult;
  ProfessionalEnglishResult? professionalResult;
  bool isLookingUp = false;
  bool isRewriting = false;
  String? vocabularyError;
  String? professionalError;

  Future<void> lookupVocabulary(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty || isLookingUp) {
      return;
    }

    isLookingUp = true;
    vocabularyError = null;
    notifyListeners();

    try {
      final service = await _ref.read(aiContentServiceProvider.future);
      vocabularyResult = await service.lookupVocabulary(
        query: trimmed,
        learnerProfile: AppConfig.learnerProfile,
      );
    } catch (_) {
      vocabularyError =
          'Chưa tra được từ này. Hãy thử lại hoặc kiểm tra API key.';
    } finally {
      isLookingUp = false;
      notifyListeners();
    }
  }

  Future<void> rewriteVietnameseIdea(String idea) async {
    final trimmed = idea.trim();
    if (trimmed.isEmpty || isRewriting) {
      return;
    }

    isRewriting = true;
    professionalError = null;
    notifyListeners();

    try {
      final service = await _ref.read(aiContentServiceProvider.future);
      professionalResult = await service
          .transformVietnameseToProfessionalEnglish(
            vietnameseIdea: trimmed,
            learnerProfile: AppConfig.learnerProfile,
          );
    } catch (_) {
      professionalError =
          'Chưa viết lại được câu này. Hãy thử lại hoặc kiểm tra API key.';
    } finally {
      isRewriting = false;
      notifyListeners();
    }
  }
}
