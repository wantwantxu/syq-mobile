import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../app_state.dart';
import 'common.dart';

class AppHeader extends StatefulWidget {
  const AppHeader({super.key});

  @override
  State<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<AppHeader> with SingleTickerProviderStateMixin {
  late final AnimationController _fx;
  Timer? _clockTimer;
  String _clock = '--:--:--';
  double _turns = 0;

  @override
  void initState() {
    super.initState();
    _fx = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();
    _tick();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final now = DateTime.now();
    final s = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
    if (mounted) setState(() => _clock = s);
  }

  @override
  void dispose() {
    _fx.dispose();
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final top = MediaQuery.of(context).padding.top;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF082F54), Color(0xFF0B3B66), Color(0xFF0F4C81), Color(0xFF1567B5)],
          stops: [0, 0.32, 0.62, 1],
        ),
        boxShadow: [BoxShadow(color: Color(0x470B3B66), blurRadius: 14, offset: Offset(0, 3))],
      ),
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fill(child: AnimatedBuilder(animation: _fx, builder: (_, __) => CustomPaint(painter: _HeaderFxPainter(_fx.value * 18)))),
            Padding(
              padding: EdgeInsets.fromLTRB(14, top + 10, 14, 17),
              child: Column(
                children: [
                  LayoutBuilder(builder: (context, cons) {
                    final showBadge = cons.maxWidth > 350;
                    return Row(
                      children: [
                        _BrandLogo(fx: _fx),
                        const SizedBox(width: 7),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text('防汛水雨情监测',
                                style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.3)),
                          ),
                        ),
                        if (showBadge) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                            ),
                            child: const Text('值班版', style: TextStyle(fontSize: 9.5, color: Colors.white)),
                          ),
                        ],
                        const SizedBox(width: 6),
                        const _LiveTag(),
                        const Spacer(),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedRotation(
                              turns: _turns,
                              duration: const Duration(milliseconds: 850),
                              curve: Curves.easeInOutCubic,
                              child: IconSquareBtn(
                                icon: Icons.refresh_rounded,
                                onTap: () {
                                  app.refreshAll();
                                  setState(() => _turns += 1);
                                },
                              ),
                            ),
                            const SizedBox(width: 7),
                            AnimatedBuilder(
                              animation: _fx,
                              builder: (_, child) {
                                final t = (_fx.value * 18) % 6 / 6;
                                double angle = 0;
                                if (t > 0.78 && t < 0.94) {
                                  final s = (t - 0.78) / 0.16;
                                  angle = math.sin(s * math.pi * 3) * 0.26 * (1 - s);
                                }
                                return Transform.rotate(angle: angle, alignment: const Alignment(0, -0.85), child: child);
                              },
                              child: IconSquareBtn(
                                icon: Icons.notifications_none_rounded,
                                badge: app.unread > 0 ? '${app.unread}' : null,
                                onTap: () {
                                  app.unread = 0;
                                  app.openModal('notification');
                                },
                              ),
                            ),
                            const SizedBox(width: 7),
                            IconSquareBtn(icon: Icons.person_outline_rounded, onTap: () => app.switchTab(4)),
                          ],
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () => app.openModal('region'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.place_outlined, size: 13, color: Colors.white),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(app.regionLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Colors.white)),
                                  ),
                                  const Icon(Icons.arrow_drop_down_rounded, size: 14, color: Colors.white70),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(6)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedBuilder(
                              animation: _fx,
                              builder: (_, __) => Transform.rotate(
                                angle: math.sin(_fx.value * 18 * math.pi) * 0.06,
                                child: const Text('⛈', style: TextStyle(fontSize: 11)),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text('暴雨 24~29℃',
                                style: TextStyle(fontSize: 10.5, color: Colors.white, fontFeatures: [FontFeature.tabularFigures()])),
                            Text(' | $_clock',
                                style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.82), fontFeatures: const [FontFeature.tabularFigures()])),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

}

