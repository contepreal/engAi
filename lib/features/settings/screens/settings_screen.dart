import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../shared/widgets/primary_action_button.dart';
import '../../daily_lesson/providers/daily_lesson_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _apiKeyController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final apiKey = ref.watch(apiKeyProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        Text(
          'Cài đặt',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          'Dùng dữ liệu mẫu mặc định, hoặc thêm API key để thử AI.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: apiKey.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('Chưa kiểm tra được API key.'),
              data: (key) => Row(
                children: [
                  Icon(
                    key == null ? Icons.key_off_outlined : Icons.key,
                    color: key == null
                        ? Theme.of(context).colorScheme.onSurfaceVariant
                        : Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      key == null
                          ? 'Chưa có API key. App đang dùng dữ liệu mẫu.'
                          : 'API key khả dụng cho MVP/testing.',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _apiKeyController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'OpenAI API key',
            hintText: 'sk-...',
            prefixIcon: Icon(Icons.key_outlined),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: PrimaryActionButton(
                label: 'Lưu key',
                icon: Icons.save,
                isLoading: _isSaving,
                onPressed: _saveKey,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PrimaryActionButton(
                label: 'Xóa key',
                icon: Icons.delete_outline,
                isOutlined: true,
                onPressed: _clearKey,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _ModelCard(
          textModel: AppConfig.textModel,
          imageModel: AppConfig.imageModel,
        ),
        const SizedBox(height: 14),
        _WarningCard(
          text:
              'API key trong mobile app chỉ phù hợp cho MVP/testing trên máy cá nhân. Production nên dùng backend proxy để bảo vệ key và kiểm soát chi phí.',
        ),
      ],
    );
  }

  Future<void> _saveKey() async {
    final key = _apiKeyController.text.trim();
    if (key.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hãy nhập API key trước khi lưu.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    await ref.read(secureKeyServiceProvider).saveApiKey(key);
    ref.invalidate(apiKeyProvider);
    ref.invalidate(aiContentServiceProvider);
    _apiKeyController.clear();
    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã lưu API key cho local testing.')),
      );
    }
  }

  Future<void> _clearKey() async {
    await ref.read(secureKeyServiceProvider).clearApiKey();
    ref.invalidate(apiKeyProvider);
    ref.invalidate(aiContentServiceProvider);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã xóa API key đã lưu.')));
    }
  }
}

class _ModelCard extends StatelessWidget {
  const _ModelCard({required this.textModel, required this.imageModel});

  final String textModel;
  final String imageModel;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Model',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Text('Text: $textModel'),
            const SizedBox(height: 6),
            Text('Image: $imageModel'),
          ],
        ),
      ),
    );
  }
}

class _WarningCard extends StatelessWidget {
  const _WarningCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.warning_amber, color: scheme.onErrorContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
