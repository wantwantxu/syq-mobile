import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../app_state.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final _searchCtrl = TextEditingController();
  double _startZoom = 1;

  static const _layerDefs = [
    ('rain', '雨量站'),
    ('water', '水文站'),
    ('reservoir', '水库'),
    ('gate', '闸坝'),
    ('video', '视频点'),
    ('river', '河道水系'),
    ('floodZone', '重点防汛区'),
    ('warningOnly', '仅预警/超警'),
  ];
  static const _periods = ['rain1h', 'rain3h', 'rain6h', 'rain24h', 'rain72h'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;
    if (app.pendingFocusId != null) {
      app.selectedId = app.pendingFocusId;
      app.pendingFocusId = null;
    }
    if (_searchCtrl.text != app.mapSearch) {
      _searchCtrl.text = app.mapSearch;
    }
    final entities = app.data.mapEntities(app.regionFilter, app.layers, app.mapBasin, app.mapSearch);
    MapEntity? selected;
    for (final e in entities) {
      if (e.id == app.selectedId) {
        selected = e;
        break;
      }
    }

    return Column(
      children: [
        Container(
          color: c.card,
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SearchBox(
                      controller: _searchCtrl,
                      hint: '搜索站名/站码/河道...',
                      onChanged: (v) {
                        app.mapSearch = v;
                        app.notify();
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  MiniSelect(
                    value: app.mapBasin,
                    items: const [Opt('ALL', '全部流域'), Opt('湘江流域', '湘江流域'), Opt('资水流域', '资水流域'), Opt('沅江流域', '沅江流域'), Opt('澧水流域', '澧水流域')],
                    onChanged: (v) {
                      app.mapBasin = v;
                      app.notify();
                    },
                    width: 88,
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () {
                      app.showList = !app.showList;
                      app.notify();
                    },
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: app.showList ? c.primaryLight : c.sub,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: app.showList ? c.primaryLight : c.border),
                      ),
                      child: Text('列表联动',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: app.showList ? Colors.white : c.textSub)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              SizedBox(
                height: 27,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final d in _layerDefs)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: GestureDetector(
                          onTap: () {
                            app.layers[d.$1] = !(app.layers[d.$1] ?? true);
                            app.notify();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: (app.layers[d.$1] ?? true) ? c.primaryLight : c.card,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: (app.layers[d.$1] ?? true) ? c.primaryLight : c.border),
                            ),
                            child: Text(d.$2,
                                style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                    color: (app.layers[d.$1] ?? true) ? Colors.white : c.textSub)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 7),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(builder: (context, cons) {
            final size = Size(cons.maxWidth, cons.maxHeight);
            return Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onScaleStart: (_) => _startZoom = app.zoom,
                    onScaleUpdate: (d) {
                      app.zoom = (_startZoom * d.scale).clamp(0.7, 3.2);
                      app.offX += d.focalPointDelta.dx;
                      app.offY += d.focalPointDelta.dy;
                      app.notify();
                    },
                    onTapUp: (d) {
                      MapEntity? hit;
                      var minD = 22.0;
                      for (final e in entities) {
                        final p = _geoToScreen(e.lon, e.lat, size, app.zoom, app.offX, app.offY);
                        final dist = (p - d.localPosition).distance;
                        if (dist < minD) {
                          minD = dist;
                          hit = e;
                        }
                      }
                      if (hit != null) {
                        app.selectedId = hit.id;
                        app.notify();
                      } else {
                        app.selectedId = null;
                        if (app.showIsoline) {
                          final geo = _screenToGeo(d.localPosition, size, app.zoom, app.offX, app.offY);
                          final est = DataCenter.idwRain(geo.$1, geo.$2, app.isolinePeriod);
                          if (est >= 1) {
                            app.toast('空间插值查询 (${geo.$1.toStringAsFixed(2)}°E, ${geo.$2.toStringAsFixed(2)}°N)：'
                                '${app.isolinePeriod.replaceAll('rain', '')}累计估算雨量 ${est.toStringAsFixed(1)} mm（演示插值）');
                          }
                        }
                        app.notify();
                      }
                    },
                    child: RepaintBoundary(
                      child: CustomPaint(
                        size: size,
                        painter: _MapPainter(
                          app: app,
                          size: size,
                          entities: entities,
                          dark: app.dark,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 8,
                  top: 8,
                  child: _isolinePanel(context, app, c),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: _rightControls(context, app, c),
                ),
                if (app.showLegend && selected == null)
                  Positioned(left: 8, bottom: 8, child: _legend(c)),
                if (selected != null)
                  Positioned(
                    left: 8,
                    right: 8,
                    bottom: 8,
                    child: _bottomSheet(context, app, c, selected, entities),
                  ),
              ],
            );
          }),
        ),
        if (app.showList)
          Container(
            height: 200,
            color: c.card,
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
            child: ListView(
              children: [
                if (entities.isEmpty) const EmptyHint('无匹配测站'),
                for (final e in entities)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      app.selectedId = e.id;
                      app.notify();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                      decoration: BoxDecoration(
                        color: app.selectedId == e.id ? c.blueBg : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border(bottom: BorderSide(color: c.border, width: 0.6)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: TextStyle(fontSize: 12, color: c.textMain),
                                children: [
                                  TextSpan(text: e.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  TextSpan(text: '  ${e.area}', style: TextStyle(fontSize: 10.5, color: c.muted)),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(e.valText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right,
                                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: e.isAbnormal ? c.redWarn : c.primaryLight)),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _isolinePanel(BuildContext context, AppState app, Pal c) {
    final periods = {'rain1h': '1h', 'rain3h': '3h', 'rain6h': '6h', 'rain24h': '24h', 'rain72h': '72h'};
    return Container(
      width: 232,
      padding: const EdgeInsets.fromLTRB(9, 7, 9, 8),
      decoration: BoxDecoration(
        color: c.card.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.grain_rounded, size: 13, color: c.primaryLight),
              const SizedBox(width: 3),
              Expanded(
                child: Text('降雨等值面/等值线', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: c.primaryLight), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              Tag('IDW', fg: c.blueWarn, bg: c.blueBg, size: 8.5, padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1)),
              const SizedBox(width: 2),
              Transform.scale(
                scale: 0.62,
                child: Switch(value: app.showIsoline, onChanged: (v) {
                  app.showIsoline = v;
                  app.notify();
                }),
              ),
            ],
          ),
          if (app.showIsoline) ...[
            const SizedBox(height: 2),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final p in _periods)
                  GestureDetector(
                    onTap: () {
                      app.isolinePeriod = p;
                      app.notify();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: app.isolinePeriod == p ? c.primaryLight : c.sub,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: app.isolinePeriod == p ? c.primaryLight : c.border),
                      ),
                      child: Text(periods[p]!,
                          style: TextStyle(fontSize: 9.5, color: app.isolinePeriod == p ? Colors.white : c.textSub)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text('透明度 ${(app.alpha * 100).round()}%', style: TextStyle(fontSize: 9, color: c.textSub)),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 2,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                      overlayShape: SliderComponentShape.noOverlay,
                    ),
                    child: Slider(
                      value: app.alpha,
                      min: 0.15,
                      max: 0.85,
                      onChanged: (v) {
                        app.alpha = v;
                        app.notify();
                      },
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    app.showContour = !app.showContour;
                    app.notify();
                  },
                  child: Row(
                    children: [
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: Checkbox(
                          value: app.showContour,
                          onChanged: (v) {
                            app.showContour = v ?? false;
                            app.notify();
                          },
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          side: BorderSide(color: c.muted, width: 1.2),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Text('等值线', style: TextStyle(fontSize: 9, color: c.textSub)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _rightControls(BuildContext context, AppState app, Pal c) {
    Widget btn(String text, VoidCallback onTap, {bool active = false, double size = 11}) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 30,
          margin: const EdgeInsets.only(bottom: 5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? c.primaryLight : c.card.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: active ? c.primaryLight : c.border),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 6, offset: const Offset(0, 2))],
          ),
          child: Text(text, style: TextStyle(fontSize: size, fontWeight: FontWeight.w700, color: active ? Colors.white : c.textSub)),
        ),
      );
    }

    return Column(
      children: [
        btn('+', () {
          app.zoom = (app.zoom * 1.22).clamp(0.7, 3.2);
          app.notify();
        }, size: 17),
        btn('−', () {
          app.zoom = (app.zoom * 0.82).clamp(0.7, 3.2);
          app.notify();
        }, size: 17),
        btn('复位', () {
          app.zoom = 1;
          app.offX = 0;
          app.offY = 0;
          app.notify();
        }, size: 10),
        btn('图例', () {
          app.showLegend = !app.showLegend;
          app.notify();
        }, active: app.showLegend, size: 10),
        btn('全屏', () {
          app.mapFullscreen = !app.mapFullscreen;
          app.notify();
        }, active: app.mapFullscreen, size: 10),
      ],
    );
  }

  Widget _legend(Pal c) {
    Widget swatch(Color color, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 9, height: 9, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 3),
            Text(label, style: TextStyle(fontSize: 9, color: c.textSub)),
          ],
        );
    return Container(
      width: 216,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: c.card.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: c.border),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('降雨等值面分级 (mm)', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: c.textMain)),
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 3, children: [
            swatch(const Color(0xFFA6F28F), '≥5'),
            swatch(const Color(0xFF3DB83D), '≥10'),
            swatch(const Color(0xFF61B8FF), '≥25'),
            swatch(const Color(0xFF0000FF), '≥50'),
            swatch(const Color(0xFFFA00FA), '≥100'),
            swatch(const Color(0xFF800040), '≥250'),
          ]),
          const SizedBox(height: 5),
          Text('测站与工程图例', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: c.textMain)),
          const SizedBox(height: 3),
          Wrap(spacing: 8, runSpacing: 3, children: [
            Text('● 雨量站', style: TextStyle(fontSize: 9, color: c.textSub)),
            Text('▲ 水文站', style: TextStyle(fontSize: 9, color: c.textSub)),
            Text('◆ 水库', style: TextStyle(fontSize: 9, color: c.textSub)),
            Text('■ 闸坝/视频', style: TextStyle(fontSize: 9, color: c.textSub)),
            Text('● 超警/红色', style: TextStyle(fontSize: 9, color: c.redWarn)),
          ]),
        ],
      ),
    );
  }

  Widget _bottomSheet(BuildContext context, AppState app, Pal c, MapEntity e, List<MapEntity> entities) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 14, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(fontSize: 13.5, color: c.textMain),
                    children: [
                      TextSpan(text: e.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      const TextSpan(text: '  '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Tag.status(c, e.status, size: 10),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () {
                  app.selectedId = null;
                  app.notify();
                },
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(border: Border.all(color: c.border), borderRadius: BorderRadius.circular(6)),
                  child: Icon(Icons.close_rounded, size: 14, color: c.textSub),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text('所属范围：${e.area} · ${e.basin}', style: TextStyle(fontSize: 10.5, color: c.textSub)),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.textMain),
              children: [
                TextSpan(text: e.valText),
                TextSpan(text: ' (${e.time})', style: TextStyle(fontWeight: FontWeight.w400, fontSize: 10, color: c.muted)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: PrimaryBtn(e.kind == 'video' ? '查看视频' : '查看详情', height: 30, onTap: () {
                  if (e.kind == 'video') {
                    app.openVideo(e.id);
                  } else {
                    app.openStation(e.id);
                  }
                }),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: PrimaryBtn('关联视频', height: 30, outline: true, onTap: () => app.openVideo()),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: PrimaryBtn('历史过程', height: 30, outline: true, onTap: () {
                  app.jumpHistory(e.id, e.kind == 'video' ? 'rain' : e.kind);
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Offset _geoToScreen(double lon, double lat, Size size, double zoom, double offX, double offY) {
  const minLon = DataCenter.minLon, maxLon = DataCenter.maxLon, minLat = DataCenter.minLat, maxLat = DataCenter.maxLat;
  final nx = (lon - minLon) / (maxLon - minLon);
  final ny = 1 - (lat - minLat) / (maxLat - minLat);
  return Offset(
    size.width / 2 + (nx - 0.5) * size.width * 0.88 * zoom + offX,
    size.height / 2 + (ny - 0.5) * size.height * 0.86 * zoom + offY,
  );
}

(double, double) _screenToGeo(Offset p, Size size, double zoom, double offX, double offY) {
  const minLon = DataCenter.minLon, maxLon = DataCenter.maxLon, minLat = DataCenter.minLat, maxLat = DataCenter.maxLat;
  final nx = ((p.dx - offX - size.width / 2) / (size.width * 0.88 * zoom)) + 0.5;
  final ny = ((p.dy - offY - size.height / 2) / (size.height * 0.86 * zoom)) + 0.5;
  return (minLon + nx * (maxLon - minLon), minLat + (1 - ny) * (maxLat - minLat));
}

Color? _rainColor(double mm, double alpha) {
  if (mm >= 250) return const Color(0xFF800040).withValues(alpha: alpha);
  if (mm >= 100) return const Color(0xFFFA00FA).withValues(alpha: alpha);
  if (mm >= 50) return const Color(0xFF0028FF).withValues(alpha: alpha);
  if (mm >= 25) return const Color(0xFF61B8FF).withValues(alpha: alpha);
  if (mm >= 10) return const Color(0xFF3DB83D).withValues(alpha: alpha);
  if (mm >= 5) return const Color(0xFFA6F28F).withValues(alpha: alpha);
  return null;
}

class _MapPainter extends CustomPainter {
  final AppState app;
  final Size size;
  final List<MapEntity> entities;
  final bool dark;
  _MapPainter({required this.app, required this.size, required this.entities, required this.dark});

  double get zoom => app.zoom;
  double get offX => app.offX;
  double get offY => app.offY;

  Offset p(double lon, double lat) => _geoToScreen(lon, lat, size, zoom, offX, offY);

  @override
  void paint(Canvas canvas, Size sz) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = dark ? const Color(0xFF0F172A) : const Color(0xFFEBF2F7));

    final gridPaint = Paint()
      ..color = dark ? const Color(0x1F94A3B8) : const Color(0x140F4C81)
      ..strokeWidth = 1;
    for (var lon = 109.5; lon <= 114.5; lon += 0.5) {
      canvas.drawLine(p(lon, 25.5), p(lon, 30.2), gridPaint);
    }
    for (var lat = 26.0; lat <= 30.0; lat += 0.5) {
      canvas.drawLine(p(109.2, lat), p(114.6, lat), gridPaint);
    }

    final boundary = <List<double>>[
      [110.1, 29.9], [111.8, 29.8], [113.4, 29.6], [114.3, 28.8], [114.1, 27.4],
      [113.7, 25.8], [111.9, 25.7], [110.8, 26.3], [109.5, 27.1], [109.4, 28.9], [110.1, 29.9],
    ];
    final bpath = Path();
    for (var i = 0; i < boundary.length; i++) {
      final pt = p(boundary[i][0], boundary[i][1]);
      if (i == 0) {
        bpath.moveTo(pt.dx, pt.dy);
      } else {
        bpath.lineTo(pt.dx, pt.dy);
      }
    }
    bpath.close();
    canvas.drawPath(bpath, Paint()..color = dark ? const Color(0xFF162238) : const Color(0xFFF8FAFC));
    canvas.drawPath(
      bpath,
      Paint()
        ..color = dark ? const Color(0xFF334155) : const Color(0xFF94A3B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    if (app.showIsoline) {
      _paintIsoline(canvas, w, h);
    }

    if (app.layers['floodZone'] ?? true) {
      final fz = p(113.72, 28.68);
      final radius = 38 * zoom;
      canvas.drawCircle(fz, radius, Paint()..color = const Color(0xFFDC2626).withValues(alpha: 0.12));
      final dashPaint = Paint()
        ..color = const Color(0xFFDC2626)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;
      const segs = 14;
      for (var i = 0; i < segs; i++) {
        final a0 = i * 2 * math.pi / segs;
        final a1 = a0 + 2 * math.pi / segs * 0.62;
        canvas.drawArc(Rect.fromCircle(center: fz, radius: radius), a0, a1 - a0, false, dashPaint);
      }
      final tp = _text('平江重点防汛警戒区', const Color(0xFFDC2626), 9.5, bold: true);
      tp.paint(canvas, Offset(fz.dx - 42, fz.dy - radius - tp.height - 2));
    }

    if (app.layers['river'] ?? true) {
      final riverPaint = Paint()
        ..color = const Color(0xFF38BDF8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (final pts in DataCenter.riverLines.values) {
        final path = Path();
        for (var i = 0; i < pts.length; i++) {
          final pt = p(pts[i][0], pts[i][1]);
          if (i == 0) {
            path.moveTo(pt.dx, pt.dy);
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        }
        canvas.drawPath(path, riverPaint);
      }
    }

    for (final e in entities) {
      final pos = p(e.lon, e.lat);
      if (pos.dx < -40 || pos.dx > w + 40 || pos.dy < -40 || pos.dy > h + 40) continue;
      final isSelected = app.selectedId == e.id;
      final color = e.isAbnormal
          ? const Color(0xFFDC2626)
          : e.kind == 'reservoir'
              ? const Color(0xFF0284C7)
              : e.kind == 'video'
                  ? const Color(0xFF7C3AED)
                  : const Color(0xFF10B981);
      if (isSelected || e.isAbnormal) {
        canvas.drawCircle(pos, isSelected ? 15 : 11, Paint()..color = (e.isAbnormal ? const Color(0xFFDC2626) : const Color(0xFF1677FF)).withValues(alpha: 0.22));
      }
      final fill = Paint()..color = color;
      final stroke = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;
      if (e.kind == 'rain') {
        canvas.drawCircle(pos, 6, fill);
        canvas.drawCircle(pos, 6, stroke);
      } else if (e.kind == 'water') {
        final path = Path()
          ..moveTo(pos.dx, pos.dy - 7)
          ..lineTo(pos.dx + 7, pos.dy + 6)
          ..lineTo(pos.dx - 7, pos.dy + 6)
          ..close();
        canvas.drawPath(path, fill);
        canvas.drawPath(path, stroke);
      } else if (e.kind == 'reservoir') {
        final path = Path()
          ..moveTo(pos.dx, pos.dy - 7)
          ..lineTo(pos.dx + 7, pos.dy)
          ..lineTo(pos.dx, pos.dy + 7)
          ..lineTo(pos.dx - 7, pos.dy)
          ..close();
        canvas.drawPath(path, fill);
        canvas.drawPath(path, stroke);
      } else {
        final rect = Rect.fromCenter(center: pos, width: 11, height: 11);
        canvas.drawRect(rect, fill);
        canvas.drawRect(rect, stroke);
      }
      final label = e.name.replaceAll('雨量站', '').replaceAll('水文站', '');
      final tp = _text(label, dark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B), isSelected ? 10.5 : 9.5, bold: isSelected);
      tp.paint(canvas, Offset(pos.dx + 9, pos.dy + 3 - tp.height / 2));
    }
  }

  void _paintIsoline(Canvas canvas, double w, double h) {
    const cell = 14.0;
    final alpha = app.alpha;
    final cols = (w / cell).ceil();
    final rows = (h / cell).ceil();
    final grid = List.generate(rows + 1, (_) => List.filled(cols + 1, 0.0));
    for (var r = 0; r <= rows; r++) {
      for (var c = 0; c <= cols; c++) {
        final geo = _screenToGeo(Offset(c * cell, r * cell), size, zoom, offX, offY);
        grid[r][c] = DataCenter.idwRain(geo.$1, geo.$2, app.isolinePeriod);
      }
    }
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final val = (grid[r][c] + grid[r][c + 1] + grid[r + 1][c] + grid[r + 1][c + 1]) / 4;
        final fill = _rainColor(val, alpha);
        if (fill != null) {
          canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell + 0.6, cell + 0.6), Paint()..color = fill);
        }
      }
    }
    if (!app.showContour) return;
    const levels = [5.0, 10.0, 25.0, 50.0, 100.0, 250.0];
    for (final lvl in levels) {
      final paint = Paint()
        ..color = lvl >= 100
            ? const Color(0xFF800040)
            : lvl >= 50
                ? const Color(0xFF1D4ED8)
                : const Color(0xFF0F766E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = lvl >= 50 ? 1.5 : 1;
      var labelDrawn = false;
      for (var r = 0; r < rows; r++) {
        for (var c = 0; c < cols; c++) {
          final v0 = grid[r][c], v1 = grid[r][c + 1], v2 = grid[r + 1][c + 1], v3 = grid[r + 1][c];
          final pts = <Offset>[];
          if ((v0 - lvl) * (v1 - lvl) < 0) pts.add(Offset((c + (lvl - v0) / (v1 - v0)) * cell, r * cell));
          if ((v1 - lvl) * (v2 - lvl) < 0) pts.add(Offset((c + 1) * cell, (r + (lvl - v1) / (v2 - v1)) * cell));
          if ((v3 - lvl) * (v2 - lvl) < 0) pts.add(Offset((c + (lvl - v3) / (v2 - v3)) * cell, (r + 1) * cell));
          if ((v0 - lvl) * (v3 - lvl) < 0) pts.add(Offset(c * cell, (r + (lvl - v0) / (v3 - v0)) * cell));
          if (pts.length >= 2) {
            canvas.drawLine(pts[0], pts[1], paint);
            if (!labelDrawn && r > 6 && c > 4) {
              labelDrawn = true;
              final tp = _text('${lvl.round()}mm', dark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A), 8.5, bold: true);
              tp.paint(canvas, pts[0] + const Offset(2, -12));
            }
          }
        }
      }
    }
  }

  TextPainter _text(String text, Color color, double size, {bool bold = false}) {
    return TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontSize: size, color: color, fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: 150);
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) => true;
}
