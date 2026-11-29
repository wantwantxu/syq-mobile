import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:syq_flutter/app_state.dart';
import 'package:syq_flutter/main.dart';

void main() {
  testWidgets('Phone-size smoke walkthrough of all tabs and overlays', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SyqApp());
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('防汛水雨情监测'), findsOneWidget);
    expect(tester.takeException(), isNull);

    Future<void> settle() async {
      await tester.pump(const Duration(milliseconds: 400));
    }

    // Switch through all bottom tabs.
    for (final label in ['地图', '预警', '统计', '我的', '首页']) {
      await tester.tap(find.text(label).last);
      await settle();
    }

    // Stats subtabs.
    await tester.tap(find.text('统计').last);
    await settle();
    await tester.tap(find.text('历史查询'));
    await settle();
    await tester.tap(find.text('切换数据表'));
    await settle();
    await tester.tap(find.text('综合研判'));
    await settle();
    await tester.tap(find.text('时段统计'));
    await settle();

    // Warning tab: alarm status overview, alarm detail modal, then the processing list.
    await tester.tap(find.text('预警').last);
    await settle();
    expect(find.text('报警状态总览'), findsOneWidget);
    expect(find.text('全域报警状态数量监控'), findsOneWidget);
    await tester.tap(find.text('1小时雨量报警'));
    await settle();
    expect(find.text('平江长寿雨量站'), findsWidgets);
    expect(find.text('地图定位'), findsWidgets);
    await tester.tap(find.text('关闭'));
    await settle();
    await tester.tap(find.text('预警处置列表'));
    await settle();
    await tester.tap(find.text('汨罗江平江站洪水红色预警'));
    await settle();
    expect(find.text('预警研判依据'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).last);
    await settle();

    // Monitor list + a station detail.
    await tester.tap(find.text('首页').last);
    await settle();
    await tester.tap(find.text('实时监测'));
    await settle();
    expect(find.text('实时水雨情监测列表'), findsOneWidget);
    await tester.tap(find.textContaining('平江长寿雨量站').last);
    await settle();
    expect(find.textContaining('近 24 小时降雨量过程线'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).last);
    await settle();
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).last);
    await settle();

    // Video subpage with fullscreen toggle.
    await tester.tap(find.text('视频监控'));
    await settle();
    await tester.tap(find.text('全屏切换'));
    await settle();
    await tester.tap(find.text('退出全屏').last);
    await settle();
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).last);
    await settle();

    // Plan subpage list + detail.
    await tester.tap(find.text('防汛预案'));
    await settle();
    await tester.tap(find.text('省级水文监测与防汛抗旱总体应急预案'));
    await settle();
    expect(find.text('标准化应急响应流程图'), findsOneWidget);
    await tester.tap(find.text('← 返回全部预案列表'));
    await settle();
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).last);
    await settle();

    // Region modal.
    await tester.tap(find.textContaining('全省 · 湘资沅澧四水流域').first);
    await settle();
    expect(find.text('选择行政区域 / 流域监测范围'), findsOneWidget);
    await tester.tap(find.text('关闭'));
    await settle();

    // Dark mode toggle from Mine tab.
    await tester.tap(find.text('我的').last);
    await settle();
    final switches = find.byType(Switch);
    await tester.tap(switches.at(1));
    await settle();
    expect(AppState.i.dark, isTrue);
    await tester.tap(switches.at(1));
    await settle();

    // Cleanup timers.
    AppState.i.setAutoRefresh(0);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });
}
