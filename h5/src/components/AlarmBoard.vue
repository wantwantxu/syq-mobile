<script setup>
import { ref, computed, watch, onMounted, onBeforeUnmount } from 'vue'
import { appState, dataVersion, toggleAlarmBoard } from '../stores/appState'
import { waterApiService } from '../services/waterApi'

const STORE_KEY = 'alarmBoardVisibleCodes'

// 看板格子的短标签，仅用于全屏看板；原始数据与详情页仍用完整名称
const GROUP_LABELS = {
  GRP_RAIN_BASIN: '雨情流域',
  GRP_WATER_RATE_LEVEL: '水情四色',
  GRP_HYDROPOWER: '水电站',
  GRP_LOW_WATER: '枯水旱情',
  GRP_REPORT_QUALITY: '报汛质量',
  GRP_DEVICE_GATE: '设备闸门',
}
const ITEM_LABELS = {
  RAIN_1H: '雨量1h', RAIN_3H: '雨量3h', RAIN_6H: '雨量6h', BASIN_ALARM: '流域报警',
  WL_Q_RISE_1H: '水位1h', WL_Q_RISE_2H: '水位2h', WL_Q_RISE_3H: '水位3h',
  OVER_THRESHOLD: '超阈值', COLOR_RED: '红色', COLOR_ORANGE: '橙色', COLOR_YELLOW: '黄色', COLOR_BLUE: '蓝色',
  PLANT_Q_RISE: '流量涨', PLANT_Q_DROP: '流量降', PLANT_WL_OVER: '水位超限', PLANT_Q_OVER: '流量超限',
  DROUGHT_SLIGHT: '枯水偏枯', DROUGHT_YELLOW: '枯水黄', DROUGHT_ORANGE: '枯水橙', DROUGHT_RED: '枯水红',
  MISS_4SEG: '四段缺', MISS_CONT: '连续缺报', MISS_PINGAN: '缺平安报',
  DATA_JUMP: '跳变', RAIN_ABNORMAL: '雨量异常', HYD_FLOW_CALC: '水工推流',
  LOW_VOLTAGE: '低电压', OVER_VOLTAGE: '电压超阈', OVER_CURRENT: '电流越阈', OPENING_OVER: '开度超阈',
}

const groups = ref([])
const visibleCodes = ref([])
const selectionLoaded = ref(false)
const clock = ref('')
const dateText = ref('')
const showCustom = ref(false)
let timer = null
let wakeLock = null

const allCodes = computed(() => groups.value.flatMap(g => g.items.map(it => it.code)))

async function load() {
  groups.value = await waterApiService.getAlarmCategoryStats(appState.regionFilter)
  if (!selectionLoaded.value) {
    try {
      const raw = localStorage.getItem(STORE_KEY)
      if (raw !== null) {
        const saved = JSON.parse(raw)
        visibleCodes.value = allCodes.value.filter(code => saved.includes(code))
      } else {
        visibleCodes.value = [...allCodes.value]
      }
    } catch (e) {
      visibleCodes.value = [...allCodes.value]
    }
    selectionLoaded.value = true
  }
}

watch(() => [appState.regionFilter, dataVersion.value], load, { immediate: true })
watch(visibleCodes, value => {
  try { localStorage.setItem(STORE_KEY, JSON.stringify(value)) } catch (e) { /* ignore */ }
}, { deep: true })

function tick() {
  const d = new Date()
  clock.value = d.toTimeString().slice(0, 8)
  dateText.value = `${d.getMonth() + 1}月${d.getDate()}日`
}

async function requestWakeLock() {
  try {
    if ('wakeLock' in navigator) wakeLock = await navigator.wakeLock.request('screen')
  } catch (e) {
    wakeLock = null
  }
}

async function releaseWakeLock() {
  try {
    if (wakeLock) {
      await wakeLock.release()
      wakeLock = null
    }
  } catch (e) {
    wakeLock = null
  }
}

function onVisibility() {
  if (document.visibilityState === 'visible' && !wakeLock) requestWakeLock()
}

onMounted(() => {
  tick()
  timer = setInterval(tick, 1000)
  requestWakeLock()
  document.addEventListener('visibilitychange', onVisibility)
})

onBeforeUnmount(() => {
  clearInterval(timer)
  document.removeEventListener('visibilitychange', onVisibility)
  releaseWakeLock()
})

