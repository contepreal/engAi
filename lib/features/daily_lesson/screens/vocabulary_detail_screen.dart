import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/copyable_text.dart';
import '../../../shared/widgets/primary_action_button.dart';
import '../../learning_history/providers/learning_history_provider.dart';
import '../models/vocabulary_item.dart';
import '../providers/daily_lesson_provider.dart';
import '../widgets/speak_loop_widget.dart';
import '../widgets/vocab_card.dart';

class VocabularyDetailScreen extends ConsumerStatefulWidget {
  const VocabularyDetailScreen({
    super.key,
    required this.item,
    this.onOpenSpeak,
  });

  final VocabularyItem item;
  final VoidCallback? onOpenSpeak;

  @override
  ConsumerState<VocabularyDetailScreen> createState() =>
      _VocabularyDetailScreenState();
}

class _VocabularyDetailScreenState
    extends ConsumerState<VocabularyDetailScreen> {
  String? _selectedAnswer;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Scaffold(
      appBar: AppBar(title: Text(item.word)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _WordHeaderCard(
            item: item,
            onOpenSpeak: widget.onOpenSpeak,
            onSaveVocabulary: _saveVocabulary,
          ),
          const SizedBox(height: 14),
          _InfoCard(
            title: 'Ví dụ',
            children: [item.exampleSentence, item.workplaceSentence],
          ),
          const SizedBox(height: 14),
          _InfoCard(title: 'Collocations', children: item.collocations),
          const SizedBox(height: 14),
          _InfoCard(title: 'Lỗi thường gặp', children: [item.commonMistakeVi]),
          const SizedBox(height: 14),
          _InfoCard(title: 'Mẹo nhớ nhanh', children: [item.memoryTipVi]),
          const SizedBox(height: 14),
          SpeakLoopWidget(
            speakLoop: item.speakLoop,
            storageKey: item.word,
            onCompleted: _saveVocabulary,
          ),
          const SizedBox(height: 14),
          _QuizCard(
            item: item,
            selectedAnswer: _selectedAnswer,
            onChanged: (value) => setState(() => _selectedAnswer = value),
          ),
        ],
      ),
    );
  }

  Future<void> _saveVocabulary() async {
    final lesson = ref.read(dailyLessonControllerProvider).currentLesson;
    if (lesson == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa có bài học để lưu từ này.')),
      );
      return;
    }

    await ref
        .read(learningHistoryControllerProvider)
        .markVocabularyLearned(lesson: lesson, item: widget.item);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã lưu "${widget.item.word}" vào Từ đã học.')),
      );
    }
  }
}

class _WordHeaderCard extends StatelessWidget {
  const _WordHeaderCard({
    required this.item,
    required this.onOpenSpeak,
    required this.onSaveVocabulary,
  });

  final VocabularyItem item;
  final VoidCallback? onOpenSpeak;
  final VoidCallback onSaveVocabulary;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            VocabularyThumbnailImage(item: item, size: 92),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.word,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          item.ipa,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${item.partOfSpeech} · ${item.meaningVi}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CopyableText(
                    item.simpleMeaningEn,
                    copyLabel: 'Đã copy meaning',
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      PrimaryActionButton(
                        label: 'Speak',
                        icon: Icons.record_voice_over,
                        onPressed: onOpenSpeak == null
                            ? null
                            : () {
                                Navigator.of(context).pop();
                                onOpenSpeak?.call();
                              },
                      ),
                      PrimaryActionButton(
                        label: 'Lưu từ này',
                        icon: Icons.bookmark_add_outlined,
                        isOutlined: true,
                        onPressed: onSaveVocabulary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.children});

  final String title;
  final List<String> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            for (final child in children) ...[
              CopyableText(child, copyLabel: 'Đã copy sentence'),
              if (child != children.last) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuizCard extends StatelessWidget {
  const _QuizCard({
    required this.item,
    required this.selectedAnswer,
    required this.onChanged,
  });

  final VocabularyItem item;
  final String? selectedAnswer;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final answered = selectedAnswer != null;
    final correct = selectedAnswer == item.correctAnswer;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mini quiz',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            CopyableText(item.quizQuestion, copyLabel: 'Đã copy câu hỏi'),
            const SizedBox(height: 8),
            for (final option in item.quizOptions)
              RadioListTile<String>(
                contentPadding: EdgeInsets.zero,
                value: option,
                groupValue: selectedAnswer,
                onChanged: onChanged,
                title: Text(option),
              ),
            if (answered)
              Text(
                correct
                    ? 'Đúng rồi.'
                    : 'Chưa đúng. Đáp án: ${item.correctAnswer}',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: correct
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.error,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
