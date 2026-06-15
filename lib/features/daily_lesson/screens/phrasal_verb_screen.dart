import 'package:flutter/material.dart';

import '../models/phrasal_verb_lesson.dart';
import '../widgets/speak_loop_widget.dart';

class PhrasalVerbScreen extends StatelessWidget {
  const PhrasalVerbScreen({super.key, required this.lesson});

  final PhrasalVerbLesson lesson;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(lesson.phrasalVerb)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _CardBlock(
            title: lesson.phrasalVerb,
            subtitle: lesson.meaningVi,
            children: [lesson.simpleMeaningEn],
          ),
          const SizedBox(height: 14),
          _CardBlock(title: 'Khi dùng', children: lesson.useCases),
          const SizedBox(height: 14),
          _CardBlock(title: 'Ví dụ dễ nhớ', children: lesson.examples),
          const SizedBox(height: 14),
          _CardBlock(title: 'Mini dialogue', children: lesson.miniDialogue),
          const SizedBox(height: 14),
          _CardBlock(
            title: 'Lỗi thường gặp',
            children: [lesson.commonMistakeVi],
          ),
          const SizedBox(height: 14),
          _CardBlock(title: 'Mẹo nhớ', children: [lesson.memoryTipVi]),
          const SizedBox(height: 14),
          _CardBlock(
            title: 'Thực hành',
            children: [lesson.practiceQuestion, lesson.suggestedAnswer],
          ),
          const SizedBox(height: 14),
          SpeakLoopWidget(
            speakLoop: [
              lesson.phrasalVerb,
              ...lesson.examples,
              lesson.speakingDrillSentence,
            ],
            storageKey: lesson.phrasalVerb,
          ),
        ],
      ),
    );
  }
}

class _CardBlock extends StatelessWidget {
  const _CardBlock({
    required this.title,
    required this.children,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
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
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!, style: Theme.of(context).textTheme.titleMedium),
            ],
            const SizedBox(height: 10),
            for (final child in children) ...[
              Text(child),
              if (child != children.last) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}
