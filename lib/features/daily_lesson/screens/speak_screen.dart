import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_error_view.dart';
import '../../../shared/widgets/app_loading_view.dart';
import '../../learning_history/providers/learning_history_provider.dart';
import '../models/vocabulary_item.dart';
import '../providers/daily_lesson_provider.dart';
import '../widgets/speak_loop_widget.dart';

class SpeakScreen extends ConsumerWidget {
  const SpeakScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(dailyLessonControllerProvider);
    return controller.lesson.when(
      loading: () => const AppLoadingView(message: 'Đang mở bài luyện nói...'),
      error: (error, _) => AppErrorView(
        message: 'Chưa có bài luyện nói.',
        onRetry: controller.loadInitialLesson,
      ),
      data: (lesson) {
        final selected =
            controller.selectedVocabulary ?? lesson.vocabulary.first;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            Text(
              'Luyện nói',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              'Nghe mẫu, ghi âm, chấm transcript và lặp lại 10 bước.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            _VocabularySelector(
              vocabulary: lesson.vocabulary,
              selected: selected,
              onChanged: (item) => ref
                  .read(dailyLessonControllerProvider)
                  .selectVocabulary(item),
            ),
            const SizedBox(height: 16),
            SpeakLoopWidget(
              key: ValueKey(selected.word),
              speakLoop: selected.speakLoop,
              storageKey: selected.word,
              onCompleted: () async {
                await ref
                    .read(learningHistoryControllerProvider)
                    .markVocabularyLearned(lesson: lesson, item: selected);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Đã lưu "${selected.word}" vào Từ đã học.'),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }
}

class _VocabularySelector extends StatelessWidget {
  const _VocabularySelector({
    required this.vocabulary,
    required this.selected,
    required this.onChanged,
  });

  final List<VocabularyItem> vocabulary;
  final VocabularyItem selected;
  final void Function(VocabularyItem item) onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: selected.word,
      decoration: const InputDecoration(
        labelText: 'Chọn nội dung luyện nói',
        prefixIcon: Icon(Icons.style_outlined),
      ),
      items: [
        for (final item in vocabulary)
          DropdownMenuItem(
            value: item.word,
            child: Text('${item.word}  ${item.ipa}'),
          ),
      ],
      onChanged: (word) {
        final item = vocabulary.firstWhere((item) => item.word == word);
        onChanged(item);
      },
    );
  }
}
