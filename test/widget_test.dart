import 'package:flutter_test/flutter_test.dart';

import 'package:screen_ruler/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ScreenRulerApp());
    // 应用能启动，包含 Scaffold
    expect(find.byType(ScreenRulerApp), findsOneWidget);
  });
}
