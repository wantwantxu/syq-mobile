import 'package:flutter/material.dart';
import '../app_state.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;
    final rain = app.data.rainFor(app.regionFilter);
    final water = app.data.waterFor(app.regionFilter);
    final res = app.data.resFor(app.regionFilter);
    final warnings = app.data.warningFor(app.regionFilter);

    final abnormal = rain.where((r) => r.status != '正常').length;
    final exceedRivers = water.where((w) => w.status == '超警' || w.status == '超保证').length;
    final exceedRes = res.where((r) => r.status == '超汛限').length;
    final maxRain = rain.isEmpty ? null : (rain.toList()..sort((a, b) => b.r24.compareTo(a.r24))).first;
    final maxWater = water.isEmpty ? null : (water.toList()..sort((a, b) => b.level.compareTo(a.level))).first;

    final sortedRain = rain.toList()..sort((a, b) => DataCenter.rainByPeriod(b, app.homeSort).compareTo(DataCenter.rainByPeriod(a, app.homeSort)));
    final topRain = sortedRain.isEmpty ? null : sortedRain.first;
    final sortedWater = water.toList()
      ..sort((a, b) => (b.status == '超警' ? 1 : 0).compareTo(a.status == '超警' ? 1 : 0));

    final max1 = rain.isEmpty ? 0.0 : rain.map((e) => e.r1).reduce((a, b) => a > b ? a : b);
    final max3 = rain.isEmpty ? 0.0 : rain.map((e) => e.r3).reduce((a, b) => a > b ? a : b);
    final max6 = rain.isEmpty ? 0.0 : rain.map((e) => e.r6).reduce((a, b) => a > b ? a : b);
    final max24 = rain.isEmpty ? 0.0 : rain.map((e) => e.r24).reduce((a, b) => a > b ? a : b);

    final kpis = <Widget>[
      KpiCell(value: '${rain.length}', unit: '处', label: '雨量站总数', color: c.blueWarn, bg: c.blueBg, onTap: () => app.openMonitor('rain')),
      KpiCell(value: '${rain.length - abnormal}', unit: '处', label: '正常站点', color: c.normal, bg: c.normalBg, onTap: () => app.openMonitor('rain')),
      KpiCell(value: '$abnormal', unit: '处', label: '异常/暴雨站', color: abnormal > 0 ? c.orangeWarn : c.textMain, bg: abnormal > 0 ? c.orangeBg : c.sub, onTap: () => app.openMonitor('rain')),
      KpiCell(value: '${warnings.length}', unit: '条', label: '当前预警', color: warnings.isNotEmpty ? c.redWarn : c.normal, bg: warnings.isNotEmpty ? c.redBg : c.normalBg, onTap: () => app.switchTab(2)),
      KpiCell(value: '$exceedRivers', unit: '条', label: '超警河道', color: exceedRivers > 0 ? c.redWarn : c.normal, bg: exceedRivers > 0 ? c.redBg : c.normalBg, onTap: () => app.openMonitor('water')),
      KpiCell(value: '$exceedRes', unit: '座', label: '超汛限水库', color: exceedRes > 0 ? c.redWarn : c.normal, bg: exceedRes > 0 ? c.redBg : c.normalBg, onTap: () => app.openMonitor('reservoir')),
      KpiCell(value: maxRain?.r24.toString() ?? '0', unit: 'mm', label: '最大24h雨量', color: c.orangeWarn, bg: c.orangeBg, onTap: maxRain == null ? null : () => app.openStation(maxRain.code)),
      KpiCell(value: maxWater?.level.toStringAsFixed(2) ?? '--', unit: 'm', label: '最高河道水位', color: c.blueWarn, bg: c.blueBg, onTap: maxWater == null ? null : () => app.openStation(maxWater.code)),
    ];

    final quicks = [
      ('实时监测', Icons.grain_rounded, [const Color(0xFF1677FF), const Color(0xFF0958D9)], () => app.openMonitor('rain')),
      ('历史查询', Icons.show_chart_rounded, [const Color(0xFF0D9488), const Color(0xFF0F766E)], () {
        app.statsSubtab = 1;
        app.switchTab(3);
      }),
      ('视频监控', Icons.videocam_outlined, [const Color(0xFF2563EB), const Color(0xFF1D4ED8)], () => app.openVideo()),
      ('防汛预案', Icons.description_outlined, [const Color(0xFFD97706), const Color(0xFFB45309)], () => app.openPlan()),
    ];

    return RefreshIndicator(
      onRefresh: () async {
        app.refreshAll();
        await Future<void>.delayed(const Duration(milliseconds: 450));
      },
      color: c.primaryLight,
      child: ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        AnimatedIn(
          child: PCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardHeader('防汛态势总览', trailing: Text('更新: ${app.lastUpdate}', style: TextStyle(fontSize: 11, color: c.muted))),
                KpiGrid(cells: kpis),
              ],
            ),
          ),
        ),
        AnimatedIn(
          index: 1,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 11),
            child: Row(
              children: [
                for (var i = 0; i < quicks.length; i++) ...[
                  Expanded(
                    child: GestureDetector(
                      onTap: quicks[i].$4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: c.border),
                          boxShadow: [BoxShadow(color: c.dark ? Colors.black26 : const Color(0x0F0F4C81), blurRadius: 4, offset: const Offset(0, 1))],
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: quicks[i].$3),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(quicks[i].$2, size: 18, color: Colors.white),
                            ),
                            const SizedBox(height: 5),
                            Text(quicks[i].$1, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c.textMain)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (i != quicks.length - 1) const SizedBox(width: 8),
                ],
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
                CardHeader(
                  '实时雨情摘要',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MiniSelect(
                        value: app.homeSort,
                        items: const [Opt('rain1h', '按1h雨量排序'), Opt('rain3h', '按3h雨量排序'), Opt('rain24h', '按24h雨量排序')],
                        onChanged: (v) {
                          app.homeSort = v;
                          app.notify();
                        },
                        fontSize: 10.5,
                      ),
                      const SizedBox(width: 8),
                      LinkText('全部 ▸', onTap: () => app.openMonitor('rain')),
                    ],
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < 4; i++) ...[
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                          decoration: BoxDecoration(
                            color: c.blueBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: c.primaryLight.withValues(alpha: 0.16)),
                          ),
                          child: Column(
                            children: [
                              Text([max1, max3, max6, max24][i].toStringAsFixed([max1, max3, max6, max24][i] % 1 == 0 ? 0 : 1),
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: c.primaryLight)),
                              Text('${[1, 3, 6, 24][i]}h最大(mm)', style: TextStyle(fontSize: 10.5, color: c.textSub)),
                            ],
                          ),
                        ),
                      ),
                      if (i != 3) const SizedBox(width: 6),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(color: c.sub, borderRadius: BorderRadius.circular(8)),
                  child: topRain == null
                      ? Text('当前区域暂无降雨记录', style: TextStyle(fontSize: 11.5, color: c.textSub))
                      : Row(
                          children: [
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  style: TextStyle(fontSize: 11.5, color: c.textMain),
                                  children: [
                                    const TextSpan(text: '最大雨量站：'),
                                    TextSpan(text: topRain.name, style: TextStyle(color: c.primaryLight, fontWeight: FontWeight.w700)),
                                    TextSpan(text: ' (${DataCenter.rainByPeriod(topRain, app.homeSort)}mm)'),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text.rich(
                                TextSpan(
                                  style: TextStyle(fontSize: 11.5, color: c.textMain),
                                  children: [
                                    const TextSpan(text: '强降雨中心：'),
                                    TextSpan(text: '${topRain.area}${topRain.county}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                ),
                for (var i = 0; i < sortedRain.take(4).length; i++)
                  _rainRow(context, app, c, sortedRain[i], i),
              ],
            ),
          ),
        ),
        AnimatedIn(
          index: 3,
          child: PCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardHeader('重点河道水情', trailing: LinkText('水情/水库 ▸', onTap: () => app.openMonitor('water'))),
                if (sortedWater.isEmpty) const EmptyHint('当前筛选区域暂无河道水文站'),
                for (var i = 0; i < sortedWater.take(4).length; i++) ...[
                  if (i > 0) DividerLine(),
                  _waterRow(context, app, sortedWater[i]),
                ],
              ],
            ),
          ),
        ),
        AnimatedIn(
          index: 4,
          child: PCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardHeader('最新预警信息', trailing: LinkText('预警中心 ▸', onTap: () => app.switchTab(2))),
                if (warnings.isEmpty) const EmptyHint('当前区域暂无生效预警'),
                for (var i = 0; i < warnings.take(3).length; i++) ...[
                  if (i > 0) DividerLine(),
                  _warningRow(context, app, c, warnings[i]),
                ],
              ],
            ),
          ),
        ),
        AnimatedIn(
          index: 5,
          child: PCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardHeader('我的关注站点', trailing: LinkText('+ 添加关注', onTap: () => app.openMonitor('rain'))),
                if (app.favoriteItems.isEmpty) const EmptyHint('暂未关注测站，点击右上角添加'),
                for (var i = 0; i < app.favoriteItems.length; i++) ...[
                  if (i > 0) DividerLine(),
                  _favRow(context, app, c, app.favoriteItems[i]),
                ],
              ],
            ),
          ),
        ),
      ],
      ),
    );
  }

  Widget _rainRow(BuildContext context, AppState app, Pal c, Rain r, int i) {
    final v = DataCenter.rainByPeriod(r, app.homeSort);
    return GestureDetector(
      onTap: () => app.openStation(r.code),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(color: i < 2 ? c.redBg : c.sub, borderRadius: BorderRadius.circular(4)),
              alignment: Alignment.center,
              child: Text('${i + 1}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: i < 2 ? c.redWarn : c.textSub)),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: TextStyle(fontSize: 12.5, color: c.textMain),
                  children: [
                    TextSpan(text: r.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    TextSpan(text: '  ${r.area}', style: TextStyle(fontSize: 10.5, color: c.muted)),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${v.toStringAsFixed(v % 1 == 0 ? 0 : 1)} mm',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: v >= 50 ? c.redWarn : c.primaryLight)),
                Text('24h累计 ${r.r24}mm', style: TextStyle(fontSize: 10, color: c.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _waterRow(BuildContext context, AppState app, Water w) {
    final c = app.c;
    return GestureDetector(
      onTap: () => app.openStation(w.code),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: TextStyle(fontSize: 13, color: c.textMain),
                      children: [
                        TextSpan(text: '${w.river} · ${w.name}', style: const TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(text: '  ${w.area}', style: TextStyle(fontSize: 10.5, color: c.muted)),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Tag.status(c, w.status),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: TextStyle(fontSize: 12, color: c.textMain),
                      children: [
                        const TextSpan(text: '当前水位：'),
                        TextSpan(
                          text: '${w.level.toStringAsFixed(2)}m',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: w.status == '超警' ? c.redWarn : c.primaryLight),
                        ),
                        TextSpan(text: ' (${w.trend} ${w.rate})', style: TextStyle(fontSize: 10.5, color: c.textSub)),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    style: TextStyle(fontSize: 11.5, color: c.textSub),
                    children: [
                      const TextSpan(text: '流量 '),
                      TextSpan(text: '${w.flow}', style: TextStyle(color: c.textMain, fontWeight: FontWeight.w700)),
                      const TextSpan(text: ' m³/s'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text('警戒 ${w.warn.toStringAsFixed(2)}m / 保证 ${w.guarantee.toStringAsFixed(2)}m',
                      style: TextStyle(fontSize: 10.5, color: c.muted)),
                ),
                if (w.exceed > 0)
                  Text('超警 +${w.exceed.toStringAsFixed(2)}m (持续${w.exceedHours})',
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: c.redWarn))
                else
                  Text('更新 ${w.time}', style: TextStyle(fontSize: 10.5, color: c.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _warningRow(BuildContext context, AppState app, Pal c, Map<String, dynamic> w) {
    final time = (w['time'] as String).substring(11);
    return GestureDetector(
      onTap: () => app.openWarning(w['id']),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Tag('${w['level']}预警', fg: c.levelColor(w['level']), bg: c.levelBg(w['level'])),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(w['title'], style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.textMain), maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 4),
                Text(time, style: TextStyle(fontSize: 10.5, color: c.muted)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text('${w['area']} · ${w['type']}', style: TextStyle(fontSize: 11, color: c.textSub), maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                Text(w['publisher'], style: TextStyle(fontSize: 10.5, color: c.textSub), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _favRow(BuildContext context, AppState app, Pal c, String code) {
    String name = '';
    String sub = '';
    String val = '';
    String status = '';
    final r = app.data.rains.where((x) => x.code == code).firstOrNull;
    if (r != null) {
      name = r.name;
      sub = '${r.area} · 雨量站';
      val = '1h: ${r.r1}mm / 24h: ${r.r24}mm';
      status = r.status;
    } else {
      final w = app.data.waters.where((x) => x.code == code).firstOrNull;
      if (w != null) {
        name = '${w.river}·${w.name}';
        sub = '${w.area} · 水文站';
        val = '水位 ${w.level.toStringAsFixed(2)}m (${w.trend})';
        status = w.status;
      } else {
        final res = app.data.reservoirs.where((x) => x.code == code).firstOrNull;
        if (res != null) {
          name = res.name;
          sub = '${res.area} · 水库';
          val = '库水位 ${res.level.toStringAsFixed(2)}m (汛限${res.floodLimit})';
          status = res.status;
        }
      }
    }
    if (name.isEmpty) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () => app.openStation(code),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('★ $name', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.textMain), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(sub, style: TextStyle(fontSize: 10.5, color: c.muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(val, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.textMain)),
                const SizedBox(height: 2),
                Tag.status(c, status, size: 10),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