const filteredGroups = computed(() =>
  groups.value
    .map(g => ({ ...g, items: g.items.filter(it => visibleCodes.value.includes(it.code)) }))
    .filter(g => g.items.length > 0)
)

const total = computed(() =>
  filteredGroups.value.reduce((sum, g) => sum + g.items.reduce((s, it) => s + it.count, 0), 0)
)

const visibleItemCount = computed(() => filteredGroups.value.reduce((s, g) => s + g.items.length, 0))

// 选中的指标越少，空余空间越多，字与行距按比例放大
const maxGroupItems = computed(() => filteredGroups.value.reduce((m, g) => Math.max(m, g.items.length), 0))
const freeScale = computed(() => {
  if (!maxGroupItems.value) return 1
  return Math.min(1.18, Math.max(1, 1 + (8 - maxGroupItems.value) * 0.03))
})

const recentNotices = computed(() => appState.alarmNotifications.slice(0, 4))
const marqueeNotices = computed(() => [...recentNotices.value, ...recentNotices.value])

function shortName(name) {
  return String(name)
    .replace(/^[一二三四五六七八九十]+、/, '')
    .replace(/小时/g, 'h')
    .replace(/报警|预警/g, '')
    .trim()
}

function boardGroupName(g) {
  return GROUP_LABELS[g.groupId] || shortName(g.groupName)
}

function boardItemName(it) {
  return ITEM_LABELS[it.code] || shortName(it.name)
}

function groupTotal(g) {
  return g.items.reduce((s, it) => s + it.count, 0)
}

// 每组列数上限：4 项 2:2、5 项 3:2、6 项 3:3，避免最后一行只剩 1 个
// 用「最小列宽 = 100%/(上限+0.5)」让 auto-fit 不会超过上限，窄屏仍按实际宽度降级
function maxCols(n) {
  return Math.ceil(n / 2)
}
function minColPct(n) {
  return (100 / (maxCols(n) + 0.5)).toFixed(2) + '%'
}

function itemClass(it) {
  return it.count === 0 ? 'zero' : 'lvl-' + it.level
}

// 通知文案去掉「短信已通知：」冗余前缀（状态已显示「已发送」），窄屏也能完整显示
function noticeText(n) {
  return String(n.content || '').replace(/^短信已通知[：:]\s*/, '')
}

function selectAll() {
  visibleCodes.value = [...allCodes.value]
}

function selectNonZero() {
  visibleCodes.value = groups.value
    .flatMap(g => g.items)
    .filter(it => it.count > 0)
    .map(it => it.code)
}

function toggleCode(code) {
  visibleCodes.value = visibleCodes.value.includes(code)
    ? visibleCodes.value.filter(c => c !== code)
    : [...visibleCodes.value, code]
}

function toggleGroup(g) {
  const codes = g.items.map(it => it.code)
  const allOn = codes.every(code => visibleCodes.value.includes(code))
  visibleCodes.value = allOn
    ? visibleCodes.value.filter(code => !codes.includes(code))
    : [...new Set([...visibleCodes.value, ...codes])]
}

</script>

