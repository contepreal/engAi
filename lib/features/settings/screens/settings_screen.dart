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
  bool _isTesting = false;

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final apiKeyStatus = ref.watch(apiKeyStatusProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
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
            child: apiKeyStatus.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('Chưa kiểm tra được API key.'),
              data: (status) => _ApiKeyStatusView(status: status),
            ),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _apiKeyController,
          obscureText: true,
          enableSuggestions: false,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'OpenAI API key',
            hintText: 'sk-...',
            prefixIcon: Icon(Icons.key_outlined),
          ),
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PrimaryActionButton(
              label: 'Lưu API key trên thiết bị',
              icon: Icons.save,
              isLoading: _isSaving,
              onPressed: _saveKey,
            ),
            const SizedBox(height: 10),
            PrimaryActionButton(
              label: 'Test kết nối',
              icon: Icons.wifi_tethering,
              isLoading: _isTesting,
              isOutlined: true,
              onPressed: apiKeyStatus.maybeWhen(
                data: (status) => status.hasKey ? _testConnection : null,
                orElse: () => null,
              ),
            ),
            const SizedBox(height: 10),
            PrimaryActionButton(
              label: 'Xóa key đã lưu',
              icon: Icons.delete_outline,
              isOutlined: true,
              onPressed: _clearKey,
            ),
          ],
        ),
        const SizedBox(height: 18),
        _ModelCard(textModel: AppConfig.textModel),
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
    ref.invalidate(apiKeyStatusProvider);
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
    ref.invalidate(apiKeyStatusProvider);
    ref.invalidate(apiKeyProvider);
    ref.invalidate(aiContentServiceProvider);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã xóa API key đã lưu.')));
    }
  }

  Future<void> _testConnection() async {
    if (_isTesting) {
      return;
    }

    setState(() => _isTesting = true);
    try {
      final service = await ref.read(aiContentServiceProvider.future);
      final result = await service.lookupVocabulary(
        query: 'deadline',
        learnerProfile: AppConfig.learnerProfile,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kết nối OK. Test trả về: ${result.word}.')),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chưa kết nối được. Hãy kiểm tra API key hoặc mạng.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isTesting = false);
      }
    }
  }
}

class _ApiKeyStatusView extends StatelessWidget {
  const _ApiKeyStatusView({required this.status});

  final ApiKeyStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, title, description, color) = switch (status.source) {
      ApiKeySource.mockMode => (
        Icons.key_off_outlined,
        'Mock mode',
        'Chưa có API key. App đang dùng dữ liệu mẫu cho mọi AI call.',
        scheme.onSurfaceVariant,
      ),
      ApiKeySource.dartDefine => (
        Icons.terminal,
        'API key từ dart-define',
        'App đang dùng OPENAI_API_KEY khi chạy build.',
        scheme.primary,
      ),
      ApiKeySource.savedOnDevice => (
        Icons.phone_android,
        'API key saved on device',
        'App đang dùng key đã lưu trong secure storage của thiết bị.',
        scheme.primary,
      ),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(description),
              if (status.hasKey) ...[
                const SizedBox(height: 6),
                Text(
                  _maskedKey(status.key!),
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _maskedKey(String key) {
    if (key.length <= 10) {
      return 'Key: ********';
    }
    return 'Key: ${key.substring(0, 6)}...${key.substring(key.length - 4)}';
  }
}

class _ModelCard extends StatelessWidget {
  const _ModelCard({required this.textModel});

  final String textModel;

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
