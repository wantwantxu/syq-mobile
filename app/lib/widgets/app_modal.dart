import 'package:flutter/material.dart';
import '../app_state.dart';
import '../theme.dart';
import 'common.dart';

class AppModalOverlay extends StatefulWidget {
  const AppModalOverlay({super.key});

  @override
  State<AppModalOverlay> createState() => _AppModalOverlayState();
}

class _AppModalOverlayState extends State<AppModalOverlay> {
  final _urlCtrl = TextEditingController(text: 'http://10.43.12.88:8080/api/v1/hydrology');
  bool _useMock = true;
  bool _apiSynced = false;

  static const _titles = {
    'region': '选择行政区域 / 流域监测范围',
    'notification': '值班消息与汛情通知',
    'api': '统一数据适配层 (WaterApiService) 配置',
    'about': '关于系统与业务规范参考声明',
    'threshold': '预警等级与阈值配置说明',
  };

  static const _regions = [
    ['ALL', '全省 · 湘资沅澧四水流域', '省级全网水雨情总览'],
    ['湘江流域', '流域 · 湘江流域防汛区', '含长沙、岳阳、湘潭、衡阳、永州'],
    ['资水流域', '流域 · 资水流域防汛区', '含益阳、娄底及柘溪库区'],
    ['沅江流域', '流域 · 沅江流域防汛区', '含怀化、常德及五强溪库区'],
    ['澧水流域', '流域 · 澧水流域防汛区', '含张家界、常德石门段'],
    ['岳阳市', '市级 · 岳阳市（重点防汛区）', '汨罗江、平江县、黄金洞水库'],
    ['长沙市', '市级 · 长沙市', '湘江长沙站、浏阳河流域'],
    ['平江县', '县级 · 岳阳市平江县', '基层防汛重点关注县区'],
  ];

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;
    final type = app.modalType;
    final alarm = type == 'alarm' ? app.alarmItem : null;
    final title = alarm != null ? '${alarm['name']}（当前 ${alarm['count']} 处）' : (_titles[type] ?? '');

    if (type == 'api' && !_apiSynced) {
      _apiSynced = true;
      _urlCtrl.text = 'http://10.43.12.88:8080/api/v1/hydrology';
      _useMock = true;
    } else if (type != 'api' && _apiSynced) {
      _apiSynced = false;
    }

