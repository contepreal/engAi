import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_error_view.dart';
import '../../../shared/widgets/app_loading_view.dart';
import '../../../shared/widgets/primary_action_button.dart';
import '../../learning_history/providers/learning_history_provider.dart';
import '../../learning_history/screens/learning_history_screen.dart';
import '../models/daily_lesson.dart';
import '../models/vocabulary_item.dart';
import '../providers/daily_lesson_provider.dart';
import '../widgets/lesson_section_card.dart';
import '../widgets/vocab_card.dart';
import 'phrasal_verb_screen.dart';
import 'phrase_video_screen.dart';
import 'vocabulary_detail_screen.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key, required this.onOpenSpeak});

  final VoidCallback onOpenSpeak;

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  final Set<String> _heardWords = {};
  final Set<String> _spokenWords = {};

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(dailyLessonControllerProvider);
    final history = ref.watch(learningHistoryControllerProvider);
    return controller.lesson.when(
      loading: () =>
          const AppLoadingView(message: 'Đang chuẩn bị bài học hôm nay...'),
      error: (error, _) => AppErrorView(
        message: 'Chưa tải được bài học. Hãy thử lại hoặc dùng dữ liệu mẫu.',
        onRetry: controller.loadInitialLesson,
      ),
      data: (lesson) {
        final doneWords = lesson.vocabulary
            .where(
              (item) => history.records.any(
                (record) =>
                    record.lessonDate == lesson.date &&
                    record.word.toLowerCase() == item.word.toLowerCase(),
              ),
            )
            .toSet();
        final doneCount = doneWords.length;
        final nextWord = lesson.vocabulary.firstWhere(
          (item) => !doneWords.contains(item),
          orElse: () => lesson.vocabulary.first,
        );

        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
            children: [
              _Header(lesson: lesson),
              if (controller.notice != null) ...[
                const SizedBox(height: 14),
                _Notice(text: controller.notice!),
              ],
              const SizedBox(height: 18),
              _MissionProgressCard(
                doneCount: doneCount,
                totalCount: lesson.vocabulary.length,
                theme: lesson.theme,
              ),
              const SizedBox(height: 14),
              PrimaryActionButton(
                label: 'Tiếp tục học',
                icon: Icons.play_arrow,
                onPressed: () async {
                  setState(() => _spokenWords.add(nextWord.word));
                  await ref
                      .read(dailyLessonControllerProvider)
                      .selectVocabulary(nextWord);
                  widget.onOpenSpeak();
                },
              ),
              const SizedBox(height: 12),
              _SecondaryActions(
                isGenerating: controller.isGenerating,
                onGenerate: () =>
                    _generateLesson(lesson: lesson, completedCount: doneCount),
                onUseMock: () =>
                    _useMockLesson(lesson: lesson, completedCount: doneCount),
                onOpenHistory: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const LearningHistoryScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              _SectionTitle(
                title: '1. Từ vựng hôm nay',
                subtitle: 'Nghe, hiểu nghĩa, rồi luyện nói từng từ.',
              ),
              const SizedBox(height: 12),
              for (final item in lesson.vocabulary) ...[
                VocabCard(
                  key: ValueKey('${lesson.id}-${item.word}'),
                  item: item,
                  status: _statusFor(item, doneWords),
                  onListen: () {
                    setState(() => _heardWords.add(item.word));
                    ref.read(ttsServiceProvider).speak(item.word);
                  },
                  onTap: () => _openVocabulary(context, ref, item),
                  onPractice: () async {
                    setState(() => _spokenWords.add(item.word));
                    await ref
                        .read(dailyLessonControllerProvider)
                        .selectVocabulary(item);
                    widget.onOpenSpeak();
                  },
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 8),
              _SectionTitle(
                title: '2. Phrasal verb',
                subtitle: 'Một cụm dùng được ngay trong công việc.',
              ),
              const SizedBox(height: 12),
              LessonSectionCard(
                title: lesson.phrasalVerb.phrasalVerb,
                subtitle: lesson.phrasalVerb.meaningVi,
                leading: const Icon(Icons.bolt_outlined),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openPhrasalVerb(context, lesson),
                child: Text(lesson.phrasalVerb.examples.first),
              ),
              const SizedBox(height: 20),
              _SectionTitle(
                title: '3. Phrase card',
                subtitle: 'Một câu ngắn để nói tự nhiên hơn.',
              ),
              const SizedBox(height: 12),
              LessonSectionCard(
                title: lesson.phraseVideo.phrase,
                subtitle: lesson.phraseVideo.meaningVi,
                leading: const Icon(Icons.smart_display_outlined),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openPhraseVideo(context, lesson),
                child: Text(lesson.phraseVideo.exampleSentence),
              ),
            ],
          ),
        );
      },
    );
  }

  VocabCardStatus _statusFor(
    VocabularyItem item,
    Set<VocabularyItem> doneWords,
  ) {
    if (doneWords.contains(item)) {
      return VocabCardStatus.done;
    }
    if (_spokenWords.contains(item.word)) {
      return VocabCardStatus.spoken;
    }
    if (_heardWords.contains(item.word)) {
      return VocabCardStatus.heard;
    }
    return VocabCardStatus.newWord;
  }

  Future<void> _generateLesson({
    required DailyLesson lesson,
    required int completedCount,
  }) async {
    final shouldReplace = await _confirmLessonReplacement(
      lesson: lesson,
      completedCount: completedCount,
      actionLabel: 'Reset và tạo bài mới',
    );
    if (!shouldReplace || !mounted) {
      return;
    }

    final didGenerate = await ref
        .read(dailyLessonControllerProvider)
        .generateTodayLesson();
    if (didGenerate && mounted) {
      setState(() {
        _heardWords.clear();
        _spokenWords.clear();
      });
    }
  }

  Future<void> _useMockLesson({
    required DailyLesson lesson,
    required int completedCount,
  }) async {
    final shouldReplace = await _confirmLessonReplacement(
      lesson: lesson,
      completedCount: completedCount,
      actionLabel: 'Reset và dùng dữ liệu mẫu',
    );
    if (!shouldReplace || !mounted) {
      return;
    }

    await ref.read(dailyLessonControllerProvider).useMockLesson();
    if (mounted) {
      setState(() {
        _heardWords.clear();
        _spokenWords.clear();
      });
    }
  }

  Future<bool> _confirmLessonReplacement({
    required DailyLesson lesson,
    required int completedCount,
    required String actionLabel,
  }) async {
    final remainingCount = lesson.vocabulary.length - completedCount;
    if (remainingCount <= 0) {
      return true;
    }

    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            icon: const Icon(Icons.restart_alt),
            title: const Text('Reset từ vựng hôm nay?'),
            content: Text(
              'Bạn còn $remainingCount từ chưa đánh dấu đã học. '
              'Nếu tiếp tục, các từ này sẽ được thay bằng bài mới. '
              'Những từ đã học vẫn được giữ trong mục Từ đã học.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Giữ bài hiện tại'),
              ),
              FilledButton.icon(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                icon: const Icon(Icons.restart_alt),
                label: Text(actionLabel),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _openVocabulary(
    BuildContext context,
    WidgetRef ref,
    VocabularyItem item,
  ) async {
    await ref.read(dailyLessonControllerProvider).selectVocabulary(item);
    if (!context.mounted) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            VocabularyDetailScreen(item: item, onOpenSpeak: widget.onOpenSpeak),
      ),
    );
  }

  void _openPhrasalVerb(BuildContext context, DailyLesson lesson) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PhrasalVerbScreen(lesson: lesson.phrasalVerb),
      ),
    );
  }

  void _openPhraseVideo(BuildContext context, DailyLesson lesson) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PhraseVideoScreen(card: lesson.phraseVideo),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.lesson});

  final DailyLesson lesson;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daily Mission',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
      ],
    );
  }
}

