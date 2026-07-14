import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/daily_lesson/models/daily_lesson.dart';
import '../../features/learning_history/models/learned_vocabulary_record.dart';

class LocalStorageService {
  static const _learnedVocabularyKey = 'learned_vocabulary_records';
  static const _maxLessonBytes = 2 * 1024 * 1024;

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  String lessonKey(String date) => 'daily_lesson_${date.replaceAll('-', '_')}';

  Future<DailyLesson?> readLesson(String date) async {
    final prefs = await _prefs;
    final raw = prefs.getString(lessonKey(date));
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return DailyLesson.fromJson(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
    );
  }

  Future<void> saveLesson(DailyLesson lesson) async {
    final encoded = jsonEncode(lesson.toJson());
    final sizeInBytes = utf8.encode(encoded).length;
    if (sizeInBytes > _maxLessonBytes) {
      throw StateError(
        'Lesson payload is too large to store safely ($sizeInBytes bytes).',
      );
    }
    final prefs = await _prefs;
    final didSave = await prefs.setString(lessonKey(lesson.date), encoded);
    if (!didSave) {
      throw StateError('Could not persist the generated lesson.');
    }
  }

  Future<String?> readSelectedVocabularyWord() async {
    final prefs = await _prefs;
    return prefs.getString('last_selected_vocabulary_item');
  }

  Future<void> saveSelectedVocabularyWord(String word) async {
    final prefs = await _prefs;
    await prefs.setString('last_selected_vocabulary_item', word);
  }

  Future<void> saveSpeakProgress({
    required String word,
    required int step,
  }) async {
    final prefs = await _prefs;
    await prefs.setInt('speak_progress_$word', step);
  }

  Future<int> readSpeakProgress(String word) async {
    final prefs = await _prefs;
    return prefs.getInt('speak_progress_$word') ?? 0;
  }

  Future<void> markLessonCompleted(String date) async {
    final prefs = await _prefs;
    final completed = prefs.getStringList('completed_lessons') ?? [];
    if (!completed.contains(date)) {
      await prefs.setStringList('completed_lessons', [...completed, date]);
    }
  }

  Future<List<LearnedVocabularyRecord>> readLearnedVocabularyRecords() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_learnedVocabularyKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return const [];
    }

    final records = decoded
        .whereType<Map>()
        .map(
          (item) =>
              LearnedVocabularyRecord.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
    records.sort((a, b) => b.learnedAt.compareTo(a.learnedAt));
    return records;
  }

  Future<void> upsertLearnedVocabularyRecord(
    LearnedVocabularyRecord record,
  ) async {
    final prefs = await _prefs;
    final records = await readLearnedVocabularyRecords();
    final existingIndex = records.indexWhere(
      (item) =>
          item.lessonDate == record.lessonDate &&
          item.word.toLowerCase() == record.word.toLowerCase(),
    );

    if (existingIndex >= 0) {
      final existing = records[existingIndex];
      final mergedTags = {...existing.tags, ...record.tags}.toList()..sort();
      records[existingIndex] = record.copyWith(
        learnedAt: DateTime.now(),
        tags: mergedTags,
        practiceCount: existing.practiceCount + 1,
      );
    } else {
      records.add(record);
    }

    records.sort((a, b) => b.learnedAt.compareTo(a.learnedAt));
    await prefs.setString(
      _learnedVocabularyKey,
      jsonEncode(records.map((item) => item.toJson()).toList()),
    );
  }
}
