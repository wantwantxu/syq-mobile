import 'package:flutter/material.dart';
import '../app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class WarningPage extends StatefulWidget {
  const WarningPage({super.key});

  @override
  State<WarningPage> createState() => _WarningPageState();
}

class _WarningPageState extends State<WarningPage> {
  static const _levels = ['ALL', '红色', '橙色', '黄色', '蓝色'];
  static const _types = ['ALL', '暴雨预警', '雨量预警', '河道水位预警', '河道流量预警', '洪水预报预警', '水库超汛限预警', '山洪风险预警', '工程安全预警', '设备异常预警'];

  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: AppState.i.alarmSearch);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _alarmColor(Pal c, String level) {
    switch (level) {
      case 'red':
        return c.redWarn;
      case 'orange':
        return c.orangeWarn;
      case 'yellow':
        return c.yellowWarn;
      case 'blue':
        return c.blueWarn;
      default:
        return c.muted;
    }
  }

  Color _alarmBg(Pal c, String level) {
    switch (level) {
      case 'red':
        return c.redBg;
      case 'orange':
        return c.orangeBg;
      case 'yellow':
        return c.yellowBg;
      case 'blue':
        return c.blueBg;
      default:
        return c.sub;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        AnimatedIn(
          child: PCard(
            padding: const EdgeInsets.all(8),
            child: SegTabs(
              labels: const ['报警状态总览', '预警处置列表'],
              index: app.warnSubView == 'overview' ? 0 : 1,
              onChanged: (i) {
                app.warnSubView = i == 0 ? 'overview' : 'list';
                app.notify();
              },
            ),
          ),
        ),
        if (app.warnSubView == 'overview') ..._overview(app, c) else ..._list(app, c),
      ],
    );
  }

  List<Widget> _overview(AppState app, Pal c) {
    final groups = app.data.alarmGroupsFor(app.regionFilter);

    var total = 0;
    var high = 0;
    var device = 0;
    var drought = 0;
    var itemCount = 0;
    for (final g in groups) {
      final items = (g['items'] as List).cast<Map<String, dynamic>>();
      itemCount += items.length;
      for (final it in items) {
        final n = it['count'] as int;
        total += n;
        if (it['level'] == 'red' || it['level'] == 'orange') high += n;
        if (g['groupId'] == 'GRP_REPORT_QUALITY' || g['groupId'] == 'GRP_DEVICE_GATE') device += n;
        if (g['groupId'] == 'GRP_LOW_WATER') drought += n;
      }
    }

    final kw = app.alarmSearch.trim().toLowerCase();
    final filtered = <Map<String, dynamic>>[];
    for (final g in groups) {
      final items = (g['items'] as List).cast<Map<String, dynamic>>().where((it) {
        if (kw.isNotEmpty && !(it['name'] as String).toLowerCase().contains(kw)) return false;
        if (app.alarmMode == 'ACTIVE' && it['count'] == 0) return false;
        if (app.alarmMode == 'ZERO' && (it['count'] as int) > 0) return false;
        return true;
      }).toList();
      if (items.isEmpty) continue;
      filtered.add({
        'groupName': g['groupName'],
        'items': items,
        'groupTotal': items.fold<int>(0, (s, x) => s + (x['count'] as int)),
      });
    }

    return [
      AnimatedIn(
        index: 1,
        child: PCard(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text('全域报警状态数量监控', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.textMain))),
                  Text('更新: ${app.lastUpdate} (模拟)', style: TextStyle(fontSize: 10.5, color: c.muted)),
                ],
              ),
              const SizedBox(height: 8),
              KpiGrid(
                columns: 4,
                cells: [
                  KpiCell(value: '$total', unit: '项次', label: '活跃报警总数', color: c.redWarn, bg: c.redBg),
                  KpiCell(value: '$high', unit: '项次', label: '红/橙高危报警', color: c.orangeWarn, bg: c.orangeBg),
                  KpiCell(value: '$device', unit: '项次', label: '报汛/设备异常', color: c.blueWarn, bg: c.blueBg),
                  KpiCell(value: '$drought', unit: '项次', label: '枯水旱情报警', color: c.normal, bg: c.normalBg),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: SearchBox(
                      controller: _searchCtrl,
                      hint: '搜索报警类型（如：四段制、电站、枯水、开度...）',
                      onChanged: (v) {
                        app.alarmSearch = v;
                        app.notify();
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  MiniSelect(
                    value: app.alarmMode,
                    width: 132,
                    fontSize: 10.5,
                    items: [
                      Opt('ALL', '全部指标($itemCount项)'),
                      Opt('ACTIVE', '仅看触发报警'),
                      Opt('ZERO', '仅看正常零报警'),
                    ],
                    onChanged: (v) {
                      app.alarmMode = v;
                      app.notify();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      for (var gi = 0; gi < filtered.length; gi++)
        AnimatedIn(
          index: gi + 2,
          child: PCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        filtered[gi]['groupName'] as String,
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.dark ? const Color(0xFF60A5FA) : c.primary),
                      ),
                    ),
                    Tag(
                      '触发 ${filtered[gi]['groupTotal']} 处',
                      fg: (filtered[gi]['groupTotal'] as int) > 0 ? c.blueWarn : c.textSub,
                      bg: (filtered[gi]['groupTotal'] as int) > 0 ? c.blueBg : c.sub,
                      size: 10,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _AlarmGrid(
                  items: (filtered[gi]['items'] as List).cast<Map<String, dynamic>>(),
                  colorOf: (lvl) => _alarmColor(c, lvl),
                  bgOf: (lvl) => _alarmBg(c, lvl),
                  onTap: (it) => app.openAlarm(it['code'] as String),
                ),
              ],
            ),
          ),
        ),
      if (filtered.isEmpty) PCard(child: EmptyHint('未检索到匹配的报警指标')),
    ];
  }

  List<Widget> _list(AppState app, Pal c) {
    final list = app.data.warningFor(app.regionFilter).where((w) {
      if (app.warnLevel != 'ALL' && w['level'] != app.warnLevel) return false;
      if (app.warnType != 'ALL' && w['type'] != app.warnType) return false;
      return true;
    }).toList();

    return [
      AnimatedIn(
        index: 1,
        child: PCard(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(width: 3.5, height: 14, decoration: BoxDecoration(color: c.primaryLight, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 6),
                  Expanded(child: Text('预警信息中心', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.textMain))),
                  PrimaryBtn('阈值规则说明', height: 26, expand: false, outline: true, onTap: () => app.openModal('threshold')),
                ],
              ),
              const SizedBox(height: 9),
              SegTabs(
                labels: const ['全部', '红色', '橙色', '黄色', '蓝色'],
                index: _levels.indexOf(app.warnLevel),
                onChanged: (i) {
                  app.warnLevel = _levels[i];
                  app.notify();
                },
              ),
              const SizedBox(height: 8),
              ChipRow(
                labels: _types.map((t) => t == 'ALL' ? '全部分类' : t).toList(),
                selected: app.warnType == 'ALL' ? '全部分类' : app.warnType,
                padding: const EdgeInsets.only(bottom: 2),
                onTap: (label) {
                  app.warnType = label == '全部分类' ? 'ALL' : label;
                  app.notify();
                },
              ),
            ],
          ),
        ),
      ),
      if (list.isEmpty) PCard(child: EmptyHint('当前筛选条件下暂无预警记录')),
      for (var i = 0; i < list.length; i++)
        AnimatedIn(
          index: i + 2,
          child: PCard(
            borderLeft: c.levelColor(list[i]['level']),
            onTap: () => app.openWarning(list[i]['id']),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Tag(list[i]['level'], fg: c.levelColor(list[i]['level']), bg: c.levelBg(list[i]['level'])),
                    const SizedBox(width: 5),
                    Tag('${list[i]['type']}', fg: c.textSub, bg: c.sub, size: 10.5),
                    const Spacer(),
                    Flexible(
                      child: Text(list[i]['status'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: list[i]['ack'] ? c.normal : c.redWarn)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(list[i]['title'], style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.textMain)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                  decoration: BoxDecoration(color: c.sub, borderRadius: BorderRadius.circular(7)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: TextStyle(fontSize: 11.5, color: c.textMain),
                                children: [
                                  const TextSpan(text: '关联测站：'),
                                  TextSpan(text: '${list[i]['stationName']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                  TextSpan(text: ' (${list[i]['area']})', style: TextStyle(color: c.muted, fontSize: 10.5)),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text.rich(
                            TextSpan(
                              style: TextStyle(fontSize: 11.5, color: c.textMain),
                              children: [
                                const TextSpan(text: '当前值：'),
                                TextSpan(text: list[i]['current'], style: TextStyle(fontWeight: FontWeight.w700, color: c.redWarn)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('预警阈值：${list[i]['threshold']}', style: TextStyle(fontSize: 10.5, color: c.textSub)),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text('发布：${list[i]['publisher']}', style: TextStyle(fontSize: 10.5, color: c.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    Text(list[i]['time'], style: TextStyle(fontSize: 10.5, color: c.muted)),
                  ],
                ),
              ],
            ),
          ),
        ),
    ];
  }
}

class _AlarmGrid extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final Color Function(String level) colorOf;
  final Color Function(String level) bgOf;
  final void Function(Map<String, dynamic> item) onTap;

  const _AlarmGrid({required this.items, required this.colorOf, required this.bgOf, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      final pair = items.sublist(i, (i + 2) > items.length ? items.length : i + 2);
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _card(pair[0])),
              const SizedBox(width: 8),
              Expanded(child: pair.length > 1 ? _card(pair[1]) : const SizedBox()),
            ],
          ),
        ),
      );
      if (i + 2 < items.length) rows.add(const SizedBox(height: 8));
    }
    return Column(children: rows);
  }

  Widget _card(Map<String, dynamic> it) {
    final c = AppState.i.c;
    final count = it['count'] as int;
    final level = it['level'] as String;
    final zero = count == 0;
    final color = zero ? c.muted : colorOf(level);
    final badge = zero ? '正常' : (it['delta'] == '持平' ? '在警' : '较上时 ${it['delta']}');

    return GestureDetector(
      onTap: () => onTap(it),
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: zero ? 0.86 : 1,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: bgOf(level),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: c.border),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: SizedBox(width: 3.5, child: ColoredBox(color: zero ? const Color(0xFF94A3B8) : colorOf(level))),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 9, 10, 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(it['name'] as String, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.textMain, height: 1.3)),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(children: [
                              TextSpan(text: '$count', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: color, height: 1.1)),
                              TextSpan(text: '处', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: color)),
                            ]),
                            maxLines: 1,
                          ),
                        ),
                        Text('$badge ▸', style: TextStyle(fontSize: 10, color: c.textSub)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
