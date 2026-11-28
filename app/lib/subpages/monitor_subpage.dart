import 'package:flutter/material.dart';
import '../app_state.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/subpage_shell.dart';

class MonitorSubpage extends StatefulWidget {
  const MonitorSubpage({super.key});

  @override
  State<MonitorSubpage> createState() => _MonitorSubpageState();
}

class _MonitorSubpageState extends State<MonitorSubpage> {
  late final TextEditingController _searchCtrl;

  static const _types = ['rain', 'water', 'reservoir', 'flow', 'gate', 'video'];

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: AppState.i.monitorSearch);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;
    final kw = app.monitorSearch.trim().toLowerCase();
    final type = app.monitorType;

    return SubpageShell(
      title: '实时水雨情监测列表',
      onBack: app.closeMonitor,
      trailing: PrimaryBtn('切地图', height: 28, expand: false, onTap: () {
        app.closeMonitor();
        app.switchTab(1);
      }),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        children: [
          SegTabs(
            labels: const ['雨情', '水情', '水库', '流量', '工情', '视频'],
            index: _types.indexOf(type),
            onChanged: (i) {
              app.monitorType = _types[i];
              app.notify();
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: SearchBox(
                  controller: _searchCtrl,
                  hint: '搜索站点名称 / 站码 / 河流...',
                  onChanged: (v) {
                    app.monitorSearch = v;
                    app.notify();
                  },
                ),
              ),
              const SizedBox(width: 6),
              MiniSelect(
                value: app.monitorStatus,
                items: const [Opt('ALL', '全部状态'), Opt('ABNORMAL', '仅异常/超警'), Opt('NORMAL', '仅正常')],
                onChanged: (v) {
                  app.monitorStatus = v;
                  app.notify();
                },
                width: 100,
                fontSize: 10,
              ),
              const SizedBox(width: 6),
              MiniSelect(
                value: app.monitorSort,
                items: const [Opt('default', '异常优先排序'), Opt('desc', '监测值降序'), Opt('asc', '监测值升序')],
                onChanged: (v) {
                  app.monitorSort = v;
                  app.notify();
                },
                width: 98,
                fontSize: 10,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (type == 'rain') ..._rainList(app, c, kw),
          if (type == 'water' || type == 'flow') ..._waterList(app, c, kw),
          if (type == 'reservoir') ..._resList(app, c, kw),
          if (type == 'gate') ..._gateList(app, c, kw),
          if (type == 'video') ..._videoList(app, c, kw),
        ],
      ),
    );
  }

  List<Widget> _rainList(AppState app, Pal c, String kw) {
    var list = app.data.rainFor(app.regionFilter).where((r) {
      if (kw.isNotEmpty && !r.name.toLowerCase().contains(kw) && !r.code.contains(kw) && !r.area.contains(kw)) return false;
      if (app.monitorStatus == 'ABNORMAL' && r.status == '正常') return false;
      if (app.monitorStatus == 'NORMAL' && r.status != '正常') return false;
      return true;
    }).toList();
    if (app.monitorSort == 'desc' || app.monitorSort == 'default') list.sort((a, b) => b.r24.compareTo(a.r24));
    if (app.monitorSort == 'asc') list.sort((a, b) => a.r24.compareTo(b.r24));
    if (list.isEmpty) return [const EmptyHint('无符合条件雨量站')];
    return [
      for (final r in list)
        PCard(
          onTap: () => app.openStation(r.code),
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
                          TextSpan(text: r.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                          TextSpan(text: ' (${r.code})', style: TextStyle(fontSize: 10, color: c.muted)),
                        ],
                      ),
                    ),
                  ),
                  Tag.status(c, r.status),
                ],
              ),
              const SizedBox(height: 4),
              Text('${r.area}${r.county} · ${r.basin} · 更新 ${r.time}', style: TextStyle(fontSize: 10.5, color: c.textSub)),
              const SizedBox(height: 7),
              Row(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
                        decoration: BoxDecoration(color: c.blueBg, borderRadius: BorderRadius.circular(8)),
                        child: Column(
                          children: [
                            Text([r.r1, r.r3, r.r6, r.r24][i].toString(),
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: c.primaryLight)),
                            Text('${[1, 3, 6, 24][i]}h(mm)', style: TextStyle(fontSize: 9.5, color: c.textSub)),
                          ],
                        ),
                      ),
                    ),
                    if (i != 3) const SizedBox(width: 6),
                  ],
                ],
              ),
            ],
          ),
        ),
    ];
  }

  List<Widget> _waterList(AppState app, Pal c, String kw) {
    var list = app.data.waterFor(app.regionFilter).where((w) {
      if (kw.isNotEmpty && !w.name.contains(kw) && !w.river.contains(kw) && !w.area.contains(kw)) return false;
      if (app.monitorStatus == 'ABNORMAL' && w.status == '正常') return false;
      if (app.monitorStatus == 'NORMAL' && w.status != '正常') return false;
      return true;
    }).toList();
    if (app.monitorSort == 'default') list.sort((a, b) => (b.status == '超警' ? 1 : 0).compareTo(a.status == '超警' ? 1 : 0));
    if (app.monitorSort == 'desc') list.sort((a, b) => (app.monitorType == 'flow' ? b.flow.compareTo(a.flow) : b.level.compareTo(a.level)));
    if (app.monitorSort == 'asc') list.sort((a, b) => (app.monitorType == 'flow' ? a.flow.compareTo(b.flow) : a.level.compareTo(b.level)));
    if (list.isEmpty) return [const EmptyHint('无符合条件水文站')];
    return [
      for (final w in list)
        PCard(
          onTap: () => app.openStation(w.code),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text('${w.river} · ${w.name}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.textMain))),
                  Tag.status(c, w.status),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: TextStyle(fontSize: 12, color: c.textSub),
                        children: [
                          const TextSpan(text: '水位：'),
                          TextSpan(text: '${w.level.toStringAsFixed(2)} m', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: c.primaryLight)),
                          TextSpan(text: ' (${w.trend} ${w.rate})', style: TextStyle(fontSize: 10, color: c.muted)),
                        ],
                      ),
                    ),
                  ),
                  Text.rich(
                    TextSpan(
                      style: TextStyle(fontSize: 12, color: c.textSub),
                      children: [
                        const TextSpan(text: '流量：'),
                        TextSpan(text: '${w.flow} m³/s', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.textMain)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text('警戒 ${w.warn.toStringAsFixed(2)}m | 保证 ${w.guarantee.toStringAsFixed(2)}m | ${w.area} · ${w.time}',
                  style: TextStyle(fontSize: 10, color: c.muted)),
            ],
          ),
        ),
    ];
  }

  List<Widget> _resList(AppState app, Pal c, String kw) {
    var list = app.data.resFor(app.regionFilter).where((r) {
      if (kw.isNotEmpty && !r.name.toLowerCase().contains(kw) && !r.code.toLowerCase().contains(kw) && !r.area.contains(kw)) return false;
      if (app.monitorStatus == 'ABNORMAL' && r.status != '超汛限') return false;
      if (app.monitorStatus == 'NORMAL' && r.status == '超汛限') return false;
      return true;
    }).toList();
    if (app.monitorSort == 'desc') list.sort((a, b) => b.level.compareTo(a.level));
    if (app.monitorSort == 'asc') list.sort((a, b) => a.level.compareTo(b.level));
    if (list.isEmpty) return [const EmptyHint('无水库数据')];
    return [
      for (final r in list)
        PCard(
          onTap: () => app.openStation(r.code),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(r.name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.textMain))),
                  Tag.status(c, r.status),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: TextStyle(fontSize: 12, color: c.textSub),
                        children: [
                          const TextSpan(text: '库水位：'),
                          TextSpan(
                            text: '${r.level.toStringAsFixed(2)} m',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: r.status == '超汛限' ? c.redWarn : c.primaryLight),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Text.rich(
                    TextSpan(
                      style: TextStyle(fontSize: 12, color: c.textSub),
                      children: [
                        const TextSpan(text: '当前库容：'),
                        TextSpan(text: '${r.storage} 亿m³', style: TextStyle(fontWeight: FontWeight.w700, color: c.textMain)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text('汛限水位：${r.floodLimit}m | 正常蓄水位：${r.normal}m | 入库 ${r.inflow} / 出库 ${r.outflow} m³/s',
                  style: TextStyle(fontSize: 10, color: c.textSub)),
            ],
          ),
        ),
    ];
  }

  List<Widget> _gateList(AppState app, Pal c, String kw) {
    final list = app.data.gateFor(app.regionFilter).where((g) {
      if (kw.isEmpty) return true;
      return g.name.toLowerCase().contains(kw) || g.code.toLowerCase().contains(kw) || g.area.contains(kw);
    }).toList();
    if (list.isEmpty) return [const EmptyHint('无工情数据')];
    return [
      for (final g in list)
        PCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(g.name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.textMain))),
                  Tag(g.status, fg: c.blueWarn, bg: c.blueBg, size: 10),
                ],
              ),
              const SizedBox(height: 5),
              Text.rich(
                TextSpan(
                  style: TextStyle(fontSize: 11.5, color: c.textSub),
                  children: [
                    const TextSpan(text: '闸门开启：'),
                    TextSpan(text: g.holes, style: TextStyle(fontWeight: FontWeight.w700, color: c.textMain)),
                    TextSpan(text: '（开度 ${g.opening}）'),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text('闸上水位 ${g.up}m / 闸下 ${g.down}m · 泄量 ${g.discharge} m³/s', style: TextStyle(fontSize: 11, color: c.textMain)),
            ],
          ),
        ),
    ];
  }

  List<Widget> _videoList(AppState app, Pal c, String kw) {
    final list = app.data.videoFor(app.regionFilter).where((v) {
      if (kw.isEmpty) return true;
      return (v['name'] as String).toLowerCase().contains(kw) || (v['area'] as String).contains(kw);
    }).toList();
    if (list.isEmpty) return [const EmptyHint('无视频点位')];
    return [
      for (final v in list)
        PCard(
          onTap: () {
            app.closeMonitor();
            app.openVideo(v['id']);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.videocam_rounded, size: 14, color: Color(0xFF2563EB)),
                  const SizedBox(width: 4),
                  Expanded(child: Text(v['name'], style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.textMain), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  Tag(v['status'], fg: v['status'] == '在线' ? c.normal : c.muted, bg: v['status'] == '在线' ? c.normalBg : c.sub, size: 10),
                ],
              ),
              const SizedBox(height: 4),
              Text('${v['area']} · ${v['target']} · ${v['protocol']}', style: TextStyle(fontSize: 10.5, color: c.textSub)),
            ],
          ),
        ),
    ];
  }
}
