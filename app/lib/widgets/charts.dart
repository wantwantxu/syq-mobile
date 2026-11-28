import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../app_state.dart';
import '../data.dart';

String _fmtVal(double v) {
  if (v.abs() >= 10000) return (v / 1000).toStringAsFixed(1);
  if (v.abs() >= 1000) return (v / 1000).toStringAsFixed(1);
  if (v.abs() >= 100) return v.toStringAsFixed(0);
  return v.toStringAsFixed(1);
}

TextPainter _tp(String text, Color color, double size, {FontWeight weight = FontWeight.w400, double maxWidth = 100}) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: TextStyle(fontSize: size, color: color, fontWeight: weight)),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);
  return tp;
}

void _dashLine(Canvas canvas, Offset a, Offset b, Paint paint, {double dash = 4, double gap = 3}) {
  final total = (b - a).distance;
  if (total <= 0) return;
  final dir = (b - a) / total;
  var d = 0.0;
  while (d < total) {
    final start = a + dir * d;
    final end = a + dir * math.min(d + dash, total);
    canvas.drawLine(start, end, paint);
    d += dash + gap;
  }
}

class SysLineChart extends StatefulWidget {
  final List<HistPoint> series;
  final Color color;
  final double? warnLine;
  final List<HistPoint>? compare;
  final String unit;
  final double height;
  final ValueChanged<HistPoint>? onPointTap;
  final bool showTooltip;
  const SysLineChart({
    super.key,
    required this.series,
    required this.color,
    this.warnLine,
    this.compare,
    this.unit = '',
    this.height = 180,
    this.onPointTap,
    this.showTooltip = true,
  });

  @override
  State<SysLineChart> createState() => _SysLineChartState();
}

class _SysLineChartState extends State<SysLineChart> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      const left = 36.0, right = 10.0, top = 14.0, bottom = 22.0;
      final plotW = w - left - right;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) {
          if (plotW <= 0 || widget.series.isEmpty) return;
          final idx = ((d.localPosition.dx - left) / plotW * (widget.series.length - 1)).round().clamp(0, widget.series.length - 1);
          setState(() => _selected = idx);
          widget.onPointTap?.call(widget.series[idx]);
        },
        child: SizedBox(
          height: widget.height,
          width: w,
          child: CustomPaint(
            painter: _LinePainter(
              series: widget.series,
              compare: widget.compare,
              color: widget.color,
              warnLine: widget.warnLine,
              unit: widget.unit,
              selected: _selected,
              gridColor: c.dark ? const Color(0xFF26334D) : const Color(0xFFE2E8F0),
              textColor: c.muted,
              mainText: c.textMain,
              cardColor: c.card,
              warnColor: c.redWarn,
              compareColor: c.muted,
              showTooltip: widget.showTooltip,
            ),
          ),
        ),
      );
    });
  }
}

class _LinePainter extends CustomPainter {
  final List<HistPoint> series;
  final List<HistPoint>? compare;
  final Color color;
  final double? warnLine;
  final String unit;
  final int? selected;
  final Color gridColor;
  final Color textColor;
  final Color mainText;
  final Color cardColor;
  final Color warnColor;
  final Color compareColor;
  final bool showTooltip;

