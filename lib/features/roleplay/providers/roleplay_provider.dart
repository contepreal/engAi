import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/services/ai_content_service.dart';
import '../../../core/services/mock_ai_content_service.dart';
import '../../daily_lesson/models/roleplay_scenario.dart';
import '../../daily_lesson/providers/daily_lesson_provider.dart';
import '../models/chat_message.dart';

final roleplayControllerProvider = ChangeNotifierProvider<RoleplayController>((
  ref,
) {
  return RoleplayController(ref);
});

class RoleplayController extends ChangeNotifier {
  RoleplayController(this._ref);

  final Ref _ref;
  final _uuid = const Uuid();

  RoleplayScenario? scenario;
  List<ChatMessage> messages = const [];
  RoleplayReply? summary;
  bool isStarted = false;
  bool isLoading = false;
  String? errorMessage;

  int get userTurnCount =>
      messages.where((message) => message.role == 'user').length;

  RoleplayScenario get currentScenario {
    final lesson = _ref.read(dailyLessonControllerProvider).currentLesson;
    return lesson?.roleplayScenario ??
        MockAiContentService.mockLesson(date: _today()).roleplayScenario;
  }

  Future<void> start() async {
    scenario = currentScenario;
    summary = null;
    errorMessage = null;
    isStarted = true;
    messages = [
      ChatMessage(
        id: _uuid.v4(),
        role: 'assistant',
        text: scenario!.openingMessage,
        createdAt: DateTime.now(),
      ),
    ];
    notifyListeners();
    unawaited(_speakWithoutBlocking(scenario!.openingMessage));
  }

  Future<void> reset() async {
    await _ref.read(ttsServiceProvider).stop();
    scenario = null;
    messages = const [];
    summary = null;
    isStarted = false;
    errorMessage = null;
    notifyListeners();
  }

  Future<void> sendUserText(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || isLoading) {
      return;
    }
    scenario ??= currentScenario;
    isStarted = true;
    errorMessage = null;
    isLoading = true;
    messages = [
      ...messages,
      ChatMessage(
        id: _uuid.v4(),
        role: 'user',
        text: trimmed,
        createdAt: DateTime.now(),
      ),
    ];
    notifyListeners();

    try {
      final service = await _ref.read(aiContentServiceProvider.future);
      final reply = await service.generateRoleplayReply(
        scenario: scenario!,
        messages: messages,
        userTurnCount: userTurnCount,
      );
      summary = reply.isFinished || userTurnCount >= 5 ? reply : null;
      messages = [
        ...messages,
        ChatMessage(
          id: _uuid.v4(),
          role: 'assistant',
          text: reply.reply,
          createdAt: DateTime.now(),
        ),
      ];
      unawaited(_speakWithoutBlocking(reply.reply));
    } catch (_) {
      errorMessage =
          'Không gửi được câu trả lời. Hãy thử lại hoặc dùng dữ liệu mẫu.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _speakWithoutBlocking(String text) async {
    try {
      await _ref.read(ttsServiceProvider).speak(text);
    } catch (_) {
      // Voice playback should not block or fail the roleplay conversation.
    }
  }

  String _today() => DateFormat('yyyy-MM-dd').format(DateTime.now());
}
