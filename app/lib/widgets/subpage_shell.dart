import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app_state.dart';

class SubpageShell extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Widget child;
  final VoidCallback onBack;
  const SubpageShell({super.key, required this.title, required this.child, required this.onBack, this.trailing});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: AppState.i.c.page,
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(10, top + 8, 10, 8),
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0F4C81), Color(0xFF1677FF)]),
                boxShadow: [BoxShadow(color: Color(0x330F4C81), blurRadius: 10, offset: Offset(0, 2))],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: onBack,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded, size: 14, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SubpageTransition extends StatelessWidget {
  final Widget child;
  const SubpageTransition({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset((1 - v) * 46, 0), child: c),
      ),
      child: child,
    );
  }
}

class WhiteBadge extends StatelessWidget {
  final String text;
  const WhiteBadge(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(4)),
      child: Text(text, style: const TextStyle(fontSize: 9.5, color: Colors.white)),
    );
  }
}
