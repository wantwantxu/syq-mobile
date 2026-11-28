import 'package:flutter/material.dart';
import '../app_state.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/subpage_shell.dart';

class VideoSubpage extends StatefulWidget {
  const VideoSubpage({super.key});

  @override
  State<VideoSubpage> createState() => _VideoSubpageState();
}

class _VideoSubpageState extends State<VideoSubpage> {
  late String _activeId;
  bool _stageFull = false;

  @override
  void initState() {
    super.initState();
    final app = AppState.i;
    _activeId = app.videoId ?? app.data.videos.first['id'] as String;
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.i;
    final c = app.c;
    final v = app.data.videoById(_activeId) ?? app.data.videos.first;
    final det = app.data.stationDetail(v['stationCode'] as String);
    String? waterText;
    if (det != null && det['kind'] == 'water') {
      final w = det['data'] as Water;
      waterText = '${w.level.toStringAsFixed(2)}m (${w.status})';
    } else if (det != null && det['kind'] == 'reservoir') {
      final r = det['data'] as Res;
      waterText = '${r.level.toStringAsFixed(2)}m (${r.status})';
    }
    final rain = app.data.rains.first;
    final online = v['status'] == '在线';

    return SubpageShell(
      title: '水文视频联网监控',
      onBack: app.closeVideo,
      trailing: const WhiteBadge('GB/T 28181 预留'),
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            children: [
              _stage(c, v, online, waterText, rain, fullscreen: false),
              PCard(
                background: c.blueBg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text('关联测站：${v['target']}',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.textMain)),
                        ),
                        LinkText('地图定位 ▸', onTap: () {
                          app.closeVideo();
                          app.focusStationOnMap(v['stationCode'] as String);
                        }),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text.rich(
                      TextSpan(
                        style: TextStyle(fontSize: 11, color: c.textSub),
                        children: [
                          const TextSpan(text: '实时水情：'),
                          TextSpan(text: waterText ?? '暂无关联水情', style: TextStyle(fontWeight: FontWeight.w800, color: c.textMain)),
                          TextSpan(text: ' · 邻近1h雨量：${rain.r1} mm'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              PCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const CardHeader('监控点位列表（点击切换画面）'),
                    for (final item in app.data.videos)
                      GestureDetector(
                        onTap: () => setState(() => _activeId = item['id'] as String),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: item['id'] == _activeId ? c.blueBg : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.videocam_rounded,
                                  size: 15, color: item['status'] == '在线' ? c.primaryLight : c.muted),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item['name'],
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.textMain)),
                                    Text('${item['area']} · ${item['target']}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 10, color: c.muted)),
                                  ],
                                ),
                              ),
                              Tag(item['status'],
                                  fg: item['status'] == '在线' ? c.normal : c.muted,
                                  bg: item['status'] == '在线' ? c.normalBg : c.sub,
                                  size: 10),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (_stageFull)
            Positioned.fill(
              child: Container(
                color: const Color(0xFA000000),
                padding: EdgeInsets.fromLTRB(10, MediaQuery.of(context).padding.top + 8, 10, MediaQuery.of(context).padding.bottom + 10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text('监控画面 · 全屏预览',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _stageFull = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('退出全屏', style: TextStyle(fontSize: 11, color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(child: _stage(c, v, online, waterText, rain, fullscreen: true)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stage(Pal c, Map<String, dynamic> v, bool online, String? waterText, Rain rain, {required bool fullscreen}) {
    final app = AppState.i;
    return Container(
      margin: fullscreen ? EdgeInsets.zero : const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B1120), Color(0xFF13233E), Color(0xFF0B1120)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E3A5F)),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _ScanlinePainter(online: online))),
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(4)),
                    child: Text('● ${v['name']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, color: Colors.white)),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: online ? const Color(0xFF10B981) : const Color(0xFF64748B),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(v['status'], style: const TextStyle(fontSize: 10, color: Colors.white)),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  children: [
                    Text(
                      online ? '【模拟监控画面占位 · 未接入真实视频流】' : '【监控前端设备离线 · 链路重连中】',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF93C5FD)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '预留接入协议：${v['protocol']}（支持海康/大华水利视频网关转码）',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 10, color: Color(0xFFCBD5E1)),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(color: const Color(0xBF0F172A), borderRadius: BorderRadius.circular(6)),
                      child: Text(
                        '水尺标高叠字：${waterText ?? '71.86m (超警)'}  |  OSD时间：2026-11-28 ${v['time']}',
                        style: const TextStyle(fontSize: 10, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _stageBtn('预置位1', () => app.toast('已发送模拟云台预置位1指令')),
                  const SizedBox(width: 5),
                  _stageBtn('抓拍存档', () => app.toast('已模拟抓取水尺高清图片存档')),
                  const Spacer(),
                  _stageBtn(fullscreen ? '退出全屏' : '全屏切换', () {
                    setState(() => _stageFull = !_stageFull);
                  }, bright: true),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stageBtn(String text, VoidCallback onTap, {bool bright = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: bright ? 0.22 : 0.18),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(text, style: const TextStyle(fontSize: 10.5, color: Colors.white)),
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  final bool online;
  _ScanlinePainter({required this.online});

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 1;
    for (var y = 0.0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final frame = Paint()
      ..color = const Color(0xFF60A5FA).withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRect(Rect.fromLTWH(1, 1, size.width - 2, size.height - 2), frame);
    if (online) {
      final dot = Paint()..color = const Color(0xFFEF4444).withValues(alpha: 0.9);
      canvas.drawCircle(Offset(size.width - 12, 12), 2.5, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanlinePainter old) => old.online != online;
}
