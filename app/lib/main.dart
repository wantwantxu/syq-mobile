import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_state.dart';
import 'theme.dart';
import 'pages/home_page.dart';
import 'pages/map_page.dart';
import 'pages/warning_page.dart';
import 'pages/stats_page.dart';
import 'pages/mine_page.dart';
import 'subpages/monitor_subpage.dart';
import 'subpages/station_subpage.dart';
import 'subpages/warning_detail_subpage.dart';
import 'subpages/video_subpage.dart';
import 'subpages/plan_subpage.dart';
import 'widgets/app_modal.dart';
import 'widgets/bottom_nav.dart';
import 'widgets/header.dart';
import 'widgets/alarm_board.dart';
import 'widgets/subpage_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SyqApp());
}

class SyqApp extends StatelessWidget {
  const SyqApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.i,
      builder: (context, _) {
        final app = AppState.i;
        return MaterialApp(
          title: '防汛水雨情监测',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(app.c),
          home: AppShell(),
        );
      },
    );
  }
}

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;
    final hideChrome = app.tab == 1 && app.mapFullscreen;
    final mq = MediaQuery.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: hideChrome ? c.page : c.card,
        systemNavigationBarIconBrightness: c.dark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: c.page,
        body: Stack(
          children: [
            Column(
              children: [
                if (!hideChrome) AppHeader(),
                if (!hideChrome) _MockBanner(),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: hideChrome ? mq.padding.top : 0,
                      bottom: hideChrome ? mq.padding.bottom : 0,
                    ),
                    child: IndexedStack(
                      index: app.tab,
                      children: [
                        HomePage(),
                        MapPage(),
                        WarningPage(),
                        StatsPage(),
                        MinePage(),
                      ],
                    ),
                  ),
                ),
                if (!hideChrome) BottomNavBar(),
              ],
            ),
            if (app.showMonitor) Positioned.fill(child: SubpageTransition(child: MonitorSubpage())),
            if (app.showStation) Positioned.fill(child: SubpageTransition(child: StationSubpage())),
            if (app.showWarningDetail) Positioned.fill(child: SubpageTransition(child: WarningDetailSubpage())),
            if (app.showVideo) Positioned.fill(child: SubpageTransition(child: VideoSubpage())),
            if (app.showPlan) Positioned.fill(child: SubpageTransition(child: PlanSubpage())),
            if (app.showModal) AppModalOverlay(),
            if (app.alarmBoard) Positioned.fill(child: AlarmBoard()),
            _ToastHost(),
          ],
        ),
      ),
    );
  }
}

class _MockBanner extends StatelessWidget {
  const _MockBanner();

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: c.dark ? const Color(0x26D97706) : const Color(0xFFFFF7E6),
        border: Border(bottom: BorderSide(color: c.yellowWarn.withValues(alpha: 0.28))),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, size: 12, color: c.yellowWarn),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              '当前为【演示模拟数据】（API 适配层已就绪），非实时生产水情',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, color: c.yellowWarn),
            ),
          ),
          GestureDetector(
            onTap: () => app.openModal('api'),
            child: Text('接口配置',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: c.primaryLight, decoration: TextDecoration.underline)),
          ),
        ],
      ),
    );
  }
}

class _ToastHost extends StatelessWidget {
  const _ToastHost();

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    return Positioned(
      left: 24,
      right: 24,
      bottom: 96,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: app.toastVisible ? 1 : 0,
          duration: const Duration(milliseconds: 220),
          child: AnimatedSlide(
            offset: app.toastVisible ? Offset.zero : const Offset(0, 0.25),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xE60F172A),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 4))],
                ),
                child: Text(
                  app.toastMsg,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11.5, color: Colors.white, height: 1.4),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