class _MissionProgressCard extends StatelessWidget {
  const _MissionProgressCard({
    required this.doneCount,
    required this.totalCount,
    required this.theme,
  });

  final int doneCount;
  final int totalCount;
  final String theme;

  @override
  Widget build(BuildContext context) {
    final progress = totalCount == 0 ? 0.0 : doneCount / totalCount;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flag_outlined, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    doneCount >= totalCount
                        ? 'Hoàn thành mission hôm nay'
                        : 'Đang học hôm nay',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text('$doneCount/$totalCount từ đã xong')),
                Chip(label: Text(theme)),
                const Chip(label: Text('1 role-play')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SecondaryActions extends StatelessWidget {
  const _SecondaryActions({
    required this.isGenerating,
    required this.onGenerate,
    required this.onUseMock,
    required this.onOpenHistory,
  });

  final bool isGenerating;
  final VoidCallback onGenerate;
  final VoidCallback onUseMock;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tác vụ khác',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            PrimaryActionButton(
              label: 'Tạo bài học hôm nay',
              icon: Icons.auto_awesome,
              isOutlined: true,
              isLoading: isGenerating,
              onPressed: onGenerate,
            ),
            const SizedBox(height: 8),
            PrimaryActionButton(
              label: 'Dùng dữ liệu mẫu',
              icon: Icons.science_outlined,
              isOutlined: true,
              onPressed: onUseMock,
            ),
            const SizedBox(height: 8),
            PrimaryActionButton(
              label: 'Từ đã học',
              icon: Icons.bookmarks_outlined,
              isOutlined: true,
              onPressed: onOpenHistory,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(text, style: TextStyle(color: scheme.onSecondaryContainer)),
      ),
    );
  }
}
