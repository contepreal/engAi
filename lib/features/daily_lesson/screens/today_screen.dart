import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_error_view.dart';
import '../../../shared/widgets/app_loading_view.dart';
import '../../../shared/widgets/primary_action_button.dart';
import '../../learning_history/screens/learning_history_screen.dart';
import '../models/daily_lesson.dart';
import '../models/vocabulary_item.dart';
import '../providers/daily_lesson_provider.dart';
import '../widgets/lesson_section_card.dart';
import '../widgets/vocab_card.dart';
import 'phrasal_verb_screen.dart';
import 'phrase_video_screen.dart';
import 'vocabulary_detail_screen.dart';

enum _TodayContentSection { vocabulary, phrasalVerb, phraseVideo }

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key, required this.onOpenSpeak});

  final VoidCallback onOpenSpeak;

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  final _vocabularyQueryController = TextEditingController();
  _TodayContentSection _selectedSection = _TodayContentSection.vocabulary;
  String? _selectedWord;

  @override
  void dispose() {
    _vocabularyQueryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(dailyLessonControllerProvider);
    return controller.lesson.when(
      loading: () =>
          const AppLoadingView(message: 'Đang chuẩn bị bài học hôm nay...'),
      error: (error, _) => AppErrorView(
        message: 'Chưa tải được bài học. Hãy thử lại hoặc dùng dữ liệu mẫu.',
        onRetry: controller.loadInitialLesson,
      ),
      data: (lesson) => RefreshIndicator(
        onRefresh: controller.refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            _Header(lesson: lesson),
            if (controller.notice != null) ...[
              const SizedBox(height: 14),
              _Notice(text: controller.notice!),
            ],
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: const [
                _ProgressChip(icon: Icons.style, label: '5 từ mới'),
                _ProgressChip(icon: Icons.repeat, label: '10 lần lặp'),
                _ProgressChip(icon: Icons.forum, label: '1 role-play'),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: PrimaryActionButton(
                    label: 'Tạo bài học hôm nay',
                    icon: Icons.auto_awesome,
                    isLoading: controller.isGenerating,
                    onPressed: controller.generateTodayLesson,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryActionButton(
                    label: 'Dùng dữ liệu mẫu',
                    icon: Icons.science_outlined,
                    isOutlined: true,
                    onPressed: controller.useMockLesson,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            PrimaryActionButton(
              label: 'Từ đã học',
              icon: Icons.bookmarks_outlined,
              isOutlined: true,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const LearningHistoryScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            _LessonContentSelector(
              selectedSection: _selectedSection,
              onChanged: (section) => setState(() {
                _selectedSection = section;
              }),
            ),
            const SizedBox(height: 12),
            ..._buildSelectedContent(context, lesson),
          ],
        ),
      ),
    );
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

  List<Widget> _buildSelectedContent(BuildContext context, DailyLesson lesson) {
    return switch (_selectedSection) {
      _TodayContentSection.vocabulary => _buildVocabularyContent(
        context,
        lesson,
      ),
      _TodayContentSection.phrasalVerb => _buildPhrasalVerbContent(
        context,
        lesson,
      ),
      _TodayContentSection.phraseVideo => _buildPhraseVideoContent(
        context,
        lesson,
      ),
    };
  }

  List<Widget> _buildVocabularyContent(
    BuildContext context,
    DailyLesson lesson,
  ) {
    final query = _vocabularyQueryController.text.trim().toLowerCase();
    final filteredVocabulary = lesson.vocabulary.where((item) {
      final matchesWord = _selectedWord == null || item.word == _selectedWord;
      final haystack = [
        item.word,
        item.meaningVi,
        item.partOfSpeech,
        item.simpleMeaningEn,
        item.workplaceSentence,
        ...item.collocations,
      ].join(' ').toLowerCase();
      final matchesQuery = query.isEmpty || haystack.contains(query);
      return matchesWord && matchesQuery;
    }).toList();

    return [
      Text(
        'Từ vựng hôm nay',
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _vocabularyQueryController,
        decoration: const InputDecoration(
          labelText: 'Lọc từ vựng',
          hintText: 'feasible, deadline, adjective...',
          prefixIcon: Icon(Icons.search),
        ),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ChoiceChip(
            label: const Text('Tất cả'),
            selected: _selectedWord == null,
            onSelected: (_) => setState(() => _selectedWord = null),
          ),
          for (final item in lesson.vocabulary)
            ChoiceChip(
              label: Text(item.word),
              selected: _selectedWord == item.word,
              onSelected: (_) => setState(() => _selectedWord = item.word),
            ),
        ],
      ),
      const SizedBox(height: 12),
      if (filteredVocabulary.isEmpty)
        const _EmptyFilteredVocabulary()
      else
        for (final item in filteredVocabulary) ...[
          VocabCard(
            item: item,
            onListen: () => ref.read(ttsServiceProvider).speak(item.word),
            onTap: () => _openVocabulary(context, ref, item),
            onPractice: () async {
              await ref
                  .read(dailyLessonControllerProvider)
                  .selectVocabulary(item);
              widget.onOpenSpeak();
            },
          ),
          const SizedBox(height: 12),
        ],
    ];
  }

  List<Widget> _buildPhrasalVerbContent(
    BuildContext context,
    DailyLesson lesson,
  ) {
    return [
      LessonSectionCard(
        title: lesson.phrasalVerb.phrasalVerb,
        subtitle: 'Phrasal verb',
        leading: const Icon(Icons.bolt_outlined),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openPhrasalVerb(context, lesson),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lesson.phrasalVerb.meaningVi),
            const SizedBox(height: 10),
            Text(
              lesson.phrasalVerb.examples.first,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                PrimaryActionButton(
                  label: 'Nghe mẫu',
                  icon: Icons.volume_up,
                  isOutlined: true,
                  onPressed: () => ref
                      .read(ttsServiceProvider)
                      .speak(lesson.phrasalVerb.speakingDrillSentence),
                ),
                PrimaryActionButton(
                  label: 'Xem bài học',
                  icon: Icons.open_in_new,
                  onPressed: () => _openPhrasalVerb(context, lesson),
                ),
              ],
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildPhraseVideoContent(
    BuildContext context,
    DailyLesson lesson,
  ) {
    return [
      LessonSectionCard(
        title: lesson.phraseVideo.phrase,
        subtitle: 'Short phrase video card',
        leading: const Icon(Icons.smart_display_outlined),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openPhraseVideo(context, lesson),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lesson.phraseVideo.hook),
            const SizedBox(height: 10),
            Text(
              lesson.phraseVideo.exampleSentence,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            PrimaryActionButton(
              label: 'Xem storyboard',
              icon: Icons.open_in_new,
              onPressed: () => _openPhraseVideo(context, lesson),
            ),
          ],
        ),
      ),
    ];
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

class _LessonContentSelector extends StatelessWidget {
  const _LessonContentSelector({
    required this.selectedSection,
    required this.onChanged,
  });

  final _TodayContentSection selectedSection;
  final ValueChanged<_TodayContentSection> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<_TodayContentSection>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(
          value: _TodayContentSection.vocabulary,
          icon: Icon(Icons.style_outlined),
          label: Text('Từ'),
        ),
        ButtonSegment(
          value: _TodayContentSection.phrasalVerb,
          icon: Icon(Icons.bolt_outlined),
          label: Text('Phrasal'),
        ),
        ButtonSegment(
          value: _TodayContentSection.phraseVideo,
          icon: Icon(Icons.smart_display_outlined),
          label: Text('Phrase'),
        ),
      ],
      selected: {selectedSection},
      onSelectionChanged: (value) => onChanged(value.first),
    );
  }
}

class _EmptyFilteredVocabulary extends StatelessWidget {
  const _EmptyFilteredVocabulary();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.filter_alt_off_outlined,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Không có từ phù hợp. Thử đổi từ khóa hoặc chọn Tất cả.',
              ),
            ),
          ],
        ),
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
          'Hôm nay học gì?',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          '5 từ mới + 1 cụm từ + 1 phrasal verb + luyện nói',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          lesson.theme,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _ProgressChip extends StatelessWidget {
  const _ProgressChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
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
