import 'package:flutter/material.dart';
import '../app_state.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  static const _items = [
    ('首页', Icons.home_outlined, Icons.home_rounded),
    ('地图', Icons.map_outlined, Icons.map_rounded),
    ('预警', Icons.warning_amber_rounded, Icons.warning_rounded),
    ('统计', Icons.bar_chart_outlined, Icons.bar_chart_rounded),
    ('我的', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.border)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => app.switchTab(i),
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        if (app.tab == i)
                          Container(
                            width: 24,
                            height: 2.5,
                            decoration: BoxDecoration(
                              color: c.primaryLight,
                              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(3), bottomRight: Radius.circular(3)),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TweenAnimationBuilder<double>(
                                key: ValueKey('nav-${app.tab == i}-$i'),
                                tween: Tween(begin: app.tab == i ? 0.82 : 1.0, end: 1.0),
                                duration: const Duration(milliseconds: 320),
                                curve: Curves.easeOutBack,
                                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                                child: Icon(
                                  app.tab == i ? _items[i].$3 : _items[i].$2,
                                  size: 21,
                                  color: app.tab == i ? c.primaryLight : c.muted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _items[i].$1,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: app.tab == i ? FontWeight.w700 : FontWeight.w500,
                                  color: app.tab == i ? c.primaryLight : c.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
