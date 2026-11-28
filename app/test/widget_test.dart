import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:syq_flutter/app_state.dart';
import 'package:syq_flutter/main.dart';

void main() {
  testWidgets('App shell renders header and bottom nav', (WidgetTester tester) async {
    await tester.pumpWidget(const SyqApp());
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('防汛水雨情监测'), findsOneWidget);
    expect(find.text('首页'), findsWidgets);

    AppState.i.setAutoRefresh(0);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });
}
