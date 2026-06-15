import 'package:flutter/material.dart';

class VoiceRecordButton extends StatelessWidget {
  const VoiceRecordButton({
    super.key,
    required this.isRecording,
    required this.onPressed,
  });

  final bool isRecording;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: isRecording ? 'Dừng' : 'Ghi âm',
      onPressed: onPressed,
      icon: Icon(isRecording ? Icons.stop : Icons.mic),
    );
  }
}
