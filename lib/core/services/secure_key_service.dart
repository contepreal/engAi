import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureKeyService {
  SecureKeyService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const openAiApiKey = 'openai_api_key';

  final FlutterSecureStorage _storage;

  Future<String?> readApiKey() async {
    final value = await _storage.read(key: openAiApiKey);
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  Future<void> saveApiKey(String apiKey) async {
    await _storage.write(key: openAiApiKey, value: apiKey.trim());
  }

  Future<void> clearApiKey() async {
    await _storage.delete(key: openAiApiKey);
  }
}