  _LinePainter({
    required this.series,
    required this.compare,
    required this.color,
    required this.warnLine,
    required this.unit,
    required this.selected,
    required this.gridColor,
    required this.textColor,
    required this.mainText,
    required this.cardColor,
    required this.warnColor,
    required this.compareColor,
    required this.showTooltip,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const left = 36.0, right = 10.0, top = 14.0, bottom = 22.0;
    final plotW = size.width - left - right;
    final plotH = size.height - top - bottom;
    if (plotW <= 0 || plotH <= 0 || series.isEmpty) return;
    final plotRect = Rect.fromLTWH(left, top, plotW, plotH);

    final vals = <double>[
      for (final p in series) if (p.value != null) p.value!,
      for (final p in compare ?? const <HistPoint>[]) if (p.value != null) p.value!,
      if (warnLine != null) warnLine!,
    ];
    if (vals.isEmpty) return;
    var minV = vals.reduce(math.min);
    var maxV = vals.reduce(math.max);
    if ((maxV - minV).abs() < 0.001) {
      maxV += 1;
      minV -= 1;
    }
    final pad = (maxV - minV) * 0.12;
    minV -= pad;
    maxV += pad;

    double xAt(int i) => series.length <= 1 ? left : left + plotW * i / (series.length - 1);
    double yAt(double v) => top + plotH * (1 - (v - minV) / (maxV - minV));

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = top + plotH * i / 3;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), gridPaint);
      final v = maxV - (maxV - minV) * i / 3;
      final tp = _tp(_fmtVal(v), textColor, 8.5);
      tp.paint(canvas, Offset(left - 4 - tp.width, y - tp.height / 2));
    }

    final labelIndexes = {0, (series.length - 1) ~/ 2, series.length - 1};
    for (final i in labelIndexes) {
      final tp = _tp(series[i].time, textColor, 8.5, maxWidth: 60);
      var dx = xAt(i) - tp.width / 2;
      dx = dx.clamp(left, size.width - right - tp.width);
      tp.paint(canvas, Offset(dx, top + plotH + 5));
    }

    if (warnLine != null) {
      final wy = yAt(warnLine!);
      if (wy >= top - 2 && wy <= top + plotH + 2) {
        final wp = Paint()
          ..color = warnColor.withValues(alpha: 0.8)
          ..strokeWidth = 1.1;
        _dashLine(canvas, Offset(left, wy), Offset(size.width - right, wy), wp);
        final tp = _tp('警 ${warnLine!.toStringAsFixed(2)}', warnColor, 8.5);
        tp.paint(canvas, Offset(size.width - right - tp.width, wy - tp.height - 1));
      }
    }

    void drawSeries(List<HistPoint> data, Color col, bool isMain) {
      var segment = <Offset>[];
      final segments = <List<Offset>>[];
      for (var i = 0; i < data.length; i++) {
        final v = data[i].value;
        if (v == null) {
          if (segment.length > 1) segments.add(segment);
          segment = <Offset>[];
          continue;
        }
        segment.add(Offset(xAt(i), yAt(v)));
      }
      if (segment.length > 1) segments.add(segment);

      if (isMain && segments.isNotEmpty) {
        final fillPath = Path();
        for (final seg in segments) {
          fillPath.moveTo(seg.first.dx, top + plotH);
          for (final p in seg) {
            fillPath.lineTo(p.dx, p.dy);
          }
          fillPath.lineTo(seg.last.dx, top + plotH);
          fillPath.close();
        }
        final shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [col.withValues(alpha: 0.22), col.withValues(alpha: 0.01)],
        ).createShader(plotRect);
        canvas.drawPath(fillPath, Paint()..shader = shader);
      }

      final linePaint = Paint()
        ..color = col
        ..strokeWidth = isMain ? 1.8 : 1.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      if (!isMain) {
        linePaint.color = color.withValues(alpha: 0.35);
      }
      for (final seg in segments) {
        final path = Path()..moveTo(seg.first.dx, seg.first.dy);
        for (var k = 1; k < seg.length; k++) {
          path.lineTo(seg[k].dx, seg[k].dy);
        }
        canvas.drawPath(path, linePaint);
      }

      if (isMain) {
        for (var i = 0; i < data.length; i++) {
          final v = data[i].value;
          if (v == null) continue;
          final p = Offset(xAt(i), yAt(v));
          canvas.drawCircle(p, 2.2, Paint()..color = cardColor);
          canvas.drawCircle(p, 1.4, Paint()..color = col);
        }
        for (var i = 0; i < data.length; i++) {
          if (!data[i].missing) continue;
          final x = xAt(i);
          final mp = Paint()
            ..color = warnColor.withValues(alpha: 0.65)
            ..strokeWidth = 1;
          _dashLine(canvas, Offset(x, top), Offset(x, top + plotH), mp, dash: 3, gap: 3);
        }
      }
    }

    if (compare != null) drawSeries(compare!, compareColor, false);
    drawSeries(series, color, true);

    if (selected != null && selected! < series.length) {
      final i = selected!;
      final x = xAt(i);
      canvas.drawLine(Offset(x, top), Offset(x, top + plotH),
          Paint()
            ..color = color.withValues(alpha: 0.4)
            ..strokeWidth = 1);
      final v = series[i].value;
      if (v != null) {
        final y = yAt(v);
        canvas.drawCircle(Offset(x, y), 4.5, Paint()..color = color.withValues(alpha: 0.25));
        canvas.drawCircle(Offset(x, y), 2.6, Paint()..color = color);
      }
      if (showTooltip) {
        final label = series[i].missing ? '${series[i].time} 缺测' : '${series[i].time}  ${v!.toStringAsFixed(v.abs() >= 100 ? 0 : 2)}$unit';
        final tp = _tp(label, Colors.white, 9.5, weight: FontWeight.w600);
        final boxW = tp.width + 12;
        final boxH = tp.height + 8;
        var bx = x - boxW / 2;
        bx = bx.clamp(left, size.width - right - boxW);
        final by = top + 2.0;
        final rr = RRect.fromRectAndRadius(Rect.fromLTWH(bx, by, boxW, boxH), const Radius.circular(5));
        canvas.drawRRect(rr, Paint()..color = const Color(0xE60F172A));
        tp.paint(canvas, Offset(bx + 6, by + 4));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) =>
      old.series != series || old.selected != selected || old.color != color || old.warnLine != warnLine;
}

