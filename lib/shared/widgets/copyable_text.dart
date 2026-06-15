import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CopyableText extends StatelessWidget {
  const CopyableText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.copyLabel = 'Đã copy',
    this.showCopyButton = true,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final String copyLabel;
  final bool showCopyButton;

  @override
  Widget build(BuildContext context) {
    final cleanText = text.trim();
    final content = SelectableText(cleanText, maxLines: maxLines, style: style);

    if (!showCopyButton) {
      return content;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: content),
        const SizedBox(width: 6),
        IconButton(
          tooltip: 'Copy',
          visualDensity: VisualDensity.compact,
          onPressed: cleanText.isEmpty
              ? null
              : () async {
                  await Clipboard.setData(ClipboardData(text: cleanText));
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(copyLabel)));
                  }
                },
          icon: const Icon(Icons.copy, size: 18),
        ),
      ],
    );
  }
}
