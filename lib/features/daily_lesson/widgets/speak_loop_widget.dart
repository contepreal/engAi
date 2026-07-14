import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/ai_content_service.dart';
import '../../../core/services/tts_service.dart';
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
  static const _autoRepeatTarget = 15;

  late final TtsService _ttsService;
  int _index = 0;
  int _autoRepeatCount = 0;
  int _autoRepeatSession = 0;
  bool _isRecording = false;
  bool _isScoring = false;
  bool _isComplete = false;
  bool _hasRecordedCurrentStep = false;
  bool _isAutoRepeating = false;
  String _transcript = '';
  PronunciationFeedback? _feedback;

  String get _targetText => widget.speakLoop[_index];

  String get _progressKey => widget.storageKey ?? widget.speakLoop.first;

  bool get _canContinue => _hasRecordedCurrentStep || _feedback != null;

  String get _stepLabel {
    if (_index == 0) {
      return 'Word';
    }
    if (_index <= 2) {
      return 'Collocation';
    }
    if (_index <= 5) {
      return 'Short sentence';
    }
    if (_index <= 8) {
      return 'Workplace sentence';
    }
    return 'Conversation sentence';
  }

  @override
  void initState() {
    super.initState();
    _ttsService = ref.read(ttsServiceProvider);
    if (widget.speakLoop.isNotEmpty) {
      _loadProgress();
    }
  }

  @override
  void didUpdateWidget(covariant SpeakLoopWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final didFirstItemChange =
        oldWidget.speakLoop.isEmpty != widget.speakLoop.isEmpty ||
        (oldWidget.speakLoop.isNotEmpty &&
            widget.speakLoop.isNotEmpty &&
            oldWidget.speakLoop.first != widget.speakLoop.first);
    if (oldWidget.storageKey != widget.storageKey || didFirstItemChange) {
      _autoRepeatSession++;
      unawaited(_ttsService.stop());
      _index = 0;
      _autoRepeatCount = 0;
      _transcript = '';
      _feedback = null;
      _hasRecordedCurrentStep = false;
      _isComplete = false;
      _isAutoRepeating = false;
      if (widget.speakLoop.isNotEmpty) {
        _loadProgress();
      }
    }
  }

  @override
  void dispose() {
    _autoRepeatSession++;
    unawaited(_ttsService.stop());
    super.dispose();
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
            const SizedBox(height: 8),
            Chip(
              avatar: const Icon(Icons.route_outlined, size: 18),
              label: Text(_stepLabel),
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
            if (_isRecording) ...[
              const SizedBox(height: 10),
              Text(
                'Đang nghe bạn nói...',
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                PrimaryActionButton(
                  label: 'Phát âm',
                  icon: Icons.volume_up,
                  onPressed: _isAutoRepeating || _isRecording
                      ? null
                      : () => _ttsService.speak(_targetText),
                ),
                PrimaryActionButton(
                  label: _isAutoRepeating
                      ? 'Dừng $_autoRepeatCount/$_autoRepeatTarget'
                      : 'Lặp 15 lần',
                  icon: _isAutoRepeating
                      ? Icons.stop_circle_outlined
                      : Icons.repeat,
                  onPressed: _isRecording ? null : _toggleAutoRepeat,
                  isOutlined: true,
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
            if (_isAutoRepeating) ...[
              const SizedBox(height: 12),
              Semantics(
                label:
                    'Đang phát lần $_autoRepeatCount trên $_autoRepeatTarget',
                child: LinearProgressIndicator(
                  value: _autoRepeatCount / _autoRepeatTarget,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Đang nghe mẫu $_autoRepeatCount/$_autoRepeatTarget',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 16),
            _TranscriptBox(transcript: _transcript),
            if (_feedback != null) ...[
              const SizedBox(height: 16),
              _FeedbackBox(feedback: _feedback!),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: PrimaryActionButton(
                    label: 'Lặp lại',
                    icon: Icons.replay,
                    isOutlined: true,
                    onPressed: _repeatStep,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryActionButton(
                    label: _index == widget.speakLoop.length - 1
                        ? 'Hoàn thành'
                        : 'Tiếp tục',
                    icon: Icons.arrow_forward,
                    onPressed: _canContinue ? _goNext : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleRecording() async {
    if (_isAutoRepeating) {
      await _stopAutoRepeat();
    }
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
      _hasRecordedCurrentStep = false;
      _isRecording = true;
    });
    final started = await ref
        .read(speechServiceProvider)
        .startListening(
          onResult: (transcript) {
            if (mounted) {
              setState(() {
                _transcript = transcript;
                _hasRecordedCurrentStep = transcript.trim().isNotEmpty;
              });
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
        setState(() {
          _feedback = feedback;
          _hasRecordedCurrentStep = true;
        });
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

  Future<void> _toggleAutoRepeat() async {
    if (_isAutoRepeating) {
      await _stopAutoRepeat();
      return;
    }

    final session = ++_autoRepeatSession;
    final text = _targetText;
    setState(() {
      _isAutoRepeating = true;
      _autoRepeatCount = 0;
    });

    try {
      await _ttsService.stop();
      for (var count = 1; count <= _autoRepeatTarget; count++) {
        if (!mounted || session != _autoRepeatSession) {
          return;
        }
        setState(() => _autoRepeatCount = count);
        await _ttsService.speakAndWait(text);
        if (count < _autoRepeatTarget) {
          await Future<void>.delayed(const Duration(milliseconds: 400));
        }
      }
    } catch (_) {
      if (mounted && session == _autoRepeatSession) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không thể phát lặp lúc này. Hãy thử lại.'),
          ),
        );
      }
    } finally {
      if (mounted && session == _autoRepeatSession) {
        setState(() => _isAutoRepeating = false);
      }
    }
  }

  Future<void> _stopAutoRepeat({bool resetCount = false}) async {
    final shouldUpdate =
        _isAutoRepeating || (resetCount && _autoRepeatCount > 0);
    _autoRepeatSession++;
    await _ttsService.stop();
    if (mounted && shouldUpdate) {
      setState(() {
        _isAutoRepeating = false;
        if (resetCount) {
          _autoRepeatCount = 0;
        }
      });
    }
  }

  Future<void> _goNext() async {
    if (!_canContinue) {
      return;
    }
    await _stopAutoRepeat(resetCount: true);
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
      _hasRecordedCurrentStep = false;
    });
  }

  Future<void> _repeatStep() async {
    await _stopAutoRepeat(resetCount: true);
    setState(() {
      _transcript = '';
      _feedback = null;
      _hasRecordedCurrentStep = false;
    });
  }

  Future<void> _reset() async {
    await _stopAutoRepeat(resetCount: true);
    await ref
        .read(localStorageServiceProvider)
        .saveSpeakProgress(word: _progressKey, step: 0);
    setState(() {
      _index = 0;
      _isComplete = false;
      _transcript = '';
      _feedback = null;
      _hasRecordedCurrentStep = false;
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.notes, color: scheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Text(
                  'Transcript',
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              transcript.trim().isEmpty
                  ? 'Transcript sẽ hiện ở đây sau khi ghi âm.'
                  : transcript,
              style: TextStyle(
                color: transcript.trim().isEmpty
                    ? scheme.onSurfaceVariant
                    : scheme.onSurface,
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
