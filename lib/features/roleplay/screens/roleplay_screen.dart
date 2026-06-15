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

  @override
  void dispose() {
    _draftController.dispose();
    super.dispose();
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

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hội thoại AI',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    Text(controller.scenario?.title ?? 'Role-play'),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Lặp lại',
                onPressed: controller.reset,
                icon: const Icon(Icons.restart_alt),
              ),
            ],
          ),
        ),
        if (controller.isLoading) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            children: [
              for (final message in controller.messages) ...[
                ChatBubble(message: message),
                const SizedBox(height: 10),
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
        Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            12 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              VoiceRecordButton(
                isRecording: _isRecording,
                onPressed: _toggleRecording,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _draftController,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  decoration: const InputDecoration(
                    hintText: 'Nói hoặc nhập câu trả lời...',
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Gửi câu trả lời',
                onPressed: controller.isLoading ? null : _send,
                icon: const Icon(Icons.send),
              ),
            ],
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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final phrase in scenario.usefulPhrases)
                      Chip(label: Text(phrase)),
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
            if (summary.feedbackVi != null) Text(summary.feedbackVi!),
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
