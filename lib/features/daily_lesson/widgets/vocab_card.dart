import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../shared/widgets/copyable_text.dart';
import '../../../shared/widgets/primary_action_button.dart';
import '../models/vocabulary_item.dart';

class VocabCard extends StatelessWidget {
  const VocabCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onPractice,
    this.onListen,
  });

  final VocabularyItem item;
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
                    Text(
                      item.meaningVi,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    CopyableText(
                      item.workplaceSentence,
                      maxLines: 2,
                      copyLabel: 'Đã copy sentence',
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: PrimaryActionButton(
                        label: 'Speak',
                        icon: Icons.mic,
                        onPressed: onPractice,
                        isOutlined: true,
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
    final imageBase64 = item.imageBase64;
    final imageUrl = item.imageUrl;

    Widget child;
    if (imageBase64 != null && imageBase64.isNotEmpty) {
      child = Image.memory(
        base64Decode(imageBase64),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _Placeholder(item: item),
      );
    } else if (imageUrl != null && imageUrl.isNotEmpty) {
      child = Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _Placeholder(item: item),
      );
    } else {
      child = _Placeholder(item: item);
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(width: size, height: height ?? size, child: child),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.item});

  final VocabularyItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primaryContainer, scheme.tertiaryContainer],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            item.word,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
