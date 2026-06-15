import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/ai_content_service.dart';
import '../../../shared/widgets/copyable_text.dart';
import '../../../shared/widgets/primary_action_button.dart';
import '../providers/daily_lesson_provider.dart';

class SpeakLoopWidget extends ConsumerStatefulWidget {
  const SpeakLoopWidget({
    super.key,
    required this.speakLoop,
    this.storageKey,
    this.onCompleted,
  });

  final List<String> speakLoop;
  final String? storageKey;
  final Future<void> Function()? onCompleted;

  @override
  ConsumerState<SpeakLoopWidget> createState() => _SpeakLoopWidgetState();
}

class _SpeakLoopWidgetState extends ConsumerState<SpeakLoopWidget> {
  int _index = 0;
  bool _isRecording = false;
  bool _isScoring = false;
  bool _isComplete = false;
  String _transcript = '';
  PronunciationFeedback? _feedback;

  String get _targetText => widget.speakLoop[_index];

  String get _progressKey => widget.storageKey ?? widget.speakLoop.first;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  @override
  void didUpdateWidget(covariant SpeakLoopWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.storageKey != widget.storageKey ||
        oldWidget.speakLoop.first != widget.speakLoop.first) {
      _index = 0;
      _transcript = '';
      _feedback = null;
      _isComplete = false;
      _loadProgress();
    }
  }

  Future<void> _loadProgress() async {
    final progress = await ref
        .read(localStorageServiceProvider)
        .readSpeakProgress(_progressKey);
    if (!mounted || widget.speakLoop.isEmpty) {
      return;
    }
    setState(() {
      _index = progress.clamp(0, widget.speakLoop.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.speakLoop.isEmpty) {
      return const Text('Chưa có nội dung luyện nói.');
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (_isComplete) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.check_circle, color: scheme.primary, size: 34),
              const SizedBox(height: 12),
              Text(
                'Hoàn thành 10 lần lặp',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bạn đã đi hết vòng luyện nói. Hãy lặp lại nếu muốn nói tự nhiên hơn.',
              ),
              const SizedBox(height: 16),
              PrimaryActionButton(
                label: 'Lặp lại',
                icon: Icons.replay,
                onPressed: _reset,
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Vòng lặp nói',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Semantics(
                  label:
                      'Tiến độ ${_index + 1} trên ${widget.speakLoop.length}',
                  child: Chip(
                    label: Text('${_index + 1}/${widget.speakLoop.length}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (_index + 1) / widget.speakLoop.length,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 18),
            CopyableText(
              _targetText,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                PrimaryActionButton(
                  label: 'Nghe mẫu',
                  icon: Icons.volume_up,
                  onPressed: () =>
                      ref.read(ttsServiceProvider).speak(_targetText),
                ),
                PrimaryActionButton(
                  label: _isRecording ? 'Dừng' : 'Ghi âm',
                  icon: _isRecording ? Icons.stop : Icons.mic,
                  onPressed: _toggleRecording,
                  isOutlined: true,
                ),
                PrimaryActionButton(
                  label: 'Chấm phát âm',
                  icon: Icons.fact_check_outlined,
                  isLoading: _isScoring,
                  onPressed: _transcript.trim().isEmpty
                      ? null
                      : _scoreTranscript,
                  isOutlined: true,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _TranscriptBox(transcript: _transcript),
            if (_feedback != null) ...[
              const SizedBox(height: 16),
              _FeedbackBox(feedback: _feedback!),
            ],
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: PrimaryActionButton(
                label: _index == widget.speakLoop.length - 1
                    ? 'Hoàn thành'
                    : 'Tiếp tục',
                icon: Icons.arrow_forward,
                onPressed: _goNext,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      await ref.read(speechServiceProvider).stop();
      setState(() => _isRecording = false);
      if (_transcript.trim().isNotEmpty) {
        await _scoreTranscript();
      }
      return;
    }

    setState(() {
      _transcript = '';
      _feedback = null;
      _isRecording = true;
    });
    final started = await ref
        .read(speechServiceProvider)
        .startListening(
          onResult: (transcript) {
            if (mounted) {
              setState(() => _transcript = transcript);
            }
          },
        );

    if (!started && mounted) {
      setState(() => _isRecording = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không mở được micro. Hãy kiểm tra quyền ghi âm.'),
        ),
      );
    }
  }

  Future<void> _scoreTranscript() async {
    setState(() => _isScoring = true);
    try {
      final service = await ref.read(aiContentServiceProvider.future);
      final feedback = await service.evaluatePronunciation(
        targetText: _targetText,
        userTranscript: _transcript,
      );
      if (mounted) {
        setState(() => _feedback = feedback);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chưa chấm được phát âm. Hãy thử lại.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isScoring = false);
      }
    }
  }

  Future<void> _goNext() async {
    if (_index == widget.speakLoop.length - 1) {
      await ref
          .read(localStorageServiceProvider)
          .saveSpeakProgress(word: _progressKey, step: _index);
      await widget.onCompleted?.call();
      setState(() => _isComplete = true);
      return;
    }
    final next = _index + 1;
    await ref
        .read(localStorageServiceProvider)
        .saveSpeakProgress(word: _progressKey, step: next);
    setState(() {
      _index = next;
      _transcript = '';
      _feedback = null;
    });
  }

  Future<void> _reset() async {
    await ref
        .read(localStorageServiceProvider)
        .saveSpeakProgress(word: _progressKey, step: 0);
    setState(() {
      _index = 0;
      _isComplete = false;
      _transcript = '';
      _feedback = null;
    });
  }
}

class _TranscriptBox extends StatelessWidget {
  const _TranscriptBox({required this.transcript});

  final String transcript;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.notes, color: scheme.onSurfaceVariant),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                transcript.trim().isEmpty
                    ? 'Transcript sẽ hiện ở đây sau khi ghi âm.'
                    : transcript,
                style: TextStyle(
                  color: transcript.trim().isEmpty
                      ? scheme.onSurfaceVariant
                      : scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedbackBox extends StatelessWidget {
  const _FeedbackBox({required this.feedback});

  final PronunciationFeedback feedback;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Điểm phát âm',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${feedback.score}/100',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: feedback.score / 100,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: 12),
        Text(feedback.positiveFeedback),
        const SizedBox(height: 6),
        Text(feedback.correction),
        const SizedBox(height: 6),
        Text(
          feedback.practiceTip,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
