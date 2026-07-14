import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/ai_content_service.dart';
import '../../../shared/widgets/primary_action_button.dart';
import '../../daily_lesson/models/roleplay_scenario.dart';
import '../../daily_lesson/providers/daily_lesson_provider.dart';
import '../providers/roleplay_provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/voice_record_button.dart';

class RoleplayScreen extends ConsumerStatefulWidget {
  const RoleplayScreen({super.key});

  @override
  ConsumerState<RoleplayScreen> createState() => _RoleplayScreenState();
}

class _RoleplayScreenState extends ConsumerState<RoleplayScreen> {
  final _draftController = TextEditingController();
  bool _isRecording = false;
  bool _hasDraft = false;

  @override
  void initState() {
    super.initState();
    _draftController.addListener(_syncDraftState);
  }

  @override
  void dispose() {
    _draftController.removeListener(_syncDraftState);
    _draftController.dispose();
    super.dispose();
  }

  void _syncDraftState() {
    final hasDraft = _draftController.text.trim().isNotEmpty;
    if (hasDraft != _hasDraft) {
      setState(() => _hasDraft = hasDraft);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(roleplayControllerProvider);
    if (!controller.isStarted) {
      return _StartView(
        scenario: controller.currentScenario,
        onStart: controller.start,
      );
    }

    final scenario = controller.scenario ?? controller.currentScenario;
    final nextTurn = (controller.userTurnCount + 1).clamp(1, 5);
    final isFinished =
        controller.summary != null || controller.userTurnCount >= 5;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Hội thoại AI',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text('Lượt $nextTurn/5'),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Lặp lại',
                    onPressed: controller.reset,
                    icon: const Icon(Icons.restart_alt),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                scenario.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.flag_outlined,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      scenario.goal,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (controller.isLoading) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            children: [
              for (
                var index = 0;
                index < controller.messages.length;
                index++
              ) ...[
                ChatBubble(message: controller.messages[index]),
                const SizedBox(height: 10),
                if (index == 0)
                  _HintPanel(scenario: scenario, onPhraseTap: _insertPhrase),
              ],
              if (controller.errorMessage != null) ...[
                _ErrorText(message: controller.errorMessage!),
                const SizedBox(height: 10),
              ],
              if (controller.summary != null)
                _SummaryCard(summary: controller.summary!),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              10 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isRecording)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Đang nghe bạn nói...',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                if (_hasDraft)
                  _TranscriptPreview(text: _draftController.text.trim()),
                if (!isFinished) ...[
                  _SuggestedPhraseBar(
                    phrases: scenario.usefulPhrases,
                    onPhraseTap: _insertPhrase,
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    VoiceRecordButton(
                      isRecording: _isRecording,
                      onPressed: isFinished ? null : _toggleRecording,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _draftController,
                        enabled: !isFinished,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        decoration: const InputDecoration(
                          hintText: 'Nói hoặc nhập câu trả lời...',
                        ),
                        onSubmitted: (_) {
                          if (_hasDraft && !controller.isLoading) {
                            _send();
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Gửi câu trả lời',
                      onPressed:
                          controller.isLoading || !_hasDraft || isFinished
                          ? null
                          : _send,
                      icon: const Icon(Icons.send),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      await ref.read(speechServiceProvider).stop();
      setState(() => _isRecording = false);
      return;
    }

    setState(() => _isRecording = true);
    final started = await ref
        .read(speechServiceProvider)
        .startListening(
          onResult: (transcript) {
            _draftController.text = transcript;
            _draftController.selection = TextSelection.collapsed(
              offset: _draftController.text.length,
            );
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

  Future<void> _send() async {
    final text = _draftController.text.trim();
    if (text.isEmpty) {
      return;
    }
    await ref.read(speechServiceProvider).stop();
    if (mounted) {
      setState(() => _isRecording = false);
    }
    _draftController.clear();
    await ref.read(roleplayControllerProvider).sendUserText(text);
  }

  void _insertPhrase(String phrase) {
    final current = _draftController.text.trim();
    final next = current.isEmpty ? phrase : '$current $phrase';
    _draftController.text = next;
    _draftController.selection = TextSelection.collapsed(offset: next.length);
  }
}

class _StartView extends StatelessWidget {
  const _StartView({required this.scenario, required this.onStart});

  final RoleplayScenario scenario;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        Text(
          'Hội thoại AI',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          'Luyện nói theo tình huống công việc, 5 lượt rồi nhận tổng kết.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scenario.title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Chip(
                  avatar: const Icon(Icons.forum_outlined, size: 18),
                  label: const Text('5 lượt hội thoại · AI tổng kết cuối buổi'),
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(height: 12),
                Text('AI: ${scenario.aiRole}'),
                Text('Bạn: ${scenario.learnerRole}'),
                const SizedBox(height: 12),
                Text(scenario.context),
                const SizedBox(height: 12),
                Text(
                  scenario.goal,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                _Checklist(
                  items: [
                    'Trả lời theo vai: ${scenario.learnerRole}',
                    'Dùng cụm từ công việc tự nhiên',
                    'Nhận góp ý sau lượt cuối',
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final phrase in scenario.usefulPhrases)
                      ActionChip(
                        label: Text(phrase),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Gợi ý: $phrase')),
                          );
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        PrimaryActionButton(
          label: 'Bắt đầu role-play',
          icon: Icons.play_arrow,
          onPressed: onStart,
        ),
      ],
    );
  }
}

class _Checklist extends StatelessWidget {
  const _Checklist({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(item)),
              ],
            ),
          ),
      ],
    );
  }
}

class _HintPanel extends StatelessWidget {
  const _HintPanel({required this.scenario, required this.onPhraseTap});

  final RoleplayScenario scenario;
  final ValueChanged<String> onPhraseTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gợi ý cho lượt đầu',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(scenario.goal),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final phrase in scenario.usefulPhrases.take(3))
                ActionChip(
                  label: Text(phrase),
                  onPressed: () => onPhraseTap(phrase),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SuggestedPhraseBar extends StatelessWidget {
  const _SuggestedPhraseBar({required this.phrases, required this.onPhraseTap});

  final List<String> phrases;
  final ValueChanged<String> onPhraseTap;

  @override
  Widget build(BuildContext context) {
    final visible = phrases.take(4).toList();
    if (visible.isEmpty) {
      return const SizedBox.shrink();
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final phrase in visible) ...[
              ActionChip(
                label: Text(phrase),
                onPressed: () => onPhraseTap(phrase),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _TranscriptPreview extends StatelessWidget {
  const _TranscriptPreview({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Transcript preview',
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(text),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});

  final RoleplayReply summary;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tổng kết',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            Text(summary.feedbackVi ?? summary.reply),
            if (summary.suggestedBetterAnswer != null) ...[
              const SizedBox(height: 12),
              Text(
                'Suggested improved answer',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(summary.suggestedBetterAnswer!),
            ],
            if (summary.usefulPhrases.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final phrase in summary.usefulPhrases)
                    Chip(label: Text(phrase)),
                ],
              ),
            ],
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
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
