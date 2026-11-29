<script setup>
import { ref, computed, watch } from 'vue'
import { appState, dataVersion, openWarningDetail, openModal, openAlarmItemModal } from '../stores/appState'
import { waterApiService } from '../services/waterApi'
import { warnLevelTagClass, warnLevelBorderColor } from '../utils/ui'

const levels = [
  { key: 'ALL', label: '全部' },
  { key: '红色', label: '红色' },
  { key: '橙色', label: '橙色' },
  { key: '黄色', label: '黄色' },
  { key: '蓝色', label: '蓝色' }
]

const warnTypes = ['ALL', '暴雨预警', '雨量预警', '河道水位预警', '河道流量预警', '洪水预报预警', '水库超汛限预警', '山洪风险预警', '工程安全预警', '设备异常预警']

const list = ref([])
const alarmGroups = ref([])
const alarmSearch = ref('')
const alarmMode = ref('ALL')
const alarmUpdatedAt = ref('')

async function load() {
  list.value = await waterApiService.getWarningList(appState.regionFilter)
}

async function loadAlarm() {
  alarmGroups.value = await waterApiService.getAlarmCategoryStats(appState.regionFilter)
  alarmUpdatedAt.value = new Date().toTimeString().slice(0, 5)
}

watch(() => [appState.regionFilter, dataVersion.value], () => {
  load()
  loadAlarm()
}, { immediate: true })

const filtered = computed(() => list.value.filter(w => {
  if (appState.warning.level !== 'ALL' && w.warningLevel !== appState.warning.level) return false
  if (appState.warning.type !== 'ALL' && w.warningType !== appState.warning.type) return false
  return true
}))

const totalItemCount = computed(() => alarmGroups.value.reduce((s, g) => s + g.items.length, 0))

const alarmSummary = computed(() => {
  let total = 0
  let high = 0
  let device = 0
  let drought = 0
  alarmGroups.value.forEach(g => {
    g.items.forEach(it => {
      total += it.count
      if (it.level === 'red' || it.level === 'orange') high += it.count
      if (g.groupId === 'GRP_REPORT_QUALITY' || g.groupId === 'GRP_DEVICE_GATE') device += it.count
      if (g.groupId === 'GRP_LOW_WATER') drought += it.count
    })
  })
  return { total, high, device, drought }
})

const filteredGroups = computed(() => {
  const kw = alarmSearch.value.trim().toLowerCase()
  return alarmGroups.value
    .map(g => {
      const items = g.items.filter(it => {
        if (kw && !it.name.toLowerCase().includes(kw)) return false
        if (alarmMode.value === 'ACTIVE' && it.count === 0) return false
        if (alarmMode.value === 'ZERO' && it.count > 0) return false
        return true
      })
      return { ...g, items, groupTotal: items.reduce((s, x) => s + x.count, 0) }
    })
    .filter(g => g.items.length)
})

function alarmBadge(it) {
  return it.count === 0 ? '正常' : (it.delta === '持平' ? '在警' : `较上时 ${it.delta}`)
}
</script>

