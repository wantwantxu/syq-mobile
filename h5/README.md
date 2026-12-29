# 防汛水雨情监测 · H5 端

基于 Vue 3 + Vite 6 的移动端 H5 演示应用，功能最完整，包含水库现代化运行管理矩阵与「安全大坝 / 生态大坝 / 智能大坝」专题。完整项目说明、界面截图与业务规则见仓库根目录 [README.md](../README.md)。

## 运行

```bash
npm install
npm run dev       # 开发服务器，默认 http://localhost:5173（监听 0.0.0.0）
npm run build     # 生产构建，输出到 dist/
npm run preview   # 预览构建产物
```

## 技术栈与结构

- Vue 3.5 `<script setup>` + Vite 6.3，无路由库、无 UI 库、无图表/地图库。
- `src/views/`：首页、地图、预警、统计、我的 5 个主页面。
- `src/subpages/`：实时监测列表、测站详情、预警详情、视频监控、防汛预案。
- `src/components/`：`ChartCanvas`（Canvas 自绘图表）、`AlarmBoard`（全屏值班看板）、`ReservoirMatrixPanel`（4×4 管理矩阵）、`ThreeDamsPanel`（三个大坝）等。
- `src/data/reservoirMatrix.js`：按 5 座水库动态生成矩阵得分、三个大坝任务、生态流量序列、感知体系与巡检记录。
- `src/services/waterApi.js`：统一数据适配层，支持 MOCK / SpringBoot RESTful 接口切换，失败自动回退演示数据。
- `src/stores/appState.js`：全局状态（Tab、子页、筛选、刷新、看板、弹窗）。
- `src/styles/app.css`：全局样式与明暗主题变量。

## 截图

界面截图位于 [`../docs/screenshots/`](../docs/screenshots/)，覆盖首页、GIS 一张图、预警、统计、监测、视频、预案、管理矩阵、三个大坝与全屏值班看板。

> 所有数据均为前端演示模拟数据，不得作为真实防汛指挥依据。
