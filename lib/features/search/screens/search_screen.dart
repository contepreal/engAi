import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../daily_lesson/widgets/speak_loop_widget.dart';
import '../../../shared/widgets/copyable_text.dart';
import '../../../shared/widgets/primary_action_button.dart';
import '../models/professional_english_result.dart';
import '../models/vocabulary_lookup_result.dart';
import '../providers/search_tools_provider.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tra cứu',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tra từ vựng và biến ý tiếng Việt thành tiếng Anh công việc.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.manage_search), text: 'Từ vựng'),
              Tab(
                icon: Icon(Icons.business_center_outlined),
                text: 'Vi -> Pro',
              ),
            ],
          ),
          const Expanded(
            child: TabBarView(
              children: [_VocabularyLookupPane(), _ProfessionalEnglishPane()],
            ),
          ),
        ],
      ),
    );
  }
}

class _VocabularyLookupPane extends ConsumerStatefulWidget {
  const _VocabularyLookupPane();

  @override
  ConsumerState<_VocabularyLookupPane> createState() =>
      _VocabularyLookupPaneState();
}

class _VocabularyLookupPaneState extends ConsumerState<_VocabularyLookupPane> {
  final _queryController = TextEditingController(text: 'tight deadline');

  @override
  void initState() {
    super.initState();
    _queryController.addListener(_refreshInputState);
  }

  @override
  void dispose() {
    _queryController.removeListener(_refreshInputState);
    _queryController.dispose();
    super.dispose();
  }

  void _refreshInputState() => setState(() {});

  void _showSentencePractice(String sentence) {
    _openSentencePractice(context, sentence);
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(searchToolsControllerProvider);
    final hasQuery = _queryController.text.trim().isNotEmpty;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
      children: [
        TextField(
          controller: _queryController,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            labelText: 'Nhập từ hoặc cụm từ',
            hintText: 'deadline, clarify, follow up on...',
            prefixIcon: Icon(Icons.search),
          ),
          onSubmitted: controller.lookupVocabulary,
        ),
        const SizedBox(height: 12),
        PrimaryActionButton(
          label: 'Tra từ',
          icon: Icons.manage_search,
          isLoading: controller.isLookingUp,
          onPressed: () => controller.lookupVocabulary(_queryController.text),
        ),
        if (controller.vocabularyError != null) ...[
          const SizedBox(height: 12),
          _ErrorText(message: controller.vocabularyError!),
        ],
        const SizedBox(height: 18),
        if (controller.vocabularyResult == null)
          if (hasQuery)
            const _ReadyCard(
              title: 'Sẵn sàng tra từ',
              body: 'Bấm Tra từ để xem nghĩa, ví dụ công việc và collocations.',
            )
          else
            const _EmptyCard(
              title: 'Nhập một từ để tra nhanh',
              body:
                  'Kết quả sẽ có nghĩa tiếng Việt, giải thích đơn giản, ví dụ cụ thể, collocations và lỗi thường gặp.',
            )
        else
          _VocabularyResultCard(
            result: controller.vocabularyResult!,
            onPracticeSentence: _showSentencePractice,
          ),
      ],
    );
  }
}

class _ProfessionalEnglishPane extends ConsumerStatefulWidget {
  const _ProfessionalEnglishPane();

  @override
  ConsumerState<_ProfessionalEnglishPane> createState() =>
      _ProfessionalEnglishPaneState();
}

class _ProfessionalEnglishPaneState
    extends ConsumerState<_ProfessionalEnglishPane> {
  static const _sample =
      'Em muốn nói với sếp là deadline này hơi gấp và cần thêm người hỗ trợ.';

  final _ideaController = TextEditingController(text: _sample);

  @override
  void initState() {
    super.initState();
    _ideaController.addListener(_refreshInputState);
  }

  @override
  void dispose() {
    _ideaController.removeListener(_refreshInputState);
    _ideaController.dispose();
    super.dispose();
  }

  void _refreshInputState() => setState(() {});

  void _showSentencePractice(String sentence) {
    _openSentencePractice(context, sentence);
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(searchToolsControllerProvider);
    final hasIdea = _ideaController.text.trim().isNotEmpty;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
      children: [
        TextField(
          controller: _ideaController,
          minLines: 3,
          maxLines: 6,
          textInputAction: TextInputAction.newline,
          decoration: const InputDecoration(
            labelText: 'Ý bạn muốn nói bằng tiếng Việt',
            hintText: _sample,
            alignLabelWithHint: true,
            prefixIcon: Icon(Icons.edit_note),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            PrimaryActionButton(
              label: 'Viết lại bằng tiếng Anh',
              icon: Icons.auto_awesome,
              isLoading: controller.isRewriting,
              onPressed: () =>
                  controller.rewriteVietnameseIdea(_ideaController.text),
            ),
            PrimaryActionButton(
              label: 'Dùng ví dụ',
              icon: Icons.lightbulb_outline,
              isOutlined: true,
              onPressed: () => _ideaController.text = _sample,
            ),
          ],
        ),
        if (controller.professionalError != null) ...[
          const SizedBox(height: 12),
          _ErrorText(message: controller.professionalError!),
        ],
        const SizedBox(height: 18),
        if (controller.professionalResult == null)
          if (hasIdea)
            const _ReadyCard(
              title: 'Sẵn sàng viết lại',
              body:
                  'Bấm Viết lại bằng tiếng Anh để tạo các phiên bản Natural, Professional và Diplomatic.',
            )
          else
            const _EmptyCard(
              title: 'From Vietnamese to Professional English',
              body:
                  'Nhập ý bằng tiếng Việt, app sẽ tạo Natural, Professional và Diplomatic.',
            )
        else
          _ProfessionalResultCard(
            result: controller.professionalResult!,
            onPracticeSentence: _showSentencePractice,
          ),
      ],
    );
  }
}