class BarDatum {
  final String label;
  final double value;
  const BarDatum(this.label, this.value);
}

class SysBarChart extends StatelessWidget {
  final List<BarDatum> items;
  final Color color;
  final double height;
  const SysBarChart({super.key, required this.items, required this.color, this.height = 180});

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _BarPainter(
          items: items,
          color: color,
          gridColor: c.dark ? const Color(0xFF26334D) : const Color(0xFFE2E8F0),
          textColor: c.muted,
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  final List<BarDatum> items;
  final Color color;
  final Color gridColor;
  final Color textColor;
  _BarPainter({required this.items, required this.color, required this.gridColor, required this.textColor});

  @override
  void paint(Canvas canvas, Size size) {
    const left = 34.0, right = 8.0, top = 18.0, bottom = 24.0;
    final plotW = size.width - left - right;
    final plotH = size.height - top - bottom;
    if (items.isEmpty || plotW <= 0) return;
    final maxV = items.map((e) => e.value).reduce(math.max);
    final upper = maxV <= 0 ? 1.0 : maxV * 1.18;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = top + plotH * i / 3;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), gridPaint);
      final v = upper * (1 - i / 3);
      final tp = _tp(_fmtVal(v), textColor, 8.5);
      tp.paint(canvas, Offset(left - 4 - tp.width, y - tp.height / 2));
    }

    final slot = plotW / items.length;
    final barW = math.min(slot * 0.52, 26.0);
    for (var i = 0; i < items.length; i++) {
      final it = items[i];
      final h = upper <= 0 ? 0.0 : (it.value / upper) * plotH;
      final x = left + slot * i + slot / 2;
      final rect = Rect.fromLTWH(x - barW / 2, top + plotH - h, barW, h);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(3));
      canvas.drawRRect(
        rrect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color, color.withValues(alpha: 0.55)],
          ).createShader(rect),
      );
      final vt = _tp(_fmtVal(it.value), color, 8.5, weight: FontWeight.w700, maxWidth: slot);
      vt.paint(canvas, Offset(x - vt.width / 2, top + plotH - h - vt.height - 2));
      var label = it.label;
      if (label.length > 5) label = label.substring(0, 5);
      final lt = _tp(label, textColor, 8.5, maxWidth: slot);
      lt.paint(canvas, Offset(x - lt.width / 2, top + plotH + 6));
    }
  }

  @override
  bool shouldRepaint(covariant _BarPainter old) => old.items != items || old.color != color;
}

class DonutSlice {
  final String label;
  final double value;
  final Color color;
  const DonutSlice(this.label, this.value, this.color);
}

class SysDonut extends StatelessWidget {
  final List<DonutSlice> slices;
  final double size;
  const SysDonut({super.key, required this.slices, this.size = 124});

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _DonutPainter(slices: slices, centerColor: c.textMain, subColor: c.muted)),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<DonutSlice> slices;
  final Color centerColor;
  final Color subColor;
  _DonutPainter({required this.slices, required this.centerColor, required this.subColor});

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold<double>(0, (a, s) => a + s.value);
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: size.width / 2 - 9);
    final bg = Paint()
      ..color = subColor.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13;
    canvas.drawCircle(center, size.width / 2 - 9, bg);
    if (total <= 0) return;
    var start = -math.pi / 2;
    for (final s in slices) {
      final sweep = s.value / total * math.pi * 2;
      final paint = Paint()
        ..color = s.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, start + 0.015, math.max(0, sweep - 0.03), false, paint);
      start += sweep;
    }
    final tp = _tp(total.round().toString(), centerColor, 22, weight: FontWeight.w800);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2 - 8));
    final tp2 = _tp('条预警', subColor, 9.5);
    tp2.paint(canvas, Offset(center.dx - tp2.width / 2, center.dy + 10));
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => old.slices != slices;
}