<template>
  <section class="tab-page">
    <div class="card" style="padding:8px">
      <div class="seg-tabs">
        <div
          class="seg-tab"
          :class="{ active: appState.warning.subView === 'overview' }"
          @click="appState.warning.subView = 'overview'"
        >报警状态总览</div>
        <div
          class="seg-tab"
          :class="{ active: appState.warning.subView === 'list' }"
          @click="appState.warning.subView = 'list'"
        >预警处置列表</div>
      </div>
    </div>

    <!-- 子视图 A：报警状态总览 -->
    <template v-if="appState.warning.subView === 'overview'">
      <div class="card" style="padding:10px 12px">
        <div class="row-between" style="margin-bottom:8px">
          <div class="card-title" style="margin-bottom:0">全域报警状态数量监控</div>
          <span style="font-size:11px;color:var(--text-muted)">更新: {{ alarmUpdatedAt }} (模拟)</span>
        </div>
        <div class="kpi-grid" style="margin-bottom:8px">
          <div class="kpi-item danger">
            <div class="kpi-val">{{ alarmSummary.total }}<span class="kpi-unit">项次</span></div>
            <div class="kpi-label">活跃报警总数</div>
          </div>
          <div class="kpi-item warn">
            <div class="kpi-val">{{ alarmSummary.high }}<span class="kpi-unit">项次</span></div>
            <div class="kpi-label">红/橙高危报警</div>
          </div>
          <div class="kpi-item info">
            <div class="kpi-val">{{ alarmSummary.device }}<span class="kpi-unit">项次</span></div>
            <div class="kpi-label">报汛/设备异常</div>
          </div>
          <div class="kpi-item ok">
            <div class="kpi-val">{{ alarmSummary.drought }}<span class="kpi-unit">项次</span></div>
            <div class="kpi-label">枯水旱情报警</div>
          </div>
        </div>
        <div class="filter-bar" style="margin-bottom:0">
          <input
            v-model="alarmSearch"
            type="text"
            class="input-ctrl"
            placeholder="搜索报警类型（如：四段制、电站、枯水、开度...）"
          />
          <select v-model="alarmMode" class="select-ctrl">
            <option value="ALL">全部指标 ({{ totalItemCount }}项)</option>
            <option value="ACTIVE">仅看触发报警 (&gt;0)</option>
            <option value="ZERO">仅看正常零报警</option>
          </select>
        </div>
      </div>

      <div v-for="grp in filteredGroups" :key="grp.groupId" class="card">
        <div class="alarm-group-title">
          <span>{{ grp.groupName }}</span>
          <span class="tag" :class="grp.groupTotal > 0 ? 'tag-blue' : 'tag-gray'">触发 {{ grp.groupTotal }} 处</span>
        </div>
        <div class="alarm-stat-grid">
          <div
            v-for="it in grp.items"
            :key="it.code"
            class="alarm-stat-card"
            :class="it.count === 0 ? 'lvl-zero' : 'lvl-' + it.level"
            @click="openAlarmItemModal(it)"
          >
            <div class="alarm-card-top">
              <span class="alarm-card-name">{{ it.name }}</span>
            </div>
            <div class="row-between" style="margin-top:6px;align-items:flex-end">
              <div class="alarm-card-num">{{ it.count }}<span style="font-size:11px;font-weight:500;margin-left:2px">处</span></div>
              <span style="font-size:10px;color:var(--text-sub)">{{ alarmBadge(it) }} ▸</span>
            </div>
          </div>
        </div>
      </div>
      <div v-if="!filteredGroups.length" class="card" style="text-align:center;color:var(--text-muted);padding:24px">未检索到匹配的报警指标</div>
    </template>

    <!-- 子视图 B：预警处置列表 -->
    <template v-else>
      <div class="card" style="padding:10px 12px">
        <div class="row-between" style="margin-bottom:8px">
          <div class="card-title" style="margin-bottom:0">预警信息中心</div>
          <button class="btn btn-outline btn-sm" @click="openModal('threshold')">阈值规则说明</button>
        </div>
        <div class="seg-tabs" style="margin-bottom:8px">
          <div
            v-for="l in levels"
            :key="l.key"
            class="seg-tab"
            :class="{ active: appState.warning.level === l.key }"
            @click="appState.warning.level = l.key"
          >{{ l.label }}</div>
        </div>
        <div class="chip-row">
          <div
            v-for="t in warnTypes"
            :key="t"
            class="chip"
            :class="{ active: appState.warning.type === t }"
            @click="appState.warning.type = t"
          >{{ t === 'ALL' ? '全部分类' : t }}</div>
        </div>
      </div>

      <div>
        <div
          v-for="w in filtered"
          :key="w.warningId"
          class="card"
          :style="{ borderLeft: '4px solid ' + warnLevelBorderColor(w.warningLevel), cursor: 'pointer' }"
          @click="openWarningDetail(w.warningId)"
        >
          <div class="row-between" style="margin-bottom:6px">
            <div style="display:flex;align-items:center;gap:6px">
              <span class="tag" :class="warnLevelTagClass(w.warningLevel)">{{ w.warningLevel }}</span>
              <span class="tag tag-gray">{{ w.warningType }}</span>
            </div>
            <span style="font-size:11px;font-weight:700" :style="{ color: w.ackStatus ? 'var(--normal)' : 'var(--red-warn)' }">{{ w.warningStatus }}</span>
          </div>
          <div style="font-size:14px;font-weight:700;margin-bottom:5px">{{ w.title }}</div>
          <div style="background:var(--bg-sub);padding:7px 9px;border-radius:7px;font-size:12px;margin-bottom:6px">
            <div class="row-between">
              <span>关联测站：<b>{{ w.stationName }}</b> ({{ w.area }})</span>
              <span>当前值：<b style="color:var(--red-warn)">{{ w.currentValue }}</b></span>
            </div>
            <div style="font-size:11px;color:var(--text-sub);margin-top:2px">预警阈值：{{ w.threshold }}</div>
          </div>
          <div class="row-between" style="font-size:11px;color:var(--text-muted)">
            <span>发布：{{ w.publisher }}</span>
            <span>{{ w.warningTime }}</span>
          </div>
        </div>
        <div v-if="!filtered.length" class="card" style="text-align:center;color:var(--text-muted);padding:24px">当前筛选条件下暂无预警记录</div>
      </div>
    </template>
  </section>
</template>
