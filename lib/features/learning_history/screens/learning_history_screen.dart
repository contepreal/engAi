import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/learned_vocabulary_record.dart';
import '../providers/learning_history_provider.dart';

enum HistoryGroupMode { date, theme, partOfSpeech }

class LearningHistoryScreen extends ConsumerStatefulWidget {
  const LearningHistoryScreen({super.key});

  @override
  ConsumerState<LearningHistoryScreen> createState() =>
      _LearningHistoryScreenState();
}

class _LearningHistoryScreenState extends ConsumerState<LearningHistoryScreen> {
  final _searchController = TextEditingController();
  HistoryGroupMode _groupMode = HistoryGroupMode.date;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(learningHistoryControllerProvider);
    final filtered = _filter(controller.records);
    final groups = _group(filtered);

    return Scaffold(
      appBar: AppBar(title: const Text('Từ đã học')),
      body: RefreshIndicator(
        onRefresh: controller.loadRecords,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _SummaryCard(
              totalWords: controller.totalWords,
              totalPracticeCount: controller.totalPracticeCount,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Tìm từ, nghĩa, theme...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            SegmentedButton<HistoryGroupMode>(
              segments: const [
                ButtonSegment(
                  value: HistoryGroupMode.date,
                  icon: Icon(Icons.calendar_today),
                  label: Text('Ngày'),
                ),
                ButtonSegment(
                  value: HistoryGroupMode.theme,
                  icon: Icon(Icons.topic_outlined),
                  label: Text('Theme'),
                ),
                ButtonSegment(
                  value: HistoryGroupMode.partOfSpeech,
                  icon: Icon(Icons.category_outlined),
                  label: Text('Loại'),
                ),
              ],
              selected: {_groupMode},
              onSelectionChanged: (value) {
                setState(() => _groupMode = value.first);
              },
            ),
            const SizedBox(height: 14),
            if (controller.isLoading)
              const LinearProgressIndicator()
            else if (controller.records.isEmpty)
              const _EmptyHistoryCard()
            else if (filtered.isEmpty)
              const _EmptyFilterCard()
            else
              for (final entry in groups.entries) ...[
                _HistoryGroupCard(title: entry.key, records: entry.value),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }

  List<LearnedVocabularyRecord> _filter(List<LearnedVocabularyRecord> records) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      return records;
    }
    return records.where((record) {
      final haystack = [
        record.word,
        record.meaningVi,
        record.simpleMeaningEn,
        record.theme,
        record.partOfSpeech,
        ...record.tags,
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  Map<String, List<LearnedVocabularyRecord>> _group(
    List<LearnedVocabularyRecord> records,
  ) {
    final groups = <String, List<LearnedVocabularyRecord>>{};
    for (final record in records) {
      final key = switch (_groupMode) {
        HistoryGroupMode.date => record.lessonDate,
        HistoryGroupMode.theme => record.theme,
        HistoryGroupMode.partOfSpeech => record.partOfSpeech,
      };
      groups.putIfAbsent(key.isEmpty ? 'Khác' : key, () => []).add(record);
    }
    return groups;
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.totalWords,
    required this.totalPracticeCount,
  });

  final int totalWords;
  final int totalPracticeCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tích lũy day by day',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                Chip(label: Text('$totalWords từ đã học')),
                Chip(label: Text('$totalPracticeCount lượt luyện')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryGroupCard extends StatelessWidget {
  const _HistoryGroupCard({required this.title, required this.records});

  final String title;
  final List<LearnedVocabularyRecord> records;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        initiallyExpanded: true,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        subtitle: Text('${records.length} từ'),
        children: [
          for (final record in records)
            ListTile(
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      record.word,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text(record.ipa),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record.meaningVi),
                    const SizedBox(height: 4),
                    Text(record.workplaceSentence),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Chip(label: Text(record.partOfSpeech)),
                        Chip(label: Text('x${record.practiceCount}')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyHistoryCard extends StatelessWidget {
  const _EmptyHistoryCard();

  @override
  Widget build(BuildContext context) {
    return const _StateCard(
      icon: Icons.bookmark_add_outlined,
      title: 'Chưa có từ đã học',
      body:
          'Hoàn thành vòng Speak 10 bước hoặc bấm “Lưu từ này” trong chi tiết từ để bắt đầu tích lũy.',
    );
  }
}

class _EmptyFilterCard extends StatelessWidget {
  const _EmptyFilterCard();

  @override
  Widget build(BuildContext context) {
    return const _StateCard(
      icon: Icons.filter_alt_off_outlined,
      title: 'Không có kết quả phù hợp',
      body: 'Thử đổi từ khóa hoặc group lại theo ngày, theme, loại từ.',
    );
  }
}

class _StateCard extends StatelessWidget {
  const _StateCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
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
            Icon(icon, color: Theme.of(context).colorScheme.primary),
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
