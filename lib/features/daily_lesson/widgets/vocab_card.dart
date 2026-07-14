import 'package:flutter/material.dart';

import '../../../shared/widgets/primary_action_button.dart';
import '../models/vocabulary_item.dart';

enum VocabCardStatus { newWord, heard, spoken, done }

class VocabCard extends StatelessWidget {
  const VocabCard({
    super.key,
    required this.item,
    required this.status,
    required this.onTap,
    required this.onPractice,
    this.onListen,
  });

  final VocabularyItem item;
  final VocabCardStatus status;
  final VoidCallback onTap;
  final VoidCallback onPractice;
  final VoidCallback? onListen;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _VocabularyImage(item: item, size: 78),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.word,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Text(
                          item.ipa,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                        if (onListen != null) ...[
                          const SizedBox(width: 4),
                          IconButton.filledTonal(
                            tooltip: 'Nghe từ',
                            visualDensity: VisualDensity.compact,
                            onPressed: onListen,
                            icon: const Icon(Icons.volume_up, size: 18),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          item.meaningVi,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        _StatusChip(status: status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.workplaceSentence,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: PrimaryActionButton(
                        label: 'Luyện nói',
                        icon: Icons.mic,
                        onPressed: onPractice,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final VocabCardStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final config = switch (status) {
      VocabCardStatus.newWord => (
        label: 'New',
        icon: Icons.fiber_new,
        color: scheme.surfaceContainerHighest,
        foreground: scheme.onSurfaceVariant,
      ),
      VocabCardStatus.heard => (
        label: 'Heard',
        icon: Icons.volume_up,
        color: scheme.secondaryContainer,
        foreground: scheme.onSecondaryContainer,
      ),
      VocabCardStatus.spoken => (
        label: 'Spoken',
        icon: Icons.mic,
        color: scheme.tertiaryContainer,
        foreground: scheme.onTertiaryContainer,
      ),
      VocabCardStatus.done => (
        label: 'Done',
        icon: Icons.check_circle,
        color: scheme.primaryContainer,
        foreground: scheme.onPrimaryContainer,
      ),
    };

    return Chip(
      visualDensity: VisualDensity.compact,
      avatar: Icon(config.icon, size: 16, color: config.foreground),
      label: Text(config.label),
      labelStyle: TextStyle(
        color: config.foreground,
        fontWeight: FontWeight.w700,
      ),
      backgroundColor: config.color,
      side: BorderSide.none,
    );
  }
}

class VocabularyHeroImage extends StatelessWidget {
  const VocabularyHeroImage({super.key, required this.item});

  final VocabularyItem item;

  @override
  Widget build(BuildContext context) {
    return _VocabularyImage(item: item, size: double.infinity, height: 220);
  }
}

class VocabularyThumbnailImage extends StatelessWidget {
  const VocabularyThumbnailImage({
    super.key,
    required this.item,
    this.size = 92,
  });

  final VocabularyItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    return _VocabularyImage(item: item, size: size);
  }
}

class _VocabularyImage extends StatelessWidget {
  const _VocabularyImage({required this.item, required this.size, this.height});

  final VocabularyItem item;
  final double size;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(8);
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: size,
        height: height ?? size,
        child: _Placeholder(item: item),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.item});

  final VocabularyItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [scheme.primaryContainer, scheme.tertiaryContainer],
            ),
          ),
        ),
        Positioned(
          right: -10,
          top: -8,
          child: Icon(
            Icons.circle,
            size: 42,
            color: scheme.surface.withValues(alpha: 0.32),
          ),
        ),
        Positioned(
          left: -8,
          bottom: -10,
          child: Icon(
            Icons.circle,
            size: 34,
            color: scheme.surface.withValues(alpha: 0.22),
          ),
        ),
        Center(
          child: Icon(
            _iconForPartOfSpeech(item.partOfSpeech),
            color: scheme.onPrimaryContainer,
            size: 30,
          ),
        ),
      ],
    );
  }

  IconData _iconForPartOfSpeech(String partOfSpeech) {
    final value = partOfSpeech.toLowerCase();
    if (value.contains('verb')) {
      return Icons.directions_run;
    }
    if (value.contains('noun')) {
      return Icons.inventory_2_outlined;
    }
    if (value.contains('adjective')) {
      return Icons.auto_awesome;
    }
    return Icons.work_outline;
  }
}
