import 'package:fluent_loop_ai/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('FluentLoop AI launches into Today screen', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ProviderScope(child: FluentLoopApp()));
    await tester.pumpAndSettle();

    expect(find.text('Hôm nay học gì?'), findsOneWidget);
    expect(find.text('Tạo bài học hôm nay'), findsOneWidget);
  });
}
