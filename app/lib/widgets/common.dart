import 'package:flutter/material.dart';
import '../app_state.dart';
import '../theme.dart';

class PCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? borderLeft;
  final Color? borderTop;
  final Color? background;
  const PCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(13),
    this.margin = const EdgeInsets.only(bottom: 11),
    this.onTap,
    this.borderLeft,
    this.borderTop,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    final card = Container(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: background ?? c.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
        boxShadow: [BoxShadow(color: c.dark ? Colors.black26 : const Color(0x0F0F4C81), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Stack(
        children: [
          if (borderLeft != null)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: SizedBox(width: 4, child: ColoredBox(color: borderLeft!)),
            ),
          if (borderTop != null)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: SizedBox(height: 4, child: ColoredBox(color: borderTop!)),
            ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: card);
  }
}

class CardHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const CardHeader(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(width: 3.5, height: 14, decoration: BoxDecoration(color: c.primaryLight, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 6),
          Expanded(
            child: Text(title,
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: c.textMain),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class LinkText extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final double size;
  const LinkText(this.text, {super.key, required this.onTap, this.size = 12});

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
        child: Text(text, style: TextStyle(fontSize: size, color: c.primaryLight, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class Tag extends StatelessWidget {
  final String text;
  final Color fg;
  final Color bg;
  final double size;
  final EdgeInsets padding;
  const Tag(this.text, {super.key, required this.fg, required this.bg, this.size = 11, this.padding = const EdgeInsets.symmetric(horizontal: 7, vertical: 2)});

  factory Tag.status(Pal c, String status, {double size = 11}) {
    return Tag(status, fg: c.warnClass(status), bg: c.warnClassBg(status), size: size);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
      child: Text(text, style: TextStyle(fontSize: size, fontWeight: FontWeight.w600, color: fg, height: 1.35)),
    );
  }
}

class SegTabs extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final EdgeInsets padding;
  const SegTabs({super.key, required this.labels, required this.index, required this.onChanged, this.padding = const EdgeInsets.all(3)});

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: c.sub,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                  decoration: BoxDecoration(
                    color: i == index ? c.primaryLight : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                    boxShadow: i == index ? [BoxShadow(color: c.primaryLight.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 1))] : null,
                  ),
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: i == index ? Colors.white : c.textSub),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ChipRow extends StatelessWidget {
  final List<String> labels;
  final String? selected;
  final ValueChanged<String> onTap;
  final EdgeInsets padding;
  const ChipRow({super.key, required this.labels, required this.selected, required this.onTap, this.padding = const EdgeInsets.only(bottom: 8, top: 2)});

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (final l in labels)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () => onTap(l),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: selected == l ? c.primaryLight : c.card,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: selected == l ? c.primaryLight : c.border),
                  ),
                  child: Text(l,
                      style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: selected == l ? Colors.white : c.textSub)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class Opt {
  final String value;
  final String label;
  const Opt(this.value, this.label);
}

class MiniSelect extends StatelessWidget {
  final String value;
  final List<Opt> items;
  final ValueChanged<String> onChanged;
  final double? width;
  final double fontSize;
  const MiniSelect({super.key, required this.value, required this.items, required this.onChanged, this.width, this.fontSize = 11.5});

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    var label = '';
    for (final o in items) {
      if (o.value == value) label = o.label;
    }
    if (label.isEmpty && items.isNotEmpty) label = items.first.label;
    return PopupMenuButton<String>(
      tooltip: '',
      color: c.card,
      offset: const Offset(0, 34),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: c.border)),
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final o in items)
          PopupMenuItem<String>(
            value: o.value,
            height: 38,
            child: Text(o.label,
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: o.value == value ? FontWeight.w700 : FontWeight.w400,
                    color: o.value == value ? c.primaryLight : c.textMain)),
          ),
      ],
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(
          color: c.sub,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width != null ? (width! - 38).clamp(24, 400) : 150),
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: fontSize, color: c.textMain, fontWeight: FontWeight.w500)),
            ),
            const SizedBox(width: 3),
            Icon(Icons.arrow_drop_down_rounded, size: 15, color: c.muted),
          ],
        ),
      ),
    );
  }
}

class SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final double height;
  const SearchBox({super.key, required this.controller, required this.hint, required this.onChanged, this.height = 34});

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    return SizedBox(
      height: height,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: TextStyle(fontSize: 12, color: c.textMain),
        decoration: InputDecoration(
          hintText: hint,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          fillColor: c.sub,
          prefixIcon: Icon(Icons.search_rounded, size: 16, color: c.muted),
          prefixIconConstraints: const BoxConstraints(minWidth: 30, minHeight: 30),
          suffixIcon: controller.text.isEmpty
              ? null
              : GestureDetector(
                  onTap: () {
                    controller.clear();
                    onChanged('');
                  },
                  child: Icon(Icons.close_rounded, size: 15, color: c.muted),
                ),
        ),
      ),
    );
  }
}

class KpiCell extends StatelessWidget {
  final String value;
  final String unit;
  final String label;
  final Color color;
  final Color bg;
  final VoidCallback? onTap;
  const KpiCell({super.key, required this.value, required this.unit, required this.label, required this.color, required this.bg, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: c.dark ? 0.25 : 0.22)),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
                  Text(unit, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: color)),
                ],
              ),
            ),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(fontSize: 10.5, color: c.textSub), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class KpiGrid extends StatelessWidget {
  final List<Widget> cells;
  final double columns;
  const KpiGrid({super.key, required this.cells, this.columns = 4});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += columns.toInt()) {
      final row = <Widget>[];
      for (var j = 0; j < columns.toInt(); j++) {
        final idx = i + j;
        if (idx < cells.length) {
          row.add(Expanded(child: cells[idx]));
        } else {
          row.add(const Expanded(child: SizedBox()));
        }
        if (j != columns.toInt() - 1) row.add(const SizedBox(width: 7));
      }
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 7));
      rows.add(Row(children: row));
    }
    return Column(children: rows);
  }
}

class PrimaryBtn extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool outline;
  final double height;
  final bool expand;
  final Color? color;
  const PrimaryBtn(this.text, {super.key, this.onTap, this.outline = false, this.height = 32, this.expand = true, this.color});

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    final bg = color ?? c.primaryLight;
    final btn = GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: outline ? Colors.transparent : bg,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: outline ? c.border : bg),
        ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: outline ? c.textSub : Colors.white),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}

class IconSquareBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? badge;
  const IconSquareBtn({super.key, required this.icon, required this.onTap, this.badge});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, size: 17, color: Colors.white),
          ),
          if (badge != null)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                constraints: const BoxConstraints(minWidth: 15),
                height: 15,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: const Color(0xFF0F4C81), width: 1.4),
                ),
                alignment: Alignment.center,
                child: Text(badge!, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white, height: 1)),
              ),
            ),
        ],
      ),
    );
  }
}

class StatBadge extends StatelessWidget {
  final String text;
  final Color color;
  const StatBadge(this.text, {super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(4)),
      child: Text(text, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
    );
  }
}

class EmptyHint extends StatelessWidget {
  final String text;
  const EmptyHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Center(child: Text(text, style: TextStyle(fontSize: 12, color: c.muted))),
    );
  }
}

class AnimatedIn extends StatelessWidget {
  final Widget child;
  final int index;
  const AnimatedIn({super.key, required this.child, this.index = 0});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 340 + (index.clamp(0, 5) * 40)),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 10), child: c),
      ),
      child: child,
    );
  }
}

class CountUpText extends StatelessWidget {
  final double value;
  final int decimals;
  final TextStyle? style;
  const CountUpText(this.value, {super.key, this.decimals = 0, this.style});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Text(
        decimals > 0 ? v.toStringAsFixed(decimals) : v.round().toString(),
        style: style,
      ),
    );
  }
}

class DividerLine extends StatelessWidget {
  const DividerLine({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: AppState.i.c.border);
  }
}

class ToggleSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const ToggleSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 0.8,
      child: Switch(value: value, onChanged: onChanged),
    );
  }
}

class LabelValue extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final double valueSize;
  const LabelValue(this.label, this.value, {super.key, this.valueColor, this.valueSize = 12});

  @override
  Widget build(BuildContext context) {
    final c = AppState.i.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        text: TextSpan(
          style: TextStyle(fontSize: 12, color: c.textSub, height: 1.6),
          children: [
            TextSpan(text: label, style: TextStyle(fontWeight: FontWeight.w700, color: c.textMain)),
            TextSpan(text: value, style: TextStyle(color: valueColor, fontSize: valueSize, fontWeight: valueColor != null ? FontWeight.w800 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppState.i.c.textSub));
  }
}
