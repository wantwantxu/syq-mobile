import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../app_state.dart';

/// 看板格子的短标签，仅用于全屏看板；原始数据与详情页仍用完整名称
const Map<String, String> _boardGroupLabels = {
  'GRP_RAIN_BASIN': '雨情流域',
  'GRP_WATER_RATE_LEVEL': '水情四色',
  'GRP_HYDROPOWER': '水电站',
  'GRP_LOW_WATER': '枯水旱情',
  'GRP_REPORT_QUALITY': '报汛质量',
  'GRP_DEVICE_GATE': '设备闸门',
};
const Map<String, String> _boardItemLabels = {
  'RAIN_1H': '雨量1h', 'RAIN_3H': '雨量3h', 'RAIN_6H': '雨量6h', 'BASIN_ALARM': '流域报警',
  'WL_Q_RISE_1H': '水位1h', 'WL_Q_RISE_2H': '水位2h', 'WL_Q_RISE_3H': '水位3h',
  'OVER_THRESHOLD': '超阈值', 'COLOR_RED': '红色', 'COLOR_ORANGE': '橙色', 'COLOR_YELLOW': '黄色', 'COLOR_BLUE': '蓝色',
  'PLANT_Q_RISE': '流量涨', 'PLANT_Q_DROP': '流量降', 'PLANT_WL_OVER': '水位超限', 'PLANT_Q_OVER': '流量超限',
  'DROUGHT_SLIGHT': '枯水偏枯', 'DROUGHT_YELLOW': '枯水黄', 'DROUGHT_ORANGE': '枯水橙', 'DROUGHT_RED': '枯水红',
  'MISS_4SEG': '四段缺', 'MISS_CONT': '连续缺报', 'MISS_PINGAN': '缺平安报',
  'DATA_JUMP': '跳变', 'RAIN_ABNORMAL': '雨量异常', 'HYD_FLOW_CALC': '水工推流',
  'LOW_VOLTAGE': '低电压', 'OVER_VOLTAGE': '电压超阈', 'OVER_CURRENT': '电流越阈', 'OPENING_OVER': '开度超阈',
};

/// 报警数量全屏看板：分组排版 + 可自定义指标 + 简短短信通知记录，适合支架常亮查看。
class AlarmBoard extends StatefulWidget {
  const AlarmBoard({super.key});

  @override
  State<AlarmBoard> createState() => _AlarmBoardState();
}

