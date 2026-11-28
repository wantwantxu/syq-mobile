import 'package:flutter/material.dart';
import '../app_state.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  final _inspect = ValueNotifier<String>('点击图表查看时刻数值');

  @override
  void dispose() {
    _inspect.dispose();
    super.dispose();
  }

  List<Opt> _options(String type) {
    final d = DataCenter.i;
    if (type == 'rain') return d.rains.map((s) => Opt(s.code, '${s.name} (${s.area})')).toList();
    if (type == 'waterLevel' || type == 'waterFlow') return d.waters.map((s) => Opt(s.code, '${s.river}·${s.name}')).toList();
    return d.reservoirs.map((s) => Opt(s.code, '${s.name} (${s.area})')).toList();
  }

  String _unit(String type) => type == 'rain' ? 'mm' : type.contains('Level') ? 'm' : 'm³/s';

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;

    if (app.pendingHistCode != null) {
      final code = app.pendingHistCode!;
      final opts = _options(app.histType);
      if (opts.any((o) => o.value == code)) {
        app.histStation = code;
      }
      app.pendingHistCode = null;
      app.pendingHistKind = null;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        AnimatedIn(
          child: PCard(
            padding: const EdgeInsets.all(8),
            child: SegTabs(
              labels: const ['时段统计', '历史查询', '综合研判'],
              index: app.statsSubtab,
              onChanged: (i) {
                app.statsSubtab = i;
                app.notify();
              },
            ),
          ),
        ),
        if (app.statsSubtab == 0) ..._period(app, c),
        if (app.statsSubtab == 1) ..._history(app, c),
        if (app.statsSubtab == 2) ..._analysis(app, c),
      ],
    );
  }

  // ---------------- period ----------------
  List<Widget> _period(AppState app, Pal c) {
    final h = app.periodHours == -1 ? 36 : app.periodHours;
    final domains = ['rain', 'water', 'reservoir'];
    final domainLabels = ['雨量时段统计', '水情时段统计', '水库统计'];
    final hourChips = [1, 3, 6, 12, 24, 48, 72];
    final domain = app.periodDomain;

    final cards = <Widget>[
      AnimatedIn(
        index: 1,
        child: PCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CardHeader('统计业务对象与时段'),
              SegTabs(
                labels: domainLabels,
                index: domains.indexOf(domain),
                onChanged: (i) {
                  app.periodDomain = domains[i];
                  app.notify();
                },
              ),
              const SizedBox(height: 8),
              ChipRow(
                labels: [...hourChips.map((e) => '$e小时'), '自定义'],
                selected: app.periodHours == -1 ? '自定义' : '${app.periodHours}小时',
                padding: const EdgeInsets.only(bottom: 2),
                onTap: (label) {
                  app.periodHours = label == '自定义' ? -1 : int.parse(label.replaceAll('小时', ''));
                  app.notify();
                },
              ),
              if (app.periodHours == -1)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                          decoration: BoxDecoration(color: c.sub, borderRadius: BorderRadius.circular(7), border: Border.all(color: c.border)),
                          child: Text('2026-11-27 06:00 至 2026-11-28 18:00', style: TextStyle(fontSize: 10.5, color: c.textSub)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      PrimaryBtn('计算', height: 30, expand: false, onTap: () => app.toast('已按自定义时段重新统计（演示）')),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    ];

    if (domain == 'rain') {
      final rains = app.data.rainFor(app.regionFilter);
      final scale = h <= 1 ? 0.22 : h <= 3 ? 0.45 : h <= 6 ? 0.68 : h <= 12 ? 0.85 : h <= 24 ? 1.0 : h <= 48 ? 1.25 : 1.42;
      final computed = rains.map((r) => (r.name, r.area, double.parse((r.r24 * scale).toStringAsFixed(1)))).toList()
        ..sort((a, b) => b.$3.compareTo(a.$3));
      final avg = computed.isEmpty ? 0.0 : computed.fold<double>(0, (s, x) => s + x.$3) / computed.length;
      final maxSt = computed.isEmpty ? ('-', '-', 0.0) : computed.first;
      final heavy = computed.where((x) => x.$3 >= 50).length;
      final torrential = computed.where((x) => x.$3 >= 100).length;
      final bars = computed.take(7).map((x) => BarDatum(x.$1.replaceAll('雨量站', '').replaceAll('站', ''), x.$3)).toList();
      cards.add(AnimatedIn(
        index: 2,
        child: PCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardHeader('近 $h 小时区域雨量统计指标'),
              KpiGrid(cells: [
                KpiCell(value: avg.toStringAsFixed(1), unit: 'mm', label: '面平均雨量', color: c.blueWarn, bg: c.blueBg),
                KpiCell(value: maxSt.$3.toString(), unit: 'mm', label: '最大点雨量', color: c.redWarn, bg: c.redBg),
                KpiCell(value: '$heavy', unit: '站', label: '≥50mm暴雨站', color: c.orangeWarn, bg: c.orangeBg),
                KpiCell(value: '$torrential', unit: '站', label: '≥100mm大暴雨', color: c.redWarn, bg: c.redBg),
              ]),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  style: TextStyle(fontSize: 11.5, color: c.textSub),
                  children: [
                    const TextSpan(text: '最大降雨站点：'),
                    TextSpan(text: maxSt.$1, style: TextStyle(fontWeight: FontWeight.w700, color: c.textMain)),
                    TextSpan(text: '（${maxSt.$3} mm）'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ));
      cards.add(AnimatedIn(
        index: 3,
        child: PCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CardHeader('雨量站时段降雨排名柱状图 (mm)'),
              SysBarChart(items: bars, color: c.primaryLight),
            ],
          ),
        ),
      ));
    } else if (domain == 'water') {
      final waters = app.data.waterFor(app.regionFilter);
      final topW = waters.isNotEmpty ? waters.first : app.data.waters.first;
      final hist = app.data.history('waterLevel', topW.code, 1);
      cards.add(AnimatedIn(
        index: 2,
        child: PCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardHeader('重点断面水情时段特征统计（${topW.name}）'),
              KpiGrid(cells: [
                KpiCell(value: topW.level.toStringAsFixed(2), unit: 'm', label: '时段最高水位', color: c.redWarn, bg: c.redBg),
                KpiCell(value: (topW.level - 1.95).toStringAsFixed(2), unit: 'm', label: '时段最低水位', color: c.blueWarn, bg: c.blueBg),
                KpiCell(value: '${topW.flow}', unit: 'm³/s', label: '洪峰流量', color: c.orangeWarn, bg: c.orangeBg),
                KpiCell(value: topW.exceedHours, unit: '', label: '超警持续时长', color: c.redWarn, bg: c.redBg),
              ]),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  style: TextStyle(fontSize: 11.5, color: c.textSub),
                  children: [
                    const TextSpan(text: '洪峰出现时间：今日 18:10 · 当前上涨速率：'),
                    TextSpan(text: topW.rate, style: TextStyle(fontWeight: FontWeight.w700, color: c.textMain)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ));
      cards.add(AnimatedIn(
        index: 3,
        child: PCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CardHeader('水位过程与警戒水位对比线'),
              LayoutBuilder(builder: (context, cons) {
                return SysLineChart(series: hist.series, color: const Color(0xFF0F4C81), warnLine: hist.warnVal, unit: 'm');
              }),
            ],
          ),
        ),
      ));
    } else {
      final list = app.data.resFor(app.regionFilter);
      final storage = list.fold<double>(0, (s, r) => s + r.storage);
      final over = list.where((r) => r.status == '超汛限').length;
      cards.add(AnimatedIn(
        index: 2,
        child: PCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CardHeader('大中型水库蓄水与汛限占用统计'),
              KpiGrid(cells: [
                KpiCell(value: '${list.length}', unit: '座', label: '监测水库数', color: c.blueWarn, bg: c.blueBg),
                KpiCell(value: storage.toStringAsFixed(2), unit: '亿m³', label: '当前总蓄水量', color: c.normal, bg: c.normalBg),
                KpiCell(value: '$over', unit: '座', label: '超汛限水库', color: c.redWarn, bg: c.redBg),
                KpiCell(value: '78.4', unit: '%', label: '防洪库容占用', color: c.orangeWarn, bg: c.orangeBg),
              ]),
            ],
          ),
        ),
      ));
      cards.add(AnimatedIn(
        index: 3,
        child: PCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CardHeader('水库入库 / 出库流量对比 (m³/s)'),
              _resTable(app, c, list),
            ],
          ),
        ),
      ));
    }
    return cards;
  }

  Widget _resTable(AppState app, Pal c, List<Res> list) {
    final headerStyle = TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: c.textSub);
    Widget cell(String text, {double width = 44, Color? color, FontWeight weight = FontWeight.w400, int max = 1}) {
      return SizedBox(
        width: width,
        child: Text(text,
            maxLines: max,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 9.5, color: color ?? c.textMain, fontWeight: weight)),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 5),
            decoration: BoxDecoration(color: c.sub, borderRadius: BorderRadius.circular(5)),
            child: Row(children: [
              cell('水库名称', width: 72, weight: FontWeight.w700),
              cell('库水位', width: 42),
              cell('汛限', width: 40),
              cell('入库', width: 40),
              cell('出库', width: 40),
              cell('状态', width: 52),
            ]),
          ),
          for (final r in list)
            GestureDetector(
              onTap: () => app.openStation(r.code),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 5),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.border, width: 0.6))),
                child: Row(children: [
                  cell(r.name, width: 72, weight: FontWeight.w700),
                  cell(r.level.toStringAsFixed(2), width: 42, color: r.status == '超汛限' ? c.redWarn : c.textMain, weight: FontWeight.w700),
                  cell(r.floodLimit.toStringAsFixed(2), width: 40),
                  cell('${r.inflow}', width: 40),
                  cell('${r.outflow}', width: 40),
                  SizedBox(width: 52, child: Align(alignment: Alignment.centerLeft, child: Tag.status(c, r.status, size: 8.5))),
                ]),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------- history ----------------
  List<Widget> _history(AppState app, Pal c) {
    final opts = _options(app.histType);
    if (!opts.any((o) => o.value == app.histStation)) {
      app.histStation = opts.first.value;
    }
    final days = app.histDays == -1 ? 5 : app.histDays;
    final hist = app.data.history(app.histType, app.histStation, days);
    final unit = _unit(app.histType);
    final valid = hist.series.where((p) => p.value != null).map((p) => p.value!).toList();
    final missingCount = hist.series.where((p) => p.missing).length;
    final maxV = valid.isEmpty ? 0.0 : valid.reduce((a, b) => a > b ? a : b);
    final minV = valid.isEmpty ? 0.0 : valid.reduce((a, b) => a < b ? a : b);
    final avgV = valid.isEmpty ? 0.0 : valid.reduce((a, b) => a + b) / valid.length;
    final sumV = valid.fold<double>(0, (a, b) => a + b);

    return [
      AnimatedIn(
        index: 1,
        child: PCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardHeader('历史水雨情过程查询',
                  trailing: PrimaryBtn(app.histTable ? '切换过程曲线' : '切换数据表', height: 26, expand: false, outline: true, onTap: () {
                    app.histTable = !app.histTable;
                    app.notify();
                  })),
              Row(
                children: [
                  Expanded(
                    child: _FullSelect(
                      value: app.histType,
                      items: const [
                        Opt('rain', '雨量站历史雨量 (mm)'),
                        Opt('waterLevel', '河道水位历史 (m)'),
                        Opt('waterFlow', '河道流量历史 (m³/s)'),
                        Opt('resLevel', '水库水位历史 (m)'),
                        Opt('resInflow', '水库入库流量 (m³/s)'),
                        Opt('resOutflow', '水库出库流量 (m³/s)'),
                      ],
                      onChanged: (v) {
                        app.histType = v;
                        app.histStation = _options(v).first.value;
                        app.notify();
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _FullSelect(
                      value: app.histStation,
                      items: opts,
                      onChanged: (v) {
                        app.histStation = v;
                        app.notify();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              ChipRow(
                labels: const ['最近24小时', '最近3天', '最近7天', '最近30天', '自定义起止'],
                selected: app.histDays == 1
                    ? '最近24小时'
                    : app.histDays == 3
                        ? '最近3天'
                        : app.histDays == 7
                            ? '最近7天'
                            : app.histDays == 30
                                ? '最近30天'
                                : '自定义起止',
                padding: const EdgeInsets.only(bottom: 2),
                onTap: (label) {
                  app.histDays = label == '最近24小时'
                      ? 1
                      : label == '最近3天'
                          ? 3
                          : label == '最近7天'
                              ? 7
                              : label == '最近30天'
                                  ? 30
                                  : -1;
                  app.notify();
                },
              ),
              if (app.histDays == -1)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      Expanded(child: _fakeDate(c)),
                      const Padding(padding: EdgeInsets.symmetric(horizontal: 5), child: Text('至', style: TextStyle(fontSize: 11))),
                      Expanded(child: _fakeDate(c)),
                      const SizedBox(width: 6),
                      PrimaryBtn('查询', height: 28, expand: false, onTap: () => app.toast('已按自定义起止日期查询（演示）')),
                    ],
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
              KpiGrid(cells: [
                KpiCell(value: maxV.toStringAsFixed(app.histType == 'rain' ? 1 : 2), unit: unit, label: '最大值', color: c.redWarn, bg: c.redBg),
                KpiCell(value: minV.toStringAsFixed(app.histType == 'rain' ? 1 : 2), unit: unit, label: '最小值', color: c.blueWarn, bg: c.blueBg),
                KpiCell(value: avgV.toStringAsFixed(2), unit: unit, label: '平均值', color: c.normal, bg: c.normalBg),
                KpiCell(
                  value: app.histType == 'rain' ? sumV.toStringAsFixed(1) : '${valid.length}',
                  unit: app.histType == 'rain' ? 'mm' : '条',
                  label: app.histType == 'rain' ? '时段累计' : '有效记录',
                  color: c.orangeWarn,
                  bg: c.orangeBg,
                ),
              ]),
              if (missingCount > 0)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(color: c.orangeBg, borderRadius: BorderRadius.circular(6)),
                  child: Text('⚠ 缺测提示：该查询时段内存在 $missingCount 个通信缺测时段（已做断点标注，未做虚假插值填充）。',
                      style: TextStyle(fontSize: 10.5, color: c.orangeWarn)),
                ),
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
              CardHeader(
                app.histTable ? '历史整编数据明细表' : '历史时间序列过程曲线（点击看明细）',
                trailing: app.histTable
                    ? null
                    : ValueListenableBuilder<String>(
                        valueListenable: _inspect,
                        builder: (_, v, __) => Text(v, style: TextStyle(fontSize: 9.5, color: c.primaryLight)),
                      ),
              ),
              if (app.histTable)
                Container(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 5),
                          color: c.sub,
                          child: Row(children: [
                            Expanded(child: Text('观测时间', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: c.textSub))),
                            Expanded(child: Text('监测值 ($unit)', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: c.textSub))),
                            Expanded(child: Text('数据质量标识', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: c.textSub))),
                          ]),
                        ),
                        for (final p in hist.series.reversed)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 5),
                            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.border, width: 0.6))),
                            child: Row(
                              children: [
                                Expanded(child: Text(p.time, style: TextStyle(fontSize: 10, color: c.textMain))),
                                Expanded(
                                  child: p.missing
                                      ? Text('缺测 (--)', style: TextStyle(fontSize: 10, color: c.redWarn))
                                      : Text(p.value!.toStringAsFixed(2), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: c.textMain)),
                                ),
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: p.missing
                                        ? Tag('通信缺测', fg: c.orangeWarn, bg: c.orangeBg, size: 8.5)
                                        : Tag('正常遥测', fg: c.normal, bg: c.normalBg, size: 8.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                )
              else
                SysLineChart(
                  series: hist.series,
                  warnLine: hist.warnVal,
                  color: app.histType == 'rain' ? c.primaryLight : const Color(0xFF0D9488),
                  unit: unit,
                  onPointTap: (p) {
                    _inspect.value = '${p.time} → ${p.missing ? '缺测' : '${p.value} $unit'}';
                  },
                ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _fakeDate(Pal c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(color: c.sub, borderRadius: BorderRadius.circular(7), border: Border.all(color: c.border)),
      child: Text('2026-11-27', style: TextStyle(fontSize: 10.5, color: c.textSub)),
    );
  }

  // ---------------- analysis ----------------
  List<Widget> _analysis(AppState app, Pal c) {
    const basinBars = [
      BarDatum('湘江流域', 123.5),
      BarDatum('资水流域', 90.5),
      BarDatum('沅江流域', 87.8),
      BarDatum('澧水流域', 108.5),
    ];
    final curFlood = [69.2, 69.6, 70.1, 70.7, 71.3, 71.86].asMap().entries.map((e) => HistPoint('${13 + e.key}:00', e.value)).toList();
    final histFlood = [69.8, 70.4, 71.1, 71.6, 72.1, 72.35].asMap().entries.map((e) => HistPoint('${13 + e.key}:00', e.value)).toList();
    return [
      AnimatedIn(
        index: 1,
        child: PCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CardHeader('四大流域 24h 平均降雨对比 (mm)'),
              SysBarChart(items: basinBars, color: const Color(0xFF0F4C81), height: 190),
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
              const CardHeader('当前生效预警等级分布'),
              Row(
                children: [
                  SysDonut(slices: [
                    DonutSlice('红色', 2, c.redWarn),
                    DonutSlice('橙色', 2, c.orangeWarn),
                    DonutSlice('黄色', 1, c.yellowWarn),
                    DonutSlice('蓝色', 1, c.blueWarn),
                  ]),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _legendLine(c, '红色预警', '2 条', '（占 33.3%）', c.redWarn, c.redBg),
                        _legendLine(c, '橙色预警', '2 条', '（占 33.3%）', c.orangeWarn, c.orangeBg),
                        _legendLine(c, '黄色预警', '1 条', '（占 16.7%）', c.yellowWarn, c.yellowBg),
                        _legendLine(c, '蓝色预警', '1 条', '（占 16.7%）', c.blueWarn, c.blueBg),
                      ],
                    ),
                  ),
                ],
              ),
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
              const CardHeader('典型洪水过程对比（2026当前 vs 2024典型年）'),
              SysLineChart(series: curFlood, compare: histFlood, warnLine: 70.5, color: c.redWarn, unit: 'm', height: 190),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(width: 12, height: 2.5, color: c.redWarn),
                  const SizedBox(width: 4),
                  Text('2026当前', style: TextStyle(fontSize: 9.5, color: c.textSub)),
                  const SizedBox(width: 12),
                  Container(width: 12, height: 2.5, color: c.muted.withValues(alpha: 0.5)),
                  const SizedBox(width: 4),
                  Text('2024典型年', style: TextStyle(fontSize: 9.5, color: c.textSub)),
                ],
              ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _legendLine(Pal c, String tag, String count, String pct, Color fg, Color bg) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Tag(tag, fg: fg, bg: bg, size: 10),
          const SizedBox(width: 6),
          Text(count, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.textMain)),
          Text(pct, style: TextStyle(fontSize: 9.5, color: c.muted)),
        ],
      ),
    );
  }
}

class _FullSelect extends StatelessWidget {
  final String value;
  final List<Opt> items;
  final ValueChanged<String> onChanged;
  const _FullSelect({required this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    var label = items.isEmpty ? '' : items.first.label;
    for (final o in items) {
      if (o.value == value) label = o.label;
    }
    return PopupMenuButton<String>(
      tooltip: '',
      color: c.card,
      offset: const Offset(0, 34),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: c.border)),
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final o in items)
          PopupMenuItem<String>(
            value: o.value,
            height: 38,
            child: Text(o.label, style: TextStyle(fontSize: 12, color: o.value == value ? c.primaryLight : c.textMain)),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        decoration: BoxDecoration(
          color: c.sub,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, color: c.textMain)),
            ),
            Icon(Icons.arrow_drop_down_rounded, size: 15, color: c.muted),
          ],
        ),
      ),
    );
  }
}