class _BrandLogo extends StatelessWidget {
  final AnimationController fx;
  const _BrandLogo({required this.fx});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: fx,
            builder: (_, __) => CustomPaint(size: const Size(40, 40), painter: _PingPainter(fx.value * 18)),
          ),
          AnimatedBuilder(
            animation: fx,
            builder: (_, child) => Transform.translate(
              offset: Offset(0, math.sin(fx.value * 18 / 3.6 * math.pi * 2) * 0.8),
              child: child,
            ),
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: Colors.white.withValues(alpha: 0.32)),
              ),
              child: const Icon(Icons.water_drop_outlined, size: 18, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _PingPainter extends CustomPainter {
  final double t;
  _PingPainter(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    for (var k = 0; k < 2; k++) {
      final p = ((t + (k == 0 ? 0 : 1.4)) % 2.8) / 2.8;
      final r = 15 * (0.4 + 1.05 * p);
      final alpha = p < 0.25 ? (p / 0.25) * 0.85 : (1 - p) / 0.75 * 0.85;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = const Color(0xFF7DD3FC).withValues(alpha: alpha.clamp(0, 1))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PingPainter old) => old.t != t;
}

class _LiveTag extends StatelessWidget {
  const _LiveTag();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.i,
      builder: (context, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          color: const Color(0xFF10B981).withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: const Color(0xFF34D399).withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1300),
              builder: (_, v, __) => Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFF34D399),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: const Color(0xFF34D399).withValues(alpha: 0.55), blurRadius: 1, spreadRadius: v * 3)],
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Text('实时', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: Color(0xFFA7F3D0))),
          ],
        ),
      ),
    );
  }
}

class _HeaderFxPainter extends CustomPainter {
  final double t;
  _HeaderFxPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void aurora(Offset center, double radius, Color color, double alpha) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final shader = RadialGradient(colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0)]).createShader(rect);
      canvas.drawCircle(center, radius, Paint()..shader = shader);
    }

    aurora(
      Offset(-14 + math.sin(t * 2 * math.pi / 13) * 18, -18 + math.cos(t * 2 * math.pi / 13) * 9),
      82,
      const Color(0xFF38BDF8),
      0.4,
    );
    aurora(
      Offset(w + 12 + math.sin(t * 2 * math.pi / 17 + 2) * 16, -10 + math.cos(t * 2 * math.pi / 17) * 8),
      72,
      const Color(0xFF22D3EE),
      0.32,
    );
    aurora(
      Offset(w * 0.52 + math.sin(t * 2 * math.pi / 21) * 22, h + 30),
      66,
      const Color(0xFF3B82F6),
      0.3,
    );

    final sheenT = (t % 7.5) / 7.5;
    if (sheenT < 0.56) {
      final p = sheenT / 0.56;
      final x = (-1.6 * w) + p * 5.0 * w;
      final path = Path()
        ..moveTo(x, -h * 0.2)
        ..lineTo(x + w * 0.2, -h * 0.2)
        ..lineTo(x + w * 0.2 - 40, h * 1.2)
        ..lineTo(x - 40, h * 1.2)
        ..close();
      final shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: 0.16), Colors.white.withValues(alpha: 0)],
      ).createShader(Rect.fromLTWH(x - 40, 0, w * 0.2 + 40, h));
      canvas.drawPath(path, Paint()..shader = shader);
    }

    for (var i = 0; i < 12; i++) {
      final speed = 1.25 + (i % 5) * 0.34;
      final phase = ((t / speed) + i * 0.37) % 1;
      final x = ((i * 37 + 11) % 100) / 100 * w;
      final y = -20 + phase * (h + 44);
      final len = 8.0 + (i % 3) * 4;
      final alpha = math.sin(phase * math.pi) * 0.5;
      canvas.drawLine(
        Offset(x, y),
        Offset(x - 1.5, y + len),
        Paint()
          ..color = const Color(0xFFBAE6FD).withValues(alpha: alpha.clamp(0, 1))
          ..strokeWidth = 1,
      );
    }

    Path wavePath(double phase) {
      final path = Path();
      final amp = 2.6;
      final baseY = h - 5;
      path.moveTo(0, baseY);
      for (var x = 0.0; x <= w; x += 4) {
        final y = baseY + math.sin((x / w) * math.pi * 6 + phase) * amp;
        path.lineTo(x, y);
      }
      path.lineTo(w, h);
      path.lineTo(0, h);
      path.close();
      return path;
    }

    canvas.drawPath(wavePath(t * 2 * math.pi / 14 + 1.2), Paint()..color = const Color(0xFFBAE6FD).withValues(alpha: 0.22));
    canvas.drawPath(wavePath(-t * 2 * math.pi / 9), Paint()..color = AppState.i.c.page);
  }

  @override
  bool shouldRepaint(covariant _HeaderFxPainter old) => old.t != t;
}
