import 'package:flutter/material.dart';

class Pal {
  final Color primary;
  final Color primaryLight;
  final Color primaryBg;
  final Color page;
  final Color card;
  final Color sub;
  final Color textMain;
  final Color textSub;
  final Color muted;
  final Color border;
  final Color normal;
  final Color normalBg;
  final Color blueWarn;
  final Color blueBg;
  final Color yellowWarn;
  final Color yellowBg;
  final Color orangeWarn;
  final Color orangeBg;
  final Color redWarn;
  final Color redBg;
  final bool dark;

  const Pal({
    required this.primary,
    required this.primaryLight,
    required this.primaryBg,
    required this.page,
    required this.card,
    required this.sub,
    required this.textMain,
    required this.textSub,
    required this.muted,
    required this.border,
    required this.normal,
    required this.normalBg,
    required this.blueWarn,
    required this.blueBg,
    required this.yellowWarn,
    required this.yellowBg,
    required this.orangeWarn,
    required this.orangeBg,
    required this.redWarn,
    required this.redBg,
    required this.dark,
  });

  static const light = Pal(
    primary: Color(0xFF0F4C81),
    primaryLight: Color(0xFF1677FF),
    primaryBg: Color(0xFFE6F4FF),
    page: Color(0xFFF0F4F8),
    card: Color(0xFFFFFFFF),
    sub: Color(0xFFF8FAFC),
    textMain: Color(0xFF1E293B),
    textSub: Color(0xFF475569),
    muted: Color(0xFF94A3B8),
    border: Color(0xFFE2E8F0),
    normal: Color(0xFF10B981),
    normalBg: Color(0xFFECFDF5),
    blueWarn: Color(0xFF2563EB),
    blueBg: Color(0xFFEFF6FF),
    yellowWarn: Color(0xFFD97706),
    yellowBg: Color(0xFFFFFBEB),
    orangeWarn: Color(0xFFEA580C),
    orangeBg: Color(0xFFFFF7ED),
    redWarn: Color(0xFFDC2626),
    redBg: Color(0xFFFEF2F2),
    dark: false,
  );

  static const darkPal = Pal(
    primary: Color(0xFF1E3A5F),
    primaryLight: Color(0xFF3B82F6),
    primaryBg: Color(0xFF1E293B),
    page: Color(0xFF0B1120),
    card: Color(0xFF131C31),
    sub: Color(0xFF1A253C),
    textMain: Color(0xFFF1F5F9),
    textSub: Color(0xFFCBD5E1),
    muted: Color(0xFF64748B),
    border: Color(0xFF26334D),
    normal: Color(0xFF10B981),
    normalBg: Color(0x2610B981),
    blueWarn: Color(0xFF60A5FA),
    blueBg: Color(0x262563EB),
    yellowWarn: Color(0xFFFBBF24),
    yellowBg: Color(0x26D97706),
    orangeWarn: Color(0xFFFB923C),
    orangeBg: Color(0x26EA580C),
    redWarn: Color(0xFFF87171),
    redBg: Color(0x2EDC2626),
    dark: true,
  );

  Color levelColor(String level) {
    switch (level) {
      case '红色':
        return redWarn;
      case '橙色':
        return orangeWarn;
      case '黄色':
        return yellowWarn;
      case '蓝色':
        return blueWarn;
      default:
        return muted;
    }
  }

  Color levelBg(String level) {
    switch (level) {
      case '红色':
        return redBg;
      case '橙色':
        return orangeBg;
      case '黄色':
        return yellowBg;
      case '蓝色':
        return blueBg;
      default:
        return sub;
    }
  }

  Color warnClass(String status) {
    if (status == '超警' || status == '超保证' || status == '超汛限' || status == '暴雨红色') return redWarn;
    if (status == '接近警戒' || status == '接近汛限' || status == '暴雨黄色' || status == '暴雨橙色' || status == '雨量蓝色') {
      return status == '暴雨橙色' ? orangeWarn : yellowWarn;
    }
    if (status == '正常' || status == '正常蓄水' || status == '在线' || status.contains('已签收') || status.contains('正常')) return normal;
    return muted;
  }

  Color warnClassBg(String status) {
    if (status == '超警' || status == '超保证' || status == '超汛限' || status == '暴雨红色') return redBg;
    if (status == '接近警戒' || status == '接近汛限' || status == '暴雨黄色' || status == '雨量蓝色') return yellowBg;
    if (status == '暴雨橙色') return orangeBg;
    if (status == '正常' || status == '正常蓄水' || status == '在线') return normalBg;
    return sub;
  }
}

ThemeData buildAppTheme(Pal p) {
  final base = ThemeData(
    useMaterial3: true,
    brightness: p.dark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: p.page,
    fontFamilyFallback: const ['PingFang SC', 'Microsoft YaHei', 'Noto Sans CJK SC', 'sans-serif'],
    colorScheme: ColorScheme.fromSeed(
      seedColor: p.primaryLight,
      brightness: p.dark ? Brightness.dark : Brightness.light,
      primary: p.primaryLight,
      surface: p.card,
    ),
    splashFactory: InkSparkle.splashFactory,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: p.textMain,
      displayColor: p.textMain,
    ),
    dialogTheme: DialogThemeData(backgroundColor: p.card),
    popupMenuTheme: PopupMenuThemeData(color: p.card),
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: p.primaryLight,
      thumbColor: p.primaryLight,
      inactiveTrackColor: p.border,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : p.muted),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.primaryLight : p.border),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.sub,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      hintStyle: TextStyle(color: p.muted, fontSize: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: p.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: p.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: p.primaryLight)),
    ),
  );
}
