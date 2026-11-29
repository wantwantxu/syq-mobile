import 'package:flutter/material.dart';
import '../app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class MinePage extends StatefulWidget {
  const MinePage({super.key});

  @override
  State<MinePage> createState() => _MinePageState();
}

class _MinePageState extends State<MinePage> {
  bool _alertOn = true;

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        AnimatedIn(
          child: Container(
            padding: const EdgeInsets.all(13),
            margin: const EdgeInsets.only(bottom: 11),
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0F4C81), Color(0xFF1677FF)]),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: const Color(0xFF0F4C81).withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: const Text('陈', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('陈建国', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(4)),
                            child: const Text('防汛值班长', style: TextStyle(fontSize: 9.5, color: Colors.white)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text('省水文水资源勘测中心 · 汛情值班室', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.88))),
                      const SizedBox(height: 2),
                      Text('值班班次：主汛期 A 班 (08:00 - 20:00)', style: TextStyle(fontSize: 10.5, color: Colors.white.withValues(alpha: 0.78))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedIn(
          index: 1,
          child: PCard(
            child: Column(
              children: [
                const CardHeader('关注站点与流域管理'),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => app.openMonitor('rain'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(child: Text('已关注重点监测站点', style: TextStyle(fontSize: 12.5, color: c.textMain))),
                        Text('${app.favorites.length} 个测站 ▸', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.primaryLight)),
                      ],
                    ),
                  ),
                ),
                DividerLine(),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => app.openModal('region'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(child: Text('默认关注流域范围', style: TextStyle(fontSize: 12.5, color: c.textMain))),
                        Flexible(
                          child: Text('${app.regionLabel} ▸',
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: c.textSub)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedIn(
          index: 2,
          child: PCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CardHeader('值班提醒与系统参数'),
                _switchRow(c, '超警/暴雨红色预警强提醒', '接收河道超警、水库超汛限即时推送', _alertOn, (v) {
                  setState(() => _alertOn = v);
                  app.toast('预警订阅设置已保存');
                }),
                DividerLine(),
                _switchRow(c, '夜间值班深色护眼模式', '降低夜间防汛值班屏幕眩光', app.dark, (v) {
                  app.dark = v;
                  app.notify();
                }),
                DividerLine(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      Expanded(child: Text('数据自动刷新周期', style: TextStyle(fontSize: 12.5, color: c.textMain))),
                      MiniSelect(
                        value: '${app.autoRefresh}',
                        items: const [Opt('0', '手动刷新'), Opt('30', '每 30 秒'), Opt('60', '每 1 分钟'), Opt('300', '每 5 分钟')],
                        onChanged: (v) => app.setAutoRefresh(int.parse(v)),
                        fontSize: 11,
                      ),
                    ],
                  ),
                ),
                DividerLine(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      Expanded(child: Text('地图默认专题图层', style: TextStyle(fontSize: 12.5, color: c.textMain))),
                      MiniSelect(
                        value: 'isoline',
                        items: const [Opt('isoline', '降雨等值面 + 全部测站'), Opt('warning', '仅预警/超警站点'), Opt('reservoir', '重点水库与河道水系')],
                        onChanged: (v) {
                          final label = v == 'isoline'
                              ? '降雨等值面 + 全部测站'
                              : v == 'warning'
                                  ? '仅预警/超警站点'
                                  : '重点水库与河道水系';
                          app.toast('默认图层已更新为：$label');
                        },
                        fontSize: 10.5,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedIn(
          index: 3,
          child: PCard(
            child: Column(
              children: [
                const CardHeader('数据接口与系统声明'),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => app.openModal('api'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(child: Text('SpringBoot 后端 API 适配层配置', style: TextStyle(fontSize: 12.5, color: c.textMain))),
                        Tag('MOCK 演示模式', fg: c.blueWarn, bg: c.blueBg, size: 10),
                        Icon(Icons.chevron_right_rounded, size: 16, color: c.muted),
                      ],
                    ),
                  ),
                ),
                DividerLine(),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => app.openModal('about'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(child: Text('关于系统与业务规范参考声明', style: TextStyle(fontSize: 12.5, color: c.textMain))),
                        Text('v2.4.1', style: TextStyle(fontSize: 11.5, color: c.textSub)),
                        Icon(Icons.chevron_right_rounded, size: 16, color: c.muted),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _switchRow(Pal c, String title, String sub, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.textMain)),
                Text(sub, style: TextStyle(fontSize: 10.5, color: c.muted)),
              ],
            ),
          ),
          Transform.scale(scale: 0.8, child: Switch(value: value, onChanged: onChanged)),
        ],
      ),
    );
  }
}