<template>
  <div class="alarm-board" :class="total > 0 ? 'has-alert' : 'no-alert'" :style="{ '--free-scale': freeScale }">
    <div class="state-glow" aria-hidden="true"></div>

    <header class="board-head">
      <div class="board-brand">
        <span class="board-mark">汛</span>
        <span class="board-title">值班看板</span>
      </div>
      <div class="board-head-right">
        <span class="status-dot" aria-hidden="true"></span>
        <button class="board-icon-btn" title="自定义指标" aria-label="自定义指标" @click="showCustom = true">
          <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 21v-7M4 10V3M12 21v-9M12 8V3M20 21v-5M20 12V3M1 14h6M9 8h6M17 16h6" /></svg>
        </button>
        <button class="board-icon-btn exit" title="退出全屏" aria-label="退出全屏" @click="toggleAlarmBoard()">
          <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 6L6 18M6 6l12 12" /></svg>
        </button>
      </div>
    </header>

    <div class="board-body">
      <section class="board-groups">
        <div v-for="g in filteredGroups" :key="g.groupId" class="group-card">
          <div class="group-head">
            <strong :title="g.groupName">{{ boardGroupName(g) }}</strong>
            <span>{{ groupTotal(g) }}</span>
          </div>
          <div class="group-items" :style="{ '--max-col-pct': minColPct(g.items.length) }">
            <div v-for="it in g.items" :key="it.code" class="group-item" :class="itemClass(it)">
              <span :title="it.name">{{ boardItemName(it) }}</span><b>{{ it.count }}</b>
            </div>
          </div>
        </div>
        <div v-if="!filteredGroups.length" class="board-empty">没有选中任何报警指标，点击右上角「自定义指标」添加</div>
      </section>

      <section class="board-notice">
        <span class="notice-icon" aria-hidden="true">
          <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" /><path d="M13.73 21a2 2 0 0 1-3.46 0" /></svg>
        </span>
        <div class="notice-marquee">
          <div v-if="!marqueeNotices.length" class="notice-empty">暂无通知</div>
          <div v-else class="notice-track">
            <span v-for="(n, i) in marqueeNotices" :key="i" class="notice-line">
              <i class="notice-dot" :class="n.status === '已发送' ? 'done' : 'pending'"></i>
              <time>{{ n.time }}</time>{{ n.title }} · {{ noticeText(n) }}<b>{{ n.status }}</b>
            </span>
          </div>
        </div>
      </section>
    </div>

    <div v-if="showCustom" class="custom-mask" @click.self="showCustom = false">
      <div class="custom-panel">
        <div class="custom-head">
          <strong>自定义显示的报警指标</strong>
          <div class="custom-actions">
            <button @click="selectAll">全选</button>
            <button @click="selectNonZero">仅有报警</button>
            <button class="primary" @click="showCustom = false">完成</button>
          </div>
        </div>
        <div class="custom-list">
          <div v-for="g in groups" :key="g.groupId" class="custom-group">
            <div class="custom-group-head">
              <strong>{{ g.groupName }}</strong>
              <button @click="toggleGroup(g)">{{ g.items.every(it => visibleCodes.includes(it.code)) ? '取消本组' : '选中本组' }}</button>
            </div>
            <label v-for="it in g.items" :key="it.code" class="custom-item">
              <input type="checkbox" :checked="visibleCodes.includes(it.code)" @change="toggleCode(it.code)" />
              <span>{{ it.name }}</span><em>{{ it.count }}</em>
            </label>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.alarm-board {
  position: fixed;
  inset: 0;
  z-index: 70;
  display: flex;
  flex-direction: column;
  color: #e8f3ff;
  background: radial-gradient(circle at 15% 0%, #123a6b 0%, #081a30 48%, #050e1c 100%);
  overscroll-behavior: none;
  overflow: hidden;
}
.alarm-board::before {
  content: '';
  position: absolute;
  inset: 0;
  opacity: 0.1;
  pointer-events: none;
  background-image:
    linear-gradient(rgba(125, 190, 255, 0.45) 1px, transparent 1px),
    linear-gradient(90deg, rgba(125, 190, 255, 0.45) 1px, transparent 1px);
  background-size: 30px 30px;
}
/* 光晕只出现在屏幕四周固定宽度的带内，中间区域保持干净 */
.state-glow {
  position: absolute;
  inset: 0;
  pointer-events: none;
  will-change: opacity;
}
.has-alert .state-glow {
  background:
    linear-gradient(to bottom, rgba(239, 68, 68, 0.5), rgba(239, 68, 68, 0) 110px),
    linear-gradient(to top,    rgba(239, 68, 68, 0.5), rgba(239, 68, 68, 0) 110px),
    linear-gradient(to left,   rgba(239, 68, 68, 0.38), rgba(239, 68, 68, 0) 90px),
    linear-gradient(to right,  rgba(239, 68, 68, 0.38), rgba(239, 68, 68, 0) 90px);
  animation: alertBreath 2.6s ease-in-out infinite;
}
.no-alert .state-glow {
  background:
    linear-gradient(to bottom, rgba(16, 185, 129, 0.3), rgba(16, 185, 129, 0) 110px),
    linear-gradient(to top,    rgba(16, 185, 129, 0.3), rgba(16, 185, 129, 0) 110px),
    linear-gradient(to left,   rgba(16, 185, 129, 0.22), rgba(16, 185, 129, 0) 90px),
    linear-gradient(to right,  rgba(16, 185, 129, 0.22), rgba(16, 185, 129, 0) 90px);
  animation: calmBreath 5s ease-in-out infinite;
}
@keyframes alertBreath { 0%, 100% { opacity: 0.35; } 50% { opacity: 1; } }
@keyframes calmBreath { 0%, 100% { opacity: 0.3; } 50% { opacity: 0.7; } }

.board-head,
.board-body { position: relative; z-index: 1; }

.board-head {
  flex: 0 0 auto;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  padding: max(env(safe-area-inset-top), 6px) 12px 6px;
  border-bottom: 1px solid rgba(96, 165, 250, 0.18);
}
.board-brand { display: flex; align-items: center; gap: 7px; min-width: 0; }
.board-mark {
  width: 26px; height: 26px; flex: 0 0 26px;
  display: flex; align-items: center; justify-content: center;
  border-radius: 8px; font-size: 14px; font-weight: 800;
  color: #fff; background: linear-gradient(135deg, #1677ff, #0b3f78);
}
.board-title { font-size: 13px; font-weight: 800; white-space: nowrap; }
.board-region { font-size: 9px; color: rgba(190, 219, 255, 0.55); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.board-head-right { display: flex; align-items: center; gap: 7px; flex: 0 0 auto; }
.board-clock { font-size: 13px; font-variant-numeric: tabular-nums; letter-spacing: 0.5px; }
.board-icon-btn {
  width: 24px; height: 24px; flex: 0 0 24px;
  display: flex; align-items: center; justify-content: center;
  border: 1px solid rgba(125, 190, 255, 0.3);
  border-radius: 7px; padding: 0;
  color: #d7eaff; background: rgba(22, 119, 255, 0.12);
  cursor: pointer;
}
.board-icon-btn.exit { border-color: rgba(248, 113, 113, 0.35); background: rgba(220, 38, 38, 0.16); color: #ffd7d7; }
.status-dot {
  width: 9px; height: 9px; flex: 0 0 9px; border-radius: 50%;
  background: #34d399; box-shadow: 0 0 8px rgba(52, 211, 153, 0.8);
}

/* 角落小雷达 */
.radar-badge {
  position: relative; display: block; width: 20px; height: 20px; flex: 0 0 20px;
  border-radius: 50%; overflow: hidden;
  border: 1px solid rgba(96, 165, 250, 0.5);
  background: repeating-radial-gradient(circle, transparent 0, transparent 3px, rgba(96, 165, 250, 0.5) 3.5px, transparent 4px);
}
.radar-badge.alert { border-color: rgba(248, 113, 113, 0.7); background: repeating-radial-gradient(circle, transparent 0, transparent 3px, rgba(248, 113, 113, 0.55) 3.5px, transparent 4px); }
.radar-badge::before {
  content: ''; position: absolute; inset: 0; border-radius: 50%;
  background: conic-gradient(from 0deg, transparent 0deg, rgba(59, 130, 246, 0.1) 30deg, rgba(96, 165, 250, 0.8) 58deg, transparent 62deg);
  animation: radarSpin 3s linear infinite;
}
.radar-badge.alert::before { background: conic-gradient(from 0deg, transparent 0deg, rgba(248, 113, 113, 0.15) 30deg, rgba(248, 113, 113, 0.85) 58deg, transparent 62deg); }
.radar-badge i { position: absolute; left: 50%; top: 50%; width: 3px; height: 3px; margin: -1.5px 0 0 -1.5px; border-radius: 50%; background: #93c5fd; }
.radar-badge.alert i { background: #f87171; }
@keyframes radarSpin { to { transform: rotate(360deg); } }

.board-body {
  flex: 1; min-height: 0;
  display: flex; flex-direction: column; gap: 6px;
  padding: 6px 12px calc(env(safe-area-inset-bottom, 0px) + 8px);
}

/* 压缩后的顶部总数条 */
.board-hero {
  flex: 0 0 auto;
  display: flex; align-items: baseline; gap: 7px;
  padding: 2px 0 5px; border-bottom: 1px solid rgba(96, 165, 250, 0.16);
}
.hero-label { font-size: 10px; letter-spacing: 2px; color: rgba(190, 219, 255, 0.7); }
.hero-value {
  font-size: clamp(34px, 10vw, 56px); line-height: 1; font-weight: 800;
  font-variant-numeric: tabular-nums; color: #fff;
  text-shadow: 0 0 20px rgba(59, 130, 246, 0.6);
}
.has-alert .hero-value { text-shadow: 0 0 24px rgba(248, 113, 113, 0.75); }
.hero-unit { font-size: 10px; color: rgba(190, 219, 255, 0.65); }
.hero-live { display: inline-flex; align-items: center; gap: 4px; font-size: 10px; color: rgba(190, 219, 255, 0.7); }
.hero-live i { width: 6px; height: 6px; border-radius: 50%; background: #34d399; }
.has-alert .hero-live i { background: #f87171; animation: dotPulse 1.5s ease-in-out infinite; }
@keyframes dotPulse { 50% { box-shadow: 0 0 0 6px rgba(248, 113, 113, 0); } }
.hero-meta { margin-left: auto; font-size: 9px; color: rgba(190, 219, 255, 0.5); }

/* 分组排版，一屏展示 */
.board-groups {
  flex: 1; min-height: 0;
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  grid-auto-rows: minmax(0, 1fr);
  gap: 6px;
}
.board-empty { grid-column: 1 / -1; align-self: center; text-align: center; font-size: 11px; color: rgba(190, 219, 255, 0.6); padding: 20px; }
.group-card {
  min-height: 0; display: flex; flex-direction: column; gap: 4px;
  padding: 6px 8px; border-radius: 9px;
  background: rgba(16, 42, 74, 0.7); border: 1px solid rgba(96, 165, 250, 0.18);
  backdrop-filter: blur(5px);
}
.group-head { display: flex; align-items: center; gap: 6px; flex: 0 0 auto; }
/* 组名字号固定，与最初版本一致 */
.group-head strong { min-width: 0; font-size: 12px; font-weight: 800; color: #d7eaff; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.group-head span { flex: 0 0 auto; font-size: 12px; font-weight: 800; color: #ff6b6b; font-variant-numeric: tabular-nums; }
/* 列数按卡片宽度自动适应（auto-fit），行高拉伸填满卡片高度，横竖屏都不留白 */
.group-items {
  flex: 1; min-height: 0; display: grid;
  grid-template-columns: repeat(auto-fit, minmax(max(var(--col-min, 92px), var(--max-col-pct, 40%)), 1fr));
  grid-auto-rows: minmax(var(--row-min, 26px), 1fr);
  gap: 3px 5px; align-content: stretch; overflow: hidden;
}
.group-item {
  display: flex; align-items: center; justify-content: space-between; gap: 3px;
  min-width: 0; padding: 2px 4px; border-radius: 5px;
  background: rgba(8, 26, 48, 0.7); border-left: 2px solid #ff6b6b;
}
.group-item span { flex: 1; min-width: 0; font-size: 12px; color: #cfe3fb; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
/* 报警项统一红色：数字、左边框、底色统一；0 报警仍灰化 */
.group-item b { flex: 0 0 auto; font-size: 12px; font-weight: 800; color: #ff6b6b; font-variant-numeric: tabular-nums; }
.group-item:not(.zero) { border-left-color: #ff6b6b; background: rgba(127, 29, 29, 0.36); }
.group-item.zero { border-left-color: #8fa8c8; opacity: 0.5; }
.group-item.zero b { color: #8fa8c8; }

/* 通知：图标 + 多条通知向上滚动 */
.board-notice {
  flex: 0 0 auto;
  display: flex; align-items: center; gap: 8px;
  height: 24px; padding: 0 9px; border-radius: 8px;
  background: rgba(8, 26, 48, 0.78); border: 1px solid rgba(96, 165, 250, 0.18);
  overflow: hidden;
}
.notice-icon { flex: 0 0 auto; display: flex; color: #93c5fd; }
.notice-marquee { flex: 1; min-width: 0; height: 100%; overflow: hidden; container-type: inline-size; }
.notice-empty { display: flex; align-items: center; height: 100%; font-size: 12px; color: rgba(190, 219, 255, 0.5); }
.notice-track { animation: noticeUp 9s linear infinite; }
.notice-line {
  display: flex; align-items: center; gap: 5px;
  height: 24px; min-width: 0; font-size: 12px; color: #d7eaff; white-space: nowrap;
}
.notice-line time { flex: 0 0 auto; color: rgba(190, 219, 255, 0.5); font-variant-numeric: tabular-nums; }
.notice-line b { flex: 0 0 auto; color: rgba(52, 211, 153, 0.9); font-weight: 700; }
.notice-dot { flex: 0 0 5px; width: 5px; height: 5px; border-radius: 50%; background: #34d399; }
.notice-dot.pending { background: #f87171; }
@keyframes noticeUp { from { transform: translateY(0); } to { transform: translateY(-50%); } }

/* 自定义指标面板 */
.custom-mask { position: fixed; inset: 0; z-index: 90; display: flex; align-items: center; justify-content: center; padding: 16px; background: rgba(2, 8, 18, 0.78); }
.custom-panel { width: min(620px, 100%); max-height: min(76vh, 620px); display: flex; flex-direction: column; border-radius: 12px; overflow: hidden; background: #0a1d36; border: 1px solid rgba(96, 165, 250, 0.35); }
.custom-head { flex: 0 0 auto; display: flex; align-items: center; justify-content: space-between; gap: 8px; padding: 9px 12px; border-bottom: 1px solid rgba(96, 165, 250, 0.2); }
.custom-head strong { font-size: 12px; }
.custom-actions { display: flex; gap: 5px; }
.custom-actions button { padding: 3px 8px; border: 1px solid rgba(96, 165, 250, 0.35); border-radius: 6px; background: rgba(22, 119, 255, 0.12); color: #d7eaff; font-size: 9.5px; font-weight: 700; cursor: pointer; }
.custom-actions button.primary { background: #1677ff; border-color: #1677ff; color: #fff; }
.custom-list { flex: 1; min-height: 0; overflow: auto; padding: 8px 12px 12px; }
.custom-group { margin-bottom: 10px; }
.custom-group-head { display: flex; align-items: center; justify-content: space-between; gap: 8px; padding: 4px 0; }
.custom-group-head strong { font-size: 10.5px; color: #93c5fd; }
.custom-group-head button { border: 0; background: transparent; color: #60a5fa; font-size: 9px; cursor: pointer; }
.custom-item { display: flex; align-items: center; gap: 6px; padding: 3px 4px; border-radius: 5px; cursor: pointer; }
.custom-item:nth-child(even) { background: rgba(96, 165, 250, 0.06); }
.custom-item input { accent-color: #1677ff; width: 13px; height: 13px; }
.custom-item span { flex: 1; font-size: 10px; color: #d7eaff; }
.custom-item em { font-size: 10px; font-style: normal; color: #fff; font-variant-numeric: tabular-nums; }

@media (orientation: landscape) {
  .board-head { padding-top: max(env(safe-area-inset-top), 4px); }
  .board-groups { grid-template-columns: repeat(3, minmax(0, 1fr)); }
  .group-items { --col-min: 84px; --row-min: 18px; }
}
@media (orientation: landscape) and (min-width: 900px) {
  .board-groups { grid-template-columns: repeat(3, minmax(0, 1fr)); }
}
@media (min-width: 700px) and (orientation: portrait) {
  .board-groups { grid-template-columns: repeat(3, minmax(0, 1fr)); }
}
@media (max-height: 700px) {
  .board-body { gap: 4px; padding-top: 4px; }
  .group-card { padding: 4px 6px; }
  .group-items { gap: 2px 4px; }
}

/* 竖屏空间富余：放大文字，列数按卡片宽度自动适应，行高拉伸填满卡片 */
@media (orientation: portrait) {
  .group-items {
    --col-min: calc(clamp(68px, 14vw, 105px) * var(--free-scale, 1));
    --row-min: calc(clamp(22px, 3vh, 28px) * var(--free-scale, 1));
    align-content: stretch; row-gap: 3px; column-gap: 5px;
  }
  .board-notice { height: clamp(28px, 4vh, 34px); }
  .notice-line { height: clamp(28px, 4vh, 34px); }
  .notice-icon svg { width: clamp(13px, 3.1vmin, 18px); height: clamp(13px, 3.1vmin, 18px); }
}
@media (orientation: landscape) {
  .group-items { align-content: stretch; }
  .board-notice, .notice-line { height: clamp(24px, 6vmin, 30px); }
  .notice-icon svg { width: clamp(12px, 3.1vmin, 17px); height: clamp(12px, 3.1vmin, 17px); }
}
</style>
