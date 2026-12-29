# syq_flutter · 防汛水雨情监测 Flutter 原生 App

面向防汛值班场景的 Android 移动端客户端，采用 Flutter 自绘图表与地图实现，无第三方 UI / 图表 / 地图依赖。完整项目说明、界面截图与业务规则见仓库根目录 [README.md](../README.md)。

- 应用名称：防汛水雨情监测
- 包名：`cn.syq.flood.syq_flutter`
- 版本：`2.4.1+25`
- 预构建 APK：`../output/syq_flutter-2.4.1-release.apk`

## 功能

- **5 个主 Tab**：首页（防汛态势总览、快捷入口、实时雨情、重点河道水情、最新预警、我的关注）、GIS 一张图（IDW 降雨等值面/等值线、图层、搜索、列表联动、全屏）、预警（6 组 30 项报警状态监控 + 预警处置列表 + 预警详情）、统计（时段统计 / 历史查询 / 综合研判）、我的（关注站点、流域范围、深色模式、刷新周期、接口配置）。
- **5 个子页面**：实时水雨情监测列表、测站详情（雨量/水文/水库）、预警详情与值班签收、水文视频联网监控（模拟画面）、数字化防汛预案库。
- **全屏值班看板**：深色大屏展示报警指标分组与通知滚动条，支持自定义指标并本地持久化。
- **通用能力**：明暗双主题、区域/流域筛选、自动刷新与下拉刷新、通知中心、MOCK / 真实接口配置弹窗。

> 水库「现代化管理矩阵」与「安全 / 生态 / 智能大坝」专题目前仅在 H5 端实现，Flutter 端暂未同步。

## 技术要点

- 状态管理：`AppState extends ChangeNotifier` 单例 + `AnimatedBuilder` 驱动全局刷新。
- 数据层：`lib/data.dart` 内置演示数据中心（雨量站、水文站、水库、闸坝、预警、报警指标、视频、预案等）。
- 视觉：`lib/theme.dart` 定义 `Palette` 明暗双色板；`lib/widgets/charts.dart` 使用 `CustomPainter` 自绘折线、柱状、环形与对比图；`lib/pages/map_page.dart` 自绘 GIS 底图与等值面。
- 交互：`lib/widgets/subpage_shell.dart` 统一子页面转场，`lib/widgets/alarm_board.dart` 全屏看板，`lib/widgets/app_modal.dart` 区域选择 / 通知 / 阈值 / 接口配置 / 关于弹窗。

## 目录结构

```text
lib/
├── main.dart                 # 入口与 AppShell
├── app_state.dart            # 全局状态与动作
├── data.dart                 # 演示数据中心
├── theme.dart                # 明暗主题色板
├── pages/                    # home / map / warning / stats / mine
├── subpages/                 # monitor / station / warning_detail / video / plan
└── widgets/                  # header / bottom_nav / charts / alarm_board / app_modal / common
```

## 运行与构建

环境要求：Flutter 3.x（Dart SDK `^3.11.3`，已在 Flutter 3.50.1 下构建验证）、JDK 21、Android SDK。

```bash
flutter pub get
flutter run                  # 运行到已连接的 Android 设备或模拟器
flutter build apk --release  # 产物位于 build/app/outputs/flutter-apk/
```

## 声明

本应用内所有监测数值、报警统计、预警、视频画面与预案内容均为演示模拟数据，仅用于产品演示与交互验证，不得作为真实防汛指挥依据；正式部署需对接当地水文业务接口与安全规范。