class _AlarmBoardState extends State<AlarmBoard> with SingleTickerProviderStateMixin {
  Timer? _timer;
  DateTime _now = DateTime.now();
  late final AnimationController _pulse;
  late final AnimationController _radar;
  final PageController _noticeCtrl = PageController();
  Timer? _noticeTimer;
  int _noticePage = 0;
  final Set<String> _allCodes = <String>{};
  late final Set<String> _visibleCodes;
  bool _showCustom = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat();
    _radar = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))..repeat();
    _noticeTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      final count = AppState.i.alarmNotifications.length;
      if (count < 2) return;
      _noticePage = (_noticePage + 1) % count;
      _noticeCtrl.animateToPage(
        _noticePage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
    for (final g in AppState.i.data.alarmGroupsFor('ALL')) {
      for (final it in (g['items'] as List).cast<Map<String, dynamic>>()) {
        _allCodes.add(it['code'] as String);
      }
    }
    _visibleCodes = Set<String>.from(_allCodes);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    _radar.dispose();
    _noticeTimer?.cancel();
    _noticeCtrl.dispose();
    super.dispose();
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  String _shortName(String name) => name
      .replaceFirst(RegExp(r'^[一二三四五六七八九十]+、'), '')
      .replaceAll('小时', 'h')
      .replaceAll(RegExp(r'报警|预警'), '')
      .trim();

  String _boardGroupName(Map<String, dynamic> g) =>
      _boardGroupLabels[g['groupId'] as String?] ?? _shortName(g['groupName'] as String);

  String _boardItemName(Map<String, dynamic> it) =>
      _boardItemLabels[it['code'] as String?] ?? _shortName(it['name'] as String);

  List<Map<String, dynamic>> _filteredGroups(List<Map<String, dynamic>> groups) {
    final result = <Map<String, dynamic>>[];
    for (final g in groups) {
      final items = (g['items'] as List)
          .cast<Map<String, dynamic>>()
          .where((it) => _visibleCodes.contains(it['code']))
          .toList();
      if (items.isEmpty) continue;
      result.add({
        'groupId': g['groupId'],
        'groupName': g['groupName'],
        'items': items,
      });
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final filtered = _filteredGroups(app.data.alarmGroupsFor(app.regionFilter));
    var total = 0;
    for (final g in filtered) {
      for (final it in (g['items'] as List).cast<Map<String, dynamic>>()) {
        total += it['count'] as int;
      }
    }
    final hasAlert = total > 0;
    // 选中的指标越少，空余越多，按剩余空间放大文字/行高
    final maxGroupItems = filtered.fold<int>(
        0, (m, g) => math.max(m, (g['items'] as List).length));
    final freeScale = maxGroupItems == 0
        ? 1.0
        : math.min(1.18, math.max(1.0, 1 + (8 - maxGroupItems) * 0.03));

    return Material(
      color: const Color(0xFF07162A),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF123A6B), Color(0xFF081A30), Color(0xFF050E1C)],
                  stops: [0, 0.48, 1],
                ),
              ),
            ),
          ),
          Positioned.fill(child: _stateGlow(hasAlert)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(),
                  const SizedBox(height: 6),
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(
                            child: Text('没有选中报警指标，点击右上角「自定义」添加',
                                style: TextStyle(fontSize: 11, color: Color(0x99BEDBFF))),
                          )
                        : OrientationBuilder(builder: (context, orientation) {
                            return _groupGrid(filtered,
                                landscape: orientation == Orientation.landscape,
                                freeScale: freeScale);
                          }),
                  ),
                  const SizedBox(height: 6),
                  _noticeTicker(app),
                ],
              ),
            ),
          ),
          if (_showCustom) _customPanel(),
        ],
      ),
    );
  }

  /// 顶部角落的小型雷达扫描图标，不再铺满全屏。
  Widget _radarBadge(bool hasAlert) {
    return AnimatedBuilder(
      animation: _radar,
      builder: (_, __) => SizedBox(
        width: 20,
        height: 20,
        child: CustomPaint(painter: _RadarPainter(_radar.value, hasAlert)),
      ),
    );
  }

  Widget _stateGlow(bool hasAlert) {
    // 光晕只出现在屏幕四周固定宽度的带内，中间保持干净
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) {
        final t = Curves.easeInOut.transform(_pulse.value);
        final opacity = hasAlert ? 0.35 + 0.65 * t : 0.3 + 0.4 * t;
        final c = hasAlert ? const Color(0xFFEF4444) : const Color(0xFF10B981);
        final edgeA = hasAlert ? 0.5 : 0.3;
        final sideA = hasAlert ? 0.38 : 0.22;
        LinearGradient fade(Alignment begin, Alignment end, double a) =>
            LinearGradient(begin: begin, end: end, colors: [c.withValues(alpha: a), c.withValues(alpha: 0)]);
        return IgnorePointer(
          child: Opacity(
            opacity: opacity,
            child: Stack(children: [
              Align(alignment: Alignment.topCenter,
                  child: SizedBox(height: 110, width: double.infinity,
                      child: DecoratedBox(decoration: BoxDecoration(gradient: fade(Alignment.topCenter, Alignment.bottomCenter, edgeA))))),
              Align(alignment: Alignment.bottomCenter,
                  child: SizedBox(height: 110, width: double.infinity,
                      child: DecoratedBox(decoration: BoxDecoration(gradient: fade(Alignment.bottomCenter, Alignment.topCenter, edgeA))))),
              Align(alignment: Alignment.centerLeft,
                  child: SizedBox(width: 90, height: double.infinity,
                      child: DecoratedBox(decoration: BoxDecoration(gradient: fade(Alignment.centerLeft, Alignment.centerRight, sideA))))),
              Align(alignment: Alignment.centerRight,
                  child: SizedBox(width: 90, height: double.infinity,
                      child: DecoratedBox(decoration: BoxDecoration(gradient: fade(Alignment.centerRight, Alignment.centerLeft, sideA))))),
            ]),
          ),
        );
      },
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: const LinearGradient(colors: [Color(0xFF1677FF), Color(0xFF0B3F78)]),
          ),
          alignment: Alignment.center,
          child: const Text('汛', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
        ),
        const SizedBox(width: 6),
        const Text('值班看板', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white)),
        const Spacer(),
        Container(
          width: 9,
          height: 9,
          decoration: const BoxDecoration(
            color: Color(0xFF34D399),
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Color(0xCC34D399), blurRadius: 8)],
          ),
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: '自定义指标',
          child: GestureDetector(
            onTap: () => setState(() => _showCustom = true),
            child: _iconBox(Icons.tune_outlined),
          ),
        ),
        const SizedBox(width: 5),
        Tooltip(
          message: '退出全屏',
          child: GestureDetector(
            onTap: AppState.i.toggleAlarmBoard,
            child: _iconBox(Icons.close, danger: true),
          ),
        ),
      ],
    );
  }

  Widget _iconBox(IconData icon, {bool danger = false}) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: danger ? const Color(0x33DC2626) : const Color(0x1F1677FF),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: danger ? const Color(0x66F87171) : const Color(0x4D7DBEFF)),
      ),
      child: Icon(icon, size: 14, color: danger ? const Color(0xFFFFD7D7) : const Color(0xFFD7EAFF)),
    );
  }

  Widget _miniButton(String text, {bool danger = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: danger ? const Color(0x33DC2626) : const Color(0x1F1677FF),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: danger ? const Color(0x66F87171) : const Color(0x4D7DBEFF)),
      ),
      child: Text(text,
          style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: danger ? const Color(0xFFFFD7D7) : const Color(0xFFD7EAFF))),
    );
  }

  Widget _hero(int total, int groupCount, int itemCount, bool hasAlert) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text('活跃报警', style: TextStyle(fontSize: 10, letterSpacing: 2, color: Color(0xB3BEDBFF))),
        const SizedBox(width: 7),
        Text(
          '$total',
          style: TextStyle(
            fontSize: 40,
            height: 1,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            shadows: [Shadow(color: hasAlert ? const Color(0x99F87171) : const Color(0x803B82F6), blurRadius: 20)],
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: 4),
        const Text('项次', style: TextStyle(fontSize: 10, color: Color(0xB3BEDBFF))),
        const SizedBox(width: 8),
        Row(
          children: [
            SizedBox(width: 6, height: 6, child: DecoratedBox(decoration: BoxDecoration(color: hasAlert ? const Color(0xFFF87171) : const Color(0xFF34D399), shape: BoxShape.circle))),
            const SizedBox(width: 4),
            Text(hasAlert ? '监测中' : '全域正常', style: const TextStyle(fontSize: 10, color: Color(0x99BEDBFF))),
          ],
        ),
        const Spacer(),
        Text('$groupCount 组 · $itemCount 项指标', style: const TextStyle(fontSize: 9, color: Color(0x80BEDBFF))),
      ],
    );
  }

  Widget _groupGrid(List<Map<String, dynamic>> groups,
      {required bool landscape, required double freeScale}) {
    return LayoutBuilder(builder: (context, cons) {
      final cols = cons.maxWidth >= 900 ? 3 : (landscape ? 3 : 2);
      final rows = math.max(1, (groups.length / cols).ceil());
      final cardW = (cons.maxWidth - (cols - 1) * 6) / cols;
      final cardH = (cons.maxHeight - (rows - 1) * 6) / rows;
      return GridView.count(
        crossAxisCount: cols,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: cardW / cardH,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (final g in groups) _groupCard(g, freeScale, landscape)
        ],
      );
    });
  }

  Widget _groupCard(Map<String, dynamic> g, double freeScale, bool landscape) {
    final items = (g['items'] as List).cast<Map<String, dynamic>>();
    final groupTotal = items.fold<int>(0, (s, it) => s + (it['count'] as int));
    // 字号固定为最初版本大小，横竖屏一致；列数/行高按卡片实际尺寸自适应
    final size = MediaQuery.of(context).size;
    final portrait = size.height > size.width;
    // 列数按卡片实际宽度自动适应，行高拉伸填满卡片（横竖屏都不留白）
    final minColW = portrait
        ? math.min(105.0, math.max(68.0, size.width * 0.14)) * freeScale
        : 84.0;
    final gap = portrait ? 3.0 : 2.0;
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 5, 7, 6),
      decoration: BoxDecoration(
        color: const Color(0xB3102A4A),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0x3360A5FA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Tooltip(
                  message: g['groupName'] as String,
                  child: Text(_boardGroupName(g),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFFD7EAFF)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ),
              ),
              const SizedBox(width: 5),
              Text('$groupTotal', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFFFF6B6B), fontFeatures: [FontFeature.tabularFigures()])),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: LayoutBuilder(builder: (_, box) {
              final availW = box.maxWidth;
              final availH = box.maxHeight;
              // 能放下几列就放几列，但不超过数量上限 ceil(n/2)：
              // 4 项 2:2、5 项 3:2、6 项 3:3，避免最后一行只剩 1 个
              final maxCols = math.max(1, ((availW + 5) / (minColW + 5)).floor());
              final colsByCount = (items.length / 2).ceil();
              final cols = math.min(math.min(maxCols, colsByCount), items.length);
              final rows = math.max(1, (items.length / cols).ceil());
              final tileW = (availW - (cols - 1) * 5) / cols;
              final rowH = math.max(18.0, (availH - (rows - 1) * gap) / rows);
              return GridView.count(
                crossAxisCount: cols,
                mainAxisSpacing: gap,
                crossAxisSpacing: 5,
                childAspectRatio: tileW / rowH,
                physics: const NeverScrollableScrollPhysics(),
                children: [for (final it in items) _tile(it)],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _tile(Map<String, dynamic> it) {
    final count = it['count'] as int;
    // 报警项统一红色：数字、边框、底色；0 报警保持灰化
    final numberColor = count == 0 ? const Color(0xFF8FA8C8) : const Color(0xFFFF6B6B);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: count == 0 ? const Color(0x99081A30) : const Color(0x5C7F1D1D),
        borderRadius: BorderRadius.circular(5),
        border: Border(left: BorderSide(color: numberColor, width: 2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Tooltip(
              message: it['name'] as String,
              child: Text(_boardItemName(it),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Color(0xFFCFE3FB))),
            ),
          ),
          const SizedBox(width: 2),
          Text('$count', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: numberColor, fontFeatures: const [FontFeature.tabularFigures()])),
        ],
      ),
    );
  }

  /// 底部通知：图标 + 多条通知向上滚动显示。
  Widget _noticeTicker(AppState app) {
    final notices = app.alarmNotifications.take(4).toList();
    final size = MediaQuery.of(context).size;
    final portrait = size.height > size.width;
    final shortSide = math.min(size.width, size.height);
    // 通知字号固定为最初版本大小，高度/图标仍按屏幕比例自适应
    const font = 12.0;
    final noticeH = portrait
        ? math.min(34.0, math.max(28.0, size.height * 0.04))
        : math.min(30.0, math.max(24.0, shortSide * 0.06));
    final iconSize = math.min(18.0, math.max(12.0, shortSide * 0.031));
    return Container(
      height: noticeH,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xC7081A30),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0x3360A5FA)),
      ),
      child: Row(
        children: [
          Icon(Icons.notifications_active_outlined,
              size: iconSize, color: const Color(0xFF93C5FD)),
          const SizedBox(width: 8),
          Expanded(
            child: LayoutBuilder(builder: (_, box) {
              // 字号取视口比例与通知区宽度能力的较小值，长文案窄屏也能完整显示
              final fitFont = math.min(font, box.maxWidth / 32);
              return notices.isEmpty
                  ? Text('暂无通知', style: TextStyle(fontSize: fitFont, color: const Color(0x80BEDBFF)))
                  : SizedBox(
                      height: noticeH,
                      child: PageView.builder(
                        controller: _noticeCtrl,
                        scrollDirection: Axis.vertical,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: notices.length,
                        itemBuilder: (_, i) => _noticeLine(notices[i], fitFont),
                      ),
                    );
            }),
          ),
        ],
      ),
    );
  }

  // 去掉「短信已通知：」冗余前缀（状态已显示「已发送」）
  String _noticeText(Map<String, dynamic> n) =>
      (n['content'] as String).replaceFirst(RegExp(r'^短信已通知[：:]\s*'), '');

  Widget _noticeLine(Map<String, dynamic> n, double font) {
    final color = n['status'] == '已发送' ? const Color(0xFF34D399) : const Color(0xFFF87171);
    return Row(
      children: [
        SizedBox(width: 5, height: 5, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle))),
        const SizedBox(width: 5),
        Text(n['time'] as String, style: TextStyle(fontSize: font, color: const Color(0x80BEDBFF))),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            '${n['title']} · ${_noticeText(n)}',
            style: TextStyle(fontSize: font, color: const Color(0xFFD7EAFF)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 4),
        Text(n['status'] as String, style: TextStyle(fontSize: font, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }

  Widget _customPanel() {
    final groups = AppState.i.data.alarmGroupsFor('ALL');
    return Positioned.fill(
      child: Container(
        color: const Color(0xF2020812),
        child: Center(
          child: Container(
            width: 620,
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 24, maxHeight: MediaQuery.of(context).size.height - 60),
            decoration: BoxDecoration(
              color: const Color(0xFF0A1D36),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x5960A5FA)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                  child: Row(
                    children: [
                      const Text('自定义显示的报警指标', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
                      const Spacer(),
                      GestureDetector(onTap: _selectAll, child: _miniButton('全选')),
                      const SizedBox(width: 4),
                      GestureDetector(onTap: _selectNonZero, child: _miniButton('仅有报警')),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => setState(() => _showCustom = false),
                        child: _miniButton('完成', danger: true),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0x3360A5FA)),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                    itemCount: groups.length,
                    itemBuilder: (_, gi) {
                      final g = groups[gi];
                      final items = (g['items'] as List).cast<Map<String, dynamic>>();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(g['groupName'] as String, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFF93C5FD)))),
                              GestureDetector(
                                onTap: () => _toggleGroup(items),
                                child: Text(
                                  items.every((it) => _visibleCodes.contains(it['code'])) ? '取消本组' : '选中本组',
                                  style: const TextStyle(fontSize: 9, color: Color(0xFF60A5FA)),
                                ),
                              ),
                            ],
                          ),
                          for (final it in items)
                            InkWell(
                              onTap: () => _toggleCode(it['code'] as String),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 3),
                                child: Row(
                                  children: [
                                    Icon(
                                      _visibleCodes.contains(it['code']) ? Icons.check_box : Icons.check_box_outline_blank,
                                      size: 15,
                                      color: const Color(0xFF60A5FA),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(child: Text(it['name'] as String, style: const TextStyle(fontSize: 10, color: Color(0xFFD7EAFF)))),
                                    Text('${it['count']}', style: const TextStyle(fontSize: 10, color: Colors.white)),
                                  ],
                                ),
                              ),
                            ),
                          const SizedBox(height: 8),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _selectAll() => setState(() => _visibleCodes
    ..clear()
    ..addAll(_allCodes));

  void _selectNonZero() {
    final codes = <String>{};
    for (final g in AppState.i.data.alarmGroupsFor('ALL')) {
      for (final it in (g['items'] as List).cast<Map<String, dynamic>>()) {
        if ((it['count'] as int) > 0) codes.add(it['code'] as String);
      }
    }
    setState(() => _visibleCodes
      ..clear()
      ..addAll(codes));
  }

  void _toggleCode(String code) {
    setState(() {
      if (!_visibleCodes.remove(code)) _visibleCodes.add(code);
    });
  }

  void _toggleGroup(List<Map<String, dynamic>> items) {
    final codes = items.map((it) => it['code'] as String).toList();
    final allOn = codes.every(_visibleCodes.contains);
    setState(() {
      if (allOn) {
        _visibleCodes.removeAll(codes);
      } else {
        _visibleCodes.addAll(codes);
      }
    });
  }
}

class _RadarPainter extends CustomPainter {
  final double progress;
  final bool hasAlert;
  const _RadarPainter(this.progress, this.hasAlert);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) * 0.46;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = hasAlert ? const Color(0x99F87171) : const Color(0x8060A5FA)
      ..strokeWidth = 1;
    for (int i = 1; i <= 5; i++) {
      canvas.drawCircle(center, radius * i / 5, ringPaint);
    }
    canvas.drawLine(center - Offset(radius, 0), center + Offset(radius, 0), ringPaint);
    canvas.drawLine(center - Offset(0, radius), center + Offset(0, radius), ringPaint);

    final angle = progress * math.pi * 2;
    final sweepPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: angle - 0.95,
        endAngle: angle,
        colors: [
          Colors.transparent,
          hasAlert ? const Color(0x2BF87171) : const Color(0x1F60A5FA),
          hasAlert ? const Color(0x99F87171) : const Color(0x9960A5FA),
        ],
        stops: [0, 0.6, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, sweepPaint);
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.hasAlert != hasAlert;
}