class _VocabularyResultCard extends StatelessWidget {
  const _VocabularyResultCard({
    required this.result,
    required this.onPracticeSentence,
  });

  final VocabularyLookupResult result;
  final ValueChanged<String> onPracticeSentence;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        result.word,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                    ),
                    Text(result.ipa),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${result.partOfSpeech} · ${result.meaningVi}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                CopyableText(
                  result.simpleMeaningEn,
                  copyLabel: 'Đã copy meaning',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _ListCard(
          title: 'Ví dụ cụ thể',
          items: result.examples,
          onPracticeSentence: onPracticeSentence,
        ),
        const SizedBox(height: 12),
        _ListCard(
          title: 'Ví dụ công việc',
          items: result.workplaceExamples,
          onPracticeSentence: onPracticeSentence,
        ),
        const SizedBox(height: 12),
        _ChipCard(title: 'Collocations', items: result.collocations),
        const SizedBox(height: 12),
        _ListCard(title: 'Lỗi thường gặp', items: [result.commonMistakeVi]),
        const SizedBox(height: 12),
        _ListCard(title: 'Mẹo nhớ nhanh', items: [result.memoryTipVi]),
      ],
    );
  }
}

class _ProfessionalResultCard extends StatelessWidget {
  const _ProfessionalResultCard({
    required this.result,
    required this.onPracticeSentence,
  });

  final ProfessionalEnglishResult result;
  final ValueChanged<String> onPracticeSentence;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ToneCard(
          title: 'Natural',
          text: result.natural,
          onPracticeSentence: onPracticeSentence,
        ),
        const SizedBox(height: 12),
        _ToneCard(
          title: 'Professional',
          text: result.moreProfessional,
          onPracticeSentence: onPracticeSentence,
        ),
        const SizedBox(height: 12),
        _ToneCard(
          title: 'Diplomatic',
          text: result.moreDiplomatic,
          onPracticeSentence: onPracticeSentence,
        ),
        const SizedBox(height: 12),
        _ListCard(
          title: 'Vì sao dùng cách này?',
          items: [result.explanationVi],
        ),
        const SizedBox(height: 12),
        _ChipCard(title: 'Useful phrases', items: result.usefulPhrases),
      ],
    );
  }
}

class _ToneCard extends StatelessWidget {
  const _ToneCard({
    required this.title,
    required this.text,
    required this.onPracticeSentence,
  });

  final String title;
  final String text;
  final ValueChanged<String> onPracticeSentence;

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
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            CopyableText(text, copyLabel: 'Đã copy sentence'),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () => onPracticeSentence(text),
              icon: const Icon(Icons.record_voice_over_outlined),
              label: const Text('Luyện nói câu này'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({
    required this.title,
    required this.items,
    this.onPracticeSentence,
  });

  final String title;
  final List<String> items;
  final ValueChanged<String>? onPracticeSentence;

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
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            for (final item in items.where((item) => item.isNotEmpty)) ...[
              CopyableText(item, copyLabel: 'Đã copy sentence'),
              if (onPracticeSentence != null) ...[
                const SizedBox(height: 6),
                TextButton.icon(
                  onPressed: () => onPracticeSentence!(item),
                  icon: const Icon(Icons.record_voice_over_outlined),
                  label: const Text('Luyện nói câu này'),
                ),
              ],
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChipCard extends StatelessWidget {
  const _ChipCard({required this.title, required this.items});

  final String title;
  final List<String> items;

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
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in items.where((item) => item.isNotEmpty))
                  Chip(label: Text(item)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadyCard extends StatelessWidget {
  const _ReadyCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.touch_app_outlined, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.auto_awesome,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(body),
          ],
        ),
      ),
    );
  }
}

void _openSentencePractice(BuildContext context, String sentence) {
  final trimmed = sentence.trim();
  if (trimmed.isEmpty) {
    return;
  }

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      return FractionallySizedBox(
        heightFactor: 0.78,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: SpeakLoopWidget(
              speakLoop: [trimmed],
              storageKey: 'search:${trimmed.hashCode}',
            ),
          ),
        ),
      );
    },
  );
}

class _ErrorText extends StatelessWidget {
  const _ErrorText({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: TextStyle(
        color: Theme.of(context).colorScheme.error,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}
