import 'package:flutter/material.dart';
import '../app_state.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/subpage_shell.dart';

class StationSubpage extends StatelessWidget {
  const StationSubpage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;
    final det = app.data.stationDetail(app.stationCode);
    if (det == null) {
      return SubpageShell(
        title: '测站详情',
        onBack: app.closeStation,
        child: const EmptyHint('未找到该测站信息'),
      );
    }
    final kind = det['kind'] as String;
    final code = app.stationCode;
    final isFav = app.favorites.contains(code);
    final title = kind == 'rain'
        ? (det['data'] as Rain).name
        : kind == 'water'
            ? (det['data'] as Water).name
            : (det['data'] as Res).name;

    final histType = kind == 'rain' ? 'rain' : kind == 'water' ? 'waterLevel' : 'resLevel';
    final hist = app.data.history(histType, code, 1);
    final unit = kind == 'rain' ? 'mm' : 'm';
    final chartColor = kind == 'rain' ? const Color(0xFF2563EB) : kind == 'water' ? const Color(0xFF0EA5E9) : const Color(0xFF10B981);
    final relatedVideo = app.data.videos.where((v) => v['stationCode'] == code).firstOrNull;

    return SubpageShell(
      title: '测站详情 · $title',
      onBack: app.closeStation,
      trailing: GestureDetector(
        onTap: () => app.toggleFavorite(code),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: Icon(isFav ? Icons.star_rounded : Icons.star_border_rounded, size: 17, color: const Color(0xFFFBBF24)),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        children: [
          if (kind == 'rain') ..._rainDetail(app, c, det['data'] as Rain),
          if (kind == 'water') ..._waterDetail(app, c, det['data'] as Water),
          if (kind == 'reservoir') ..._resDetail(app, c, det['data'] as Res),
          PCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardHeader(
                  '近 24 小时${kind == 'rain' ? '降雨量' : kind == 'water' ? '水位' : '库水位'}过程线',
                  trailing: Text(hist.series.isEmpty ? '' : '更新 ${histType == 'rain' ? (det['data'] as Rain).time : kind == 'water' ? (det['data'] as Water).time : (det['data'] as Res).time}',
                      style: TextStyle(fontSize: 10, color: c.muted)),
                ),
                SysLineChart(
                  series: hist.series,
                  color: chartColor,
                  warnLine: hist.warnVal,
                  unit: unit,
                  height: 190,
                ),
                const SizedBox(height: 4),
                Text('提示：点击曲线任意位置可查看该时刻监测值；红色虚线为预警参考阈值。', style: TextStyle(fontSize: 10, color: c.muted)),
              ],
            ),
          ),
          PCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CardHeader('测站基础信息'),
                _infoRow(c, '测站编码', code),
                if (kind == 'rain') ...[
                  _infoRow(c, '所属区县', '${(det['data'] as Rain).area} ${(det['data'] as Rain).county}'),
                  _infoRow(c, '所属流域', (det['data'] as Rain).basin),
                  _infoRow(c, '经纬度', '${(det['data'] as Rain).lon.toStringAsFixed(2)}°E, ${(det['data'] as Rain).lat.toStringAsFixed(2)}°N'),
                  _infoRow(c, '监测要素', '时段降雨量（1h/3h/6h/24h/72h）'),
                ] else if (kind == 'water') ...[
                  _infoRow(c, '所属河流', (det['data'] as Water).river),
                  _infoRow(c, '行政区域', (det['data'] as Water).area),
                  _infoRow(c, '所属流域', (det['data'] as Water).basin),
                  _infoRow(c, '经纬度', '${(det['data'] as Water).lon.toStringAsFixed(2)}°E, ${(det['data'] as Water).lat.toStringAsFixed(2)}°N'),
                ] else ...[
                  _infoRow(c, '行政区域', (det['data'] as Res).area),
                  _infoRow(c, '所属流域', (det['data'] as Res).basin),
                  _infoRow(c, '经纬度', '${(det['data'] as Res).lon.toStringAsFixed(2)}°E, ${(det['data'] as Res).lat.toStringAsFixed(2)}°N'),
                  _infoRow(c, '工程类型', '大型水库（土石坝）'),
                ],
              ],
            ),
          ),
          PCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CardHeader('快捷业务操作'),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryBtn('地图定位', outline: true, onTap: () {
                        app.closeStation();
                        app.focusStationOnMap(code);
                      }),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: PrimaryBtn('历史查询', outline: true, onTap: () {
                        app.closeStation();
                        app.jumpHistory(code, kind);
                      }),
                    ),
                    if (relatedVideo != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: PrimaryBtn('查看视频', onTap: () {
                          app.closeStation();
                          app.openVideo(relatedVideo['id']);
                        }),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _infoRow(Pal c, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: RichText(
        text: TextSpan(
          style: TextStyle(fontSize: 11.5, color: c.textSub, height: 1.5),
          children: [
            TextSpan(text: '$label：', style: TextStyle(color: c.muted)),
            TextSpan(text: value, style: TextStyle(color: c.textMain, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  List<Widget> _rainDetail(AppState app, Pal c, Rain r) {
    return [
      PCard(
        borderLeft: c.levelColor(r.status == '暴雨红色' ? '红色' : r.status == '暴雨橙色' ? '橙色' : r.status == '暴雨黄色' ? '黄色' : '蓝色'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(r.name, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: c.textMain))),
                Tag.status(c, r.status),
              ],
            ),
            const SizedBox(height: 3),
            Text('${r.area}${r.county} · ${r.basin} · ${r.code}', style: TextStyle(fontSize: 11, color: c.textSub)),
            const SizedBox(height: 10),
            KpiGrid(
              columns: 5,
              cells: [
                KpiCell(value: r.r1.toString(), unit: 'mm', label: '近1小时', color: c.primaryLight, bg: c.blueBg),
                KpiCell(value: r.r3.toString(), unit: 'mm', label: '近3小时', color: c.primaryLight, bg: c.blueBg),
                KpiCell(value: r.r6.toString(), unit: 'mm', label: '近6小时', color: c.yellowWarn, bg: c.yellowBg),
                KpiCell(value: r.r24.toString(), unit: 'mm', label: '近24小时', color: c.orangeWarn, bg: c.orangeBg),
                KpiCell(value: r.r72.toString(), unit: 'mm', label: '近72小时', color: c.redWarn, bg: c.redBg),
              ],
            ),
            const SizedBox(height: 8),
            Text('数据时间：2026-11-28 ${r.time} · 遥测终端（4G/北斗双信道）', style: TextStyle(fontSize: 10.5, color: c.muted)),
          ],
        ),
      ),
    ];
  }

  List<Widget> _waterDetail(AppState app, Pal c, Water w) {
    final overWarn = w.exceed > 0;
    return [
      PCard(
        borderLeft: c.warnClass(w.status),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('${w.river} · ${w.name}', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: c.textMain))),
                Tag.status(c, w.status),
              ],
            ),
            const SizedBox(height: 3),
            Text('${w.area} · ${w.basin} · ${w.code}', style: TextStyle(fontSize: 11, color: c.textSub)),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(w.level.toStringAsFixed(2), style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: overWarn ? c.redWarn : c.primaryLight, height: 1.1)),
                Padding(
                  padding: const EdgeInsets.only(left: 3, bottom: 4),
                  child: Text('m', style: TextStyle(fontSize: 13, color: c.textSub)),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('${w.trend} ${w.rate}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: w.trend == '回落' ? c.normal : c.orangeWarn)),
                ),
                const Spacer(),
                if (overWarn)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Tag('超警 ${w.exceed.toStringAsFixed(2)}m', fg: Colors.white, bg: c.redWarn, size: 10.5),
                  ),
              ],
            ),
            const SizedBox(height: 9),
            KpiGrid(
              columns: 4,
              cells: [
                KpiCell(value: w.warn.toStringAsFixed(2), unit: 'm', label: '警戒水位', color: c.yellowWarn, bg: c.yellowBg),
                KpiCell(value: w.guarantee.toStringAsFixed(2), unit: 'm', label: '保证水位', color: c.redWarn, bg: c.redBg),
                KpiCell(value: w.flow.toString(), unit: 'm³/s', label: '实时流量', color: c.primaryLight, bg: c.blueBg),
                KpiCell(value: w.exceedHours, unit: '', label: '超警历时', color: c.orangeWarn, bg: c.orangeBg),
              ],
            ),
            const SizedBox(height: 8),
            Text('数据时间：2026-11-28 ${w.time} · 测站类型：河道水文站', style: TextStyle(fontSize: 10.5, color: c.muted)),
          ],
        ),
      ),
    ];
  }

  List<Widget> _resDetail(AppState app, Pal c, Res r) {
    final over = r.status == '超汛限';
    return [
      PCard(
        borderLeft: c.warnClass(r.status),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(r.name, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: c.textMain))),
                Tag.status(c, r.status),
              ],
            ),
            const SizedBox(height: 3),
            Text('${r.area} · ${r.basin} · ${r.code} · 大型水库', style: TextStyle(fontSize: 11, color: c.textSub)),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(r.level.toStringAsFixed(2), style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: over ? c.redWarn : c.primaryLight, height: 1.1)),
                Padding(
                  padding: const EdgeInsets.only(left: 3, bottom: 4),
                  child: Text('m', style: TextStyle(fontSize: 13, color: c.textSub)),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('当前库容 ${r.storage} 亿m³', style: TextStyle(fontSize: 11.5, color: c.textSub)),
                ),
                const Spacer(),
                if (over)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Tag('超汛限 ${(r.level - r.floodLimit).toStringAsFixed(2)}m', fg: Colors.white, bg: c.redWarn, size: 10.5),
                  ),
              ],
            ),
            const SizedBox(height: 9),
            KpiGrid(
              columns: 4,
              cells: [
                KpiCell(value: r.floodLimit.toStringAsFixed(2), unit: 'm', label: '汛限水位', color: c.orangeWarn, bg: c.orangeBg),
                KpiCell(value: r.normal.toStringAsFixed(2), unit: 'm', label: '正常蓄水位', color: c.yellowWarn, bg: c.yellowBg),
                KpiCell(value: r.inflow.toString(), unit: 'm³/s', label: '入库流量', color: c.primaryLight, bg: c.blueBg),
                KpiCell(value: r.outflow.toString(), unit: 'm³/s', label: '出库流量', color: c.normal, bg: c.normalBg),
              ],
            ),
            const SizedBox(height: 8),
            Text('数据时间：2026-11-28 ${r.time} · 库水位由坝前水位计自动采集', style: TextStyle(fontSize: 10.5, color: c.muted)),
          ],
        ),
      ),
    ];
  }
}
