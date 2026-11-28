import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app_state.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/subpage_shell.dart';

class WarningDetailSubpage extends StatefulWidget {
  const WarningDetailSubpage({super.key});

  @override
  State<WarningDetailSubpage> createState() => _WarningDetailSubpageState();
}

class _WarningDetailSubpageState extends State<WarningDetailSubpage> {
  final _noteCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;
    final w = app.data.warningById(app.warningId);
    if (w == null) {
      return SubpageShell(title: '预警详情', onBack: app.closeWarningDetail, child: const EmptyHint('未找到该预警信息'));
    }
    final level = w['level'] as String;
    final levelColor = c.levelColor(level);
    final levelBg = c.levelBg(level);
    final acked = w['ack'] as bool;
    final code = w['stationCode'] as String;
    final det = app.data.stationDetail(code);
    final histType = det == null
        ? null
        : det['kind'] == 'rain'
            ? 'rain'
            : det['kind'] == 'water'
                ? 'waterLevel'
                : 'resLevel';
    final hist = histType == null ? null : app.data.history(histType, code, 1);

    return SubpageShell(
      title: '预警详情 · ${w['id']}',
      onBack: app.closeWarningDetail,
      trailing: WhiteBadge('${level}预警'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        children: [
          PCard(
            borderTop: levelColor,
            padding: const EdgeInsets.fromLTRB(13, 12, 13, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: [
                    Tag('${level}预警', fg: levelColor, bg: levelBg),
                    Tag(w['type'], fg: c.blueWarn, bg: c.blueBg),
                    Tag(acked ? '已签收' : '待签收', fg: acked ? c.normal : c.orangeWarn, bg: acked ? c.normalBg : c.orangeBg),
                  ],
                ),
                const SizedBox(height: 8),
                Text(w['title'], style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: c.textMain, height: 1.35)),
                const SizedBox(height: 9),
                _row(c, '预警对象', w['target']),
                _row(c, '当前监测值', w['current'], color: levelColor, bold: true),
                _row(c, '预警阈值', w['threshold']),
                _row(c, '发布单位', w['publisher']),
                _row(c, '发布时间', w['time']),
                _row(c, '处置状态', w['status'], color: levelColor),
              ],
            ),
          ),
          PCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CardHeader('预警研判依据'),
                Text(w['reason'], style: TextStyle(fontSize: 12, color: c.textSub, height: 1.7)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: c.sub, borderRadius: BorderRadius.circular(8)),
                  child: Text('关联测站：${w['stationName']}（$code）',
                      style: TextStyle(fontSize: 11, color: c.muted)),
                ),
              ],
            ),
          ),
          if (hist != null)
            PCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CardHeader('关联测站 24 小时过程线'),
                  SysLineChart(
                    series: hist.series,
                    color: levelColor,
                    warnLine: hist.warnVal,
                    unit: histType == 'rain' ? 'mm' : 'm',
                    height: 175,
                  ),
                ],
              ),
            ),
          PCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CardHeader('联动处置操作'),
                Row(
                  children: [
                    _action(c, Icons.my_location_rounded, '地图定位', () {
                      app.closeWarningDetail();
                      app.focusStationOnMap(code);
                    }),
                    _action(c, Icons.videocam_rounded, '关联视频', () {
                      app.openVideo(w['videoId'] as String?);
                    }),
                    _action(c, Icons.description_rounded, '关联预案', () {
                      app.openPlan(w['planId'] as String?);
                    }),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _action(c, Icons.history_rounded, '历史查询', () {
                      app.closeWarningDetail();
                      app.jumpHistory(code, det?['kind'] as String? ?? 'rain');
                    }),
                    _action(c, Icons.share_rounded, '分享预警', () {
                      Clipboard.setData(ClipboardData(
                        text: '【${level}预警】${w['title']}\n对象：${w['target']}\n当前：${w['current']}（阈值 ${w['threshold']}）\n发布：${w['publisher']} ${w['time']}',
                      ));
                      app.toast('预警摘要已复制，可粘贴至值班工作群');
                    }),
                    _action(c, Icons.support_agent_rounded, '联系值班', () {
                      app.toast('正在呼叫省水文值班室：0731-85483110');
                    }),
                  ],
                ),
              ],
            ),
          ),
          PCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CardHeader('值班签收与处置记录'),
                if (acked)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: c.normalBg, borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_rounded, size: 16, color: c.normal),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('该预警已由值班长陈建国签收，处置措施已记录。',
                              style: TextStyle(fontSize: 11.5, color: c.normal, height: 1.5)),
                        ),
                      ],
                    ),
                  )
                else ...[
                  TextField(
                    controller: _noteCtrl,
                    maxLines: 3,
                    style: TextStyle(fontSize: 12, color: c.textMain),
                    decoration: const InputDecoration(hintText: '请输入处置说明（不少于5个字），如：已通知平江县防办并落实转移叫应...'),
                  ),
                  const SizedBox(height: 8),
                  PrimaryBtn(
                    _submitting ? '正在提交...' : '确认签收并提交处置记录',
                    onTap: () {
                      if (_submitting) return;
                      final note = _noteCtrl.text.trim();
                      if (note.length < 5) {
                        app.toast('请输入不少于5个字的处置说明');
                        return;
                      }
                      setState(() => _submitting = true);
                      app.data.warningById(w['id'] as String)?['ack'] = true;
                      w['status'] = '生效中 · 已签收';
                      Future.delayed(const Duration(milliseconds: 500), () {
                        if (!mounted) return;
                        setState(() => _submitting = false);
                        app.toast('预警签收成功，处置记录已同步至值班日志');
                        app.notify();
                      });
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _row(Pal c, String label, String value, {Color? color, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 76, child: Text('$label：', style: TextStyle(fontSize: 11.5, color: c.muted))),
          Expanded(
            child: Text(value,
                style: TextStyle(
                    fontSize: 11.5,
                    color: color ?? c.textMain,
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                    height: 1.5)),
          ),
        ],
      ),
    );
  }

  static Widget _action(Pal c, IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: c.blueBg, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 19, color: c.primaryLight),
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 10.5, color: c.textSub)),
          ],
        ),
      ),
    );
  }
}
