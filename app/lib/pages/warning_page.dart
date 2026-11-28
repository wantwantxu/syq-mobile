import 'package:flutter/material.dart';
import '../app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class WarningPage extends StatelessWidget {
  const WarningPage({super.key});

  static const _levels = ['ALL', '红色', '橙色', '黄色', '蓝色'];
  static const _types = ['ALL', '暴雨预警', '雨量预警', '河道水位预警', '河道流量预警', '洪水预报预警', '水库超汛限预警', '山洪风险预警', '工程安全预警', '设备异常预警'];

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;
    final list = app.data.warningFor(app.regionFilter).where((w) {
      if (app.warnLevel != 'ALL' && w['level'] != app.warnLevel) return false;
      if (app.warnType != 'ALL' && w['type'] != app.warnType) return false;
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        AnimatedIn(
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
        if (list.isEmpty)
          PCard(child: Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Center(child: Text('当前筛选条件下暂无预警记录', style: TextStyle(fontSize: 12, color: c.muted))))),
        for (var i = 0; i < list.length; i++)
          AnimatedIn(
            index: i + 1,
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
      ],
    );
  }
}
