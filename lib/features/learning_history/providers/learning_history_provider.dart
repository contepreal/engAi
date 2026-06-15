import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../daily_lesson/models/daily_lesson.dart';
import '../../daily_lesson/models/vocabulary_item.dart';
import '../../daily_lesson/providers/daily_lesson_provider.dart';
import '../models/learned_vocabulary_record.dart';

final learningHistoryControllerProvider =
    ChangeNotifierProvider<LearningHistoryController>((ref) {
      final controller = LearningHistoryController(ref);
      unawaited(controller.loadRecords());
      return controller;
    });

class LearningHistoryController extends ChangeNotifier {
  LearningHistoryController(this._ref);

  final Ref _ref;
  List<LearnedVocabularyRecord> records = const [];
  bool isLoading = false;

  int get totalWords => records.length;

  int get totalPracticeCount =>
      records.fold(0, (total, record) => total + record.practiceCount);

  Future<void> loadRecords() async {
    isLoading = true;
    notifyListeners();
    records = await _ref
        .read(localStorageServiceProvider)
        .readLearnedVocabularyRecords();
    isLoading = false;
    notifyListeners();
  }

  Future<void> markVocabularyLearned({
    required DailyLesson lesson,
    required VocabularyItem item,
  }) async {
    final record = LearnedVocabularyRecord(
      id: _recordId(lesson.date, item.word),
      lessonDate: lesson.date,
      learnedAt: DateTime.now(),
      theme: lesson.theme,
      level: lesson.level,
      word: item.word,
      ipa: item.ipa,
      partOfSpeech: item.partOfSpeech,
      meaningVi: item.meaningVi,
      simpleMeaningEn: item.simpleMeaningEn,
      workplaceSentence: item.workplaceSentence,
      tags: _tagsFor(lesson, item),
      practiceCount: 1,
    );
    await _ref
        .read(localStorageServiceProvider)
        .upsertLearnedVocabularyRecord(record);
    records = await _ref
        .read(localStorageServiceProvider)
        .readLearnedVocabularyRecords();
    notifyListeners();
  }

  String _recordId(String lessonDate, String word) {
    final normalizedWord = word
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    return '${lessonDate}_$normalizedWord';
  }

  List<String> _tagsFor(DailyLesson lesson, VocabularyItem item) {
    final tags = {
      lesson.level,
      lesson.theme,
      item.partOfSpeech,
      ...item.collocations.take(2),
    }.where((tag) => tag.trim().isNotEmpty).map((tag) => tag.trim()).toList();
    tags.sort();
    return tags;
  }
}
