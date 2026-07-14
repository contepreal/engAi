import 'package:fluent_loop_ai/app/app.dart';
import 'package:fluent_loop_ai/core/services/tts_service.dart';
import 'package:fluent_loop_ai/features/daily_lesson/providers/daily_lesson_provider.dart';
import 'package:fluent_loop_ai/features/daily_lesson/widgets/speak_loop_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('FluentLoop AI launches into Today screen', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ProviderScope(child: FluentLoopApp()));
    await tester.pumpAndSettle();

    expect(find.text('Daily Mission'), findsOneWidget);
    expect(find.text('Tiếp tục học'), findsOneWidget);
    expect(find.text('Tạo bài học hôm nay'), findsOneWidget);
  });

  testWidgets('asks before replacing unfinished vocabulary', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ProviderScope(child: FluentLoopApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tạo bài học hôm nay'));
    await tester.pumpAndSettle();

    expect(find.text('Reset từ vựng hôm nay?'), findsOneWidget);
    expect(find.textContaining('5 từ chưa đánh dấu đã học'), findsOneWidget);
    expect(find.text('Giữ bài hiện tại'), findsOneWidget);
    expect(find.text('Reset và tạo bài mới'), findsOneWidget);

    await tester.tap(find.text('Giữ bài hiện tại'));
    await tester.pumpAndSettle();

    expect(find.text('Reset từ vựng hôm nay?'), findsNothing);
    expect(find.text('Đang tạo bài học mới bằng AI'), findsNothing);
    expect(find.text('5/5 từ đã xong'), findsNothing);
  });

  testWidgets('speak loop offers a 15-repeat listening action', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final ttsService = _FakeTtsService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [ttsServiceProvider.overrideWithValue(ttsService)],
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SpeakLoopWidget(
                speakLoop: [
                  'deadline',
                  'tight deadline',
                  'meet a deadline',
                  'The deadline is tight.',
                  'Can we extend the deadline?',
                  'We need more time.',
                  'This deadline may be difficult to meet.',
                  'We may need additional support.',
                  'Can we revisit the delivery timeline?',
                  'Could we discuss the deadline with the client?',
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lặp 15 lần'), findsOneWidget);

    await tester.tap(find.text('Lặp 15 lần'));
    await tester.pump();

    expect(find.text('Dừng 1/15'), findsOneWidget);
    expect(ttsService.spokenTexts, ['deadline']);

    await tester.tap(find.text('Dừng 1/15'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Lặp 15 lần'), findsOneWidget);
    expect(ttsService.spokenTexts, hasLength(1));
  });
}

class _FakeTtsService extends TtsService {
  final List<String> spokenTexts = [];

  @override
  Future<void> speakAndWait(String text) async {
    spokenTexts.add(text);
  }

  @override
  Future<void> stop() async {}
}