    return Positioned.fill(
      child: GestureDetector(
        onTap: app.closeModal,
        child: Container(
          color: Colors.black.withValues(alpha: 0.55),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: GestureDetector(
            onTap: () {},
            child: Container(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.78),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 24, offset: Offset(0, 8))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 12, 9),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(title,
                              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: c.textMain)),
                        ),
                        GestureDetector(
                          onTap: app.closeModal,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: c.sub,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: c.border),
                            ),
                            child: Text('关闭', style: TextStyle(fontSize: 10.5, color: c.textSub)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: _body(app, c, type),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(AppState app, Pal c, String type) {
    if (type == 'alarm') {
      final it = app.alarmItem;
      if (it == null) return const EmptyHint('未找到该报警指标');
      final stations = (it['stations'] as List).cast<Map<String, dynamic>>();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(color: c.blueBg, borderRadius: BorderRadius.circular(8)),
            child: Text.rich(TextSpan(
              style: TextStyle(fontSize: 11.5, color: c.textMain, height: 1.6),
              children: [
                const TextSpan(text: '判定阈值规则：', style: TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: it['thresholdDesc'] as String),
              ],
            )),
          ),
          const SizedBox(height: 10),
          if (stations.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text('✓ 当前监测范围内所有测站该项指标均正常，暂无触发记录',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c.normal)),
            )
          else
            for (final st in stations)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.sub,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(st['name'] as String, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.textMain))),
                        Text(st['time'] as String, style: TextStyle(fontSize: 10.5, color: c.muted)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('所属区域：${st['area']} · ${st['basin']}（站码：${st['stcd']}）',
                        style: TextStyle(fontSize: 11.5, color: c.textSub, height: 1.6)),
                    const SizedBox(height: 2),
                    Text.rich(TextSpan(
                      style: TextStyle(fontSize: 11.5, color: c.textSub, height: 1.6),
                      children: [
                        const TextSpan(text: '实测/状态：'),
                        TextSpan(text: st['val'] as String, style: TextStyle(fontWeight: FontWeight.w700, color: c.redWarn)),
                        TextSpan(text: ' ｜ 阈值：${st['limit']}'),
                      ],
                    )),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: PrimaryBtn('地图定位', height: 28, onTap: () {
                            app.closeModal();
                            app.focusStationOnMap(st['stcd'] as String);
                          }),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: PrimaryBtn('测站档案', height: 28, outline: true, onTap: () {
                            app.closeModal();
                            app.openStation(st['stcd'] as String);
                          }),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
        ],
      );
    }

    if (type == 'region') {
      return Column(
        children: [
          for (final o in _regions)
            GestureDetector(
              onTap: () => app.selectRegion(o[0], o[1]),
              child: Container(
                margin: const EdgeInsets.only(bottom: 7),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: app.regionFilter == o[0] ? c.blueBg : c.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: app.regionFilter == o[0] ? c.primaryLight : c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(o[1], style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.textMain)),
                        ),
                        if (app.regionFilter == o[0]) Tag('当前范围', fg: c.primaryLight, bg: c.blueBg, size: 10),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(o[2], style: TextStyle(fontSize: 10.5, color: c.textSub)),
                  ],
                ),
              ),
            ),
        ],
      );
    }

    if (type == 'notification') {
      final items = [
        [c.redWarn, '【红色预警】汨罗江平江站超警 1.36m', '17:40', '请值班员重点监视水位涨势并核实沿河乡镇转移叫应落实情况。'],
        [c.orangeWarn, '【水库调度】黄金洞水库超汛限 0.85m', '16:50', '水库已开启溢洪道按 420m³/s 下泄，请注意下游河道水位衔接。'],
        [c.blueWarn, '【运维提醒】溆浦北斗溪站已切北斗备份', '15:10', '主信道受暴雨影响丢包，北斗卫星短报文信道运行正常。'],
      ];
      return Column(
        children: [
          for (final n in items)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: c.border),
              ),
              child: Stack(
                children: [
                  Positioned(left: 0, top: 0, bottom: 0, child: SizedBox(width: 3, child: ColoredBox(color: n[0] as Color))),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(n[1] as String, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.textMain))),
                            Text(n[2] as String, style: TextStyle(fontSize: 10, color: c.muted)),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(n[3] as String, style: TextStyle(fontSize: 11, color: c.textSub, height: 1.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }

    if (type == 'api') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('本系统已封装标准 RESTful 数据接口层，支持一键对接 SpringBoot 水利信息化后端服务：',
              style: TextStyle(fontSize: 11.5, color: c.textSub, height: 1.6)),
          const SizedBox(height: 9),
          Text('后端服务基地址 (Base URL)：', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.textMain)),
          const SizedBox(height: 4),
          TextField(
            controller: _urlCtrl,
            style: TextStyle(fontSize: 12, color: c.textMain),
            decoration: const InputDecoration(hintText: 'http://host:port/api/v1/hydrology'),
          ),
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(color: c.sub, borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: [
                Expanded(child: Text('启用内置演示模拟数据 (MOCK_DATA)', style: TextStyle(fontSize: 11.5, color: c.textMain))),
                Transform.scale(
                  scale: 0.75,
                  child: Switch(value: _useMock, onChanged: (v) => setState(() => _useMock = v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '已预留接口方法：getRealTimeRainData()、getRealTimeWaterData()、getReservoirData()、getWarningList()、getHistoricalData()、getStationDetail()、getVideoList()、getPlanList()。',
            style: TextStyle(fontSize: 10, color: c.muted, height: 1.6),
          ),
          const SizedBox(height: 11),
          PrimaryBtn(
            '保存接口配置',
            onTap: () {
              app.closeModal();
              app.toast(_useMock ? '已启用演示模拟数据模式' : '已切换为实时后端接口模式（请求异常时自动兜底）');
            },
          ),
        ],
      );
    }

    if (type == 'threshold') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('系统支持按不同流域、河道断面及水库防洪特征值配置四级预警阈值（以下为演示标准，实际以当地水文业务规则为准）：',
              style: TextStyle(fontSize: 11, color: c.textSub, height: 1.6)),
          const SizedBox(height: 8),
          _table(c),
        ],
      );
    }

    // about
    final bold = TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: c.textMain, height: 1.65);
    final body = TextStyle(fontSize: 11.5, color: c.textSub, height: 1.7);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('防汛水雨情综合监测 App（智慧水利移动业务端）', style: bold),
        const SizedBox(height: 6),
        Text.rich(TextSpan(style: body, children: [
          TextSpan(text: '产品定位：', style: TextStyle(fontWeight: FontWeight.w800, color: c.textMain)),
          const TextSpan(text: '面向各级水利局、水文中心、防汛指挥部、水库管理单位及基层防汛值班人员，提供移动端水雨情监测、降雨等值线空间分析、洪水预警处置、时段统计与预案辅助。'),
        ])),
        const SizedBox(height: 6),
        Text.rich(TextSpan(style: body, children: [
          TextSpan(text: '业务参考与免责声明：', style: TextStyle(fontWeight: FontWeight.w800, color: c.textMain)),
          const TextSpan(text: '本系统在交互与功能设计上参考了国家及地方公开水文信息服务与智慧水利建设经验。本项目未宣称获得任何政府机构认证或官方推荐，当前展示的所有站点监测数值、降雨等值面及预警均为演示模拟数据。正式工程部署时应结合当地水利厅、水文中心的实际测报规范、SL/T 水文通信规约及网络安全等保要求进行对接。'),
        ])),
      ],
    );
  }

  Widget _table(Pal c) {
    final rows = [
      ['预警等级', '暴雨(6h)参考', '河道水位参考', '响应要求'],
      ['蓝色预警', '30 ~ 49.9 mm', '接近警戒 (距警0.5m)', '关注水雨情变化'],
      ['黄色预警', '50 ~ 69.9 mm', '达到警戒水位', '加密测报、巡堤查险'],
      ['橙色预警', '70 ~ 99.9 mm', '超警戒 1.0m 以上', '危险区人员转移准备'],
      ['红色预警', '≥ 100.0 mm', '接近或超保证水位', '最高等级应急响应'],
    ];
    final levelColors = {'蓝色预警': c.blueWarn, '黄色预警': c.yellowWarn, '橙色预警': c.orangeWarn, '红色预警': c.redWarn};
    final levelBgs = {'蓝色预警': c.blueBg, '黄色预警': c.yellowBg, '橙色预警': c.orangeBg, '红色预警': c.redBg};
    return Container(
      decoration: BoxDecoration(border: Border.all(color: c.border), borderRadius: BorderRadius.circular(6)),
      child: Column(
        children: [
          for (var r = 0; r < rows.length; r++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              decoration: BoxDecoration(
                color: r == 0 ? c.sub : (r.isEven ? c.card : c.sub.withValues(alpha: 0.5)),
                border: r == 0 ? null : Border(top: BorderSide(color: c.border)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  for (var i = 0; i < 4; i++)
                    Expanded(
                      flex: i == 3 ? 5 : 4,
                      child: i == 0 && r > 0
                          ? Align(
                              alignment: Alignment.centerLeft,
                              child: Tag(rows[r][i], fg: levelColors[rows[r][i]] ?? c.textSub, bg: levelBgs[rows[r][i]] ?? c.sub, size: 9.5, padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2)),
                            )
                          : Text(
                              rows[r][i],
                              style: TextStyle(
                                fontSize: r == 0 ? 9.5 : 9,
                                fontWeight: r == 0 ? FontWeight.w700 : FontWeight.w400,
                                color: r == 0 ? c.textSub : c.textMain,
                                height: 1.45,
                              ),
                            ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
