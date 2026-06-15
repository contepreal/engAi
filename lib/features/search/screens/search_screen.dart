import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(searchToolsControllerProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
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
          const _EmptyCard(
            title: 'Nhập một từ để tra nhanh',
            body:
                'Kết quả sẽ có nghĩa tiếng Việt, giải thích đơn giản, ví dụ cụ thể, collocations và lỗi thường gặp.',
          )
        else
          _VocabularyResultCard(result: controller.vocabularyResult!),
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
  void dispose() {
    _ideaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(searchToolsControllerProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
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
          const _EmptyCard(
            title: 'From Vietnamese to Professional English',
            body:
                'Nhập ý bằng tiếng Việt, app sẽ tạo Natural, More professional, More direct và More diplomatic.',
          )
        else
          _ProfessionalResultCard(result: controller.professionalResult!),
      ],
    );
  }
}

class _VocabularyResultCard extends StatelessWidget {
  const _VocabularyResultCard({required this.result});

  final VocabularyLookupResult result;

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
        _ListCard(title: 'Ví dụ cụ thể', items: result.examples),
        const SizedBox(height: 12),
        _ListCard(title: 'Ví dụ công việc', items: result.workplaceExamples),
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
  const _ProfessionalResultCard({required this.result});

  final ProfessionalEnglishResult result;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ToneCard(title: 'Natural', text: result.natural),
        const SizedBox(height: 12),
        _ToneCard(title: 'More professional', text: result.moreProfessional),
        const SizedBox(height: 12),
        _ToneCard(title: 'More direct', text: result.moreDirect),
        const SizedBox(height: 12),
        _ToneCard(title: 'More diplomatic', text: result.moreDiplomatic),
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
  const _ToneCard({required this.title, required this.text});

  final String title;
  final String text;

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
          ],
        ),
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.title, required this.items});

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
            for (final item in items.where((item) => item.isNotEmpty)) ...[
              CopyableText(item, copyLabel: 'Đã copy sentence'),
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
