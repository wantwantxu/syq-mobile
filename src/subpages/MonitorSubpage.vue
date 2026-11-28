<script setup>
import { ref, computed, watch } from 'vue'
import { appState, dataVersion, closeSubpage, openStationDetail, openVideo, switchTab } from '../stores/appState'
import { waterApiService } from '../services/waterApi'

const monitor = appState.monitor

const typeTabs = [
  { key: 'rain', label: '雨情' },
  { key: 'water', label: '水情' },
  { key: 'reservoir', label: '水库' },
  { key: 'flow', label: '流量' },
  { key: 'gate', label: '工情' },
  { key: 'video', label: '视频' }
]

const rainList = ref([])
const waterList = ref([])
const reservoirList = ref([])
const gateList = ref([])
const videoList = ref([])
const loading = ref(false)

const kw = computed(() => (monitor.search || '').trim().toLowerCase())

async function loadList() {
  loading.value = true
  const rf = appState.regionFilter
  const t = monitor.type
  try {
    if (t === 'rain') rainList.value = await waterApiService.getRealTimeRainData(rf)
    else if (t === 'water' || t === 'flow') waterList.value = await waterApiService.getRealTimeWaterData(rf)
    else if (t === 'reservoir') reservoirList.value = await waterApiService.getReservoirData(rf)
    else if (t === 'gate') gateList.value = await waterApiService.getGateData(rf)
    else if (t === 'video') videoList.value = await waterApiService.getVideoList(rf)
  } finally {
    loading.value = false
  }
}

watch(() => [monitor.type, appState.regionFilter, dataVersion.value], loadList, { immediate: true })

const rainFiltered = computed(() => {
  let list = rainList.value.filter(r => {
    if (kw.value && !r.stationName.toLowerCase().includes(kw.value) && !r.stcd.includes(kw.value) && !r.area.includes(kw.value)) return false
    if (monitor.statusFilter === 'ABNORMAL' && r.status === '正常') return false
    if (monitor.statusFilter === 'NORMAL' && r.status !== '正常') return false
    return true
  })
  if (monitor.sortMode === 'desc' || monitor.sortMode === 'default') list = [...list].sort((a, b) => b.rain24h - a.rain24h)
  if (monitor.sortMode === 'asc') list = [...list].sort((a, b) => a.rain24h - b.rain24h)
  return list
})

const waterFiltered = computed(() => {
  let list = waterList.value.filter(w => {
    if (kw.value && !w.stationName.includes(kw.value) && !w.riverName.includes(kw.value) && !w.area.includes(kw.value)) return false
    if (monitor.statusFilter === 'ABNORMAL' && w.status === '正常') return false
    if (monitor.statusFilter === 'NORMAL' && w.status !== '正常') return false
    return true
  })
  if (monitor.sortMode === 'default') {
    list = [...list].sort((a, b) => (b.status === '超警' ? 1 : 0) - (a.status === '超警' ? 1 : 0))
  }
  if (monitor.sortMode === 'desc') {
    list = [...list].sort((a, b) => (monitor.type === 'flow' ? b.flow - a.flow : b.waterLevel - a.waterLevel))
  }
  if (monitor.sortMode === 'asc') {
    list = [...list].sort((a, b) => (monitor.type === 'flow' ? a.flow - b.flow : a.waterLevel - b.waterLevel))
  }
  return list
})

function waterTagClass(s) {
  return s === '超警' ? 'tag-red' : s === '接近警戒' ? 'tag-yellow' : 'tag-normal'
}

function resTagClass(s) {
  return s === '超汛限' ? 'tag-red' : s === '接近汛限' ? 'tag-yellow' : 'tag-normal'
}

function goMap() {
  closeSubpage('monitor')
  switchTab('map')
}

function openVideoFromList(id) {
  closeSubpage('monitor')
  openVideo(id)
}
</script>

<template>
  <div class="subpage-overlay">
    <div class="subpage-header">
      <button class="icon-btn" @click="closeSubpage('monitor')">←</button>
      <strong style="font-size:15px">实时水雨情监测列表</strong>
      <button class="btn btn-sm" style="background:rgba(255,255,255,0.18);color:#fff" @click="goMap">切地图</button>
    </div>
    <div class="subpage-body">
      <div class="seg-tabs" style="margin-bottom:8px">
        <div
          v-for="t in typeTabs"
          :key="t.key"
          class="seg-tab"
          :class="{ active: monitor.type === t.key }"
          @click="monitor.type = t.key"
        >{{ t.label }}</div>
      </div>
      <div class="filter-bar">
        <input v-model="monitor.search" type="text" class="input-ctrl" placeholder="搜索站点名称 / 站码 / 河流..." />
        <select v-model="monitor.statusFilter" class="select-ctrl">
          <option value="ALL">全部状态</option>
          <option value="ABNORMAL">仅异常/超警</option>
          <option value="NORMAL">仅正常</option>
        </select>
        <select v-model="monitor.sortMode" class="select-ctrl">
          <option value="default">异常优先排序</option>
          <option value="desc">监测值降序</option>
          <option value="asc">监测值升序</option>
        </select>
      </div>

      <div v-if="loading" style="text-align:center;color:var(--text-muted);padding:20px">加载中...</div>

      <!-- 雨情 -->
      <template v-if="monitor.type === 'rain' && !loading">
        <div v-for="r in rainFiltered" :key="r.stcd" class="card" style="cursor:pointer" @click="openStationDetail(r.stcd)">
          <div class="row-between" style="margin-bottom:6px">
            <div>
              <strong>{{ r.stationName }}</strong>
              <span style="font-size:11px;color:var(--text-muted)">({{ r.stcd }})</span>
            </div>
            <span class="tag" :class="r.status === '正常' ? 'tag-normal' : 'tag-red'">{{ r.status }}</span>
          </div>
          <div style="font-size:11px;color:var(--text-sub);margin-bottom:6px">{{ r.area }}{{ r.county }} · {{ r.basin }} · 更新 {{ r.updateTime }}</div>
          <div class="rain-summary-grid" style="margin-bottom:0">
            <div class="rain-period-box"><div class="rain-period-val">{{ r.rain1h }}</div><div class="rain-period-lbl">1h(mm)</div></div>
            <div class="rain-period-box"><div class="rain-period-val">{{ r.rain3h }}</div><div class="rain-period-lbl">3h(mm)</div></div>
            <div class="rain-period-box"><div class="rain-period-val">{{ r.rain6h }}</div><div class="rain-period-lbl">6h(mm)</div></div>
            <div class="rain-period-box"><div class="rain-period-val">{{ r.rain24h }}</div><div class="rain-period-lbl">24h(mm)</div></div>
          </div>
        </div>
        <div v-if="!rainFiltered.length" style="text-align:center;color:var(--text-muted);padding:20px">无符合条件雨量站</div>
      </template>

      <!-- 水情 / 流量 -->
      <template v-if="(monitor.type === 'water' || monitor.type === 'flow') && !loading">
        <div v-for="w in waterFiltered" :key="w.stcd" class="card" style="cursor:pointer" @click="openStationDetail(w.stcd)">
          <div class="row-between" style="margin-bottom:5px">
            <strong>{{ w.riverName }} · {{ w.stationName }}</strong>
            <span class="tag" :class="waterTagClass(w.status)">{{ w.status }}</span>
          </div>
          <div class="row-between" style="font-size:12.5px;margin-bottom:4px">
            <span>水位：<b style="font-size:15px;color:var(--primary-light)">{{ w.waterLevel.toFixed(2) }} m</b> ({{ w.trend }} {{ w.changeRate }})</span>
            <span>流量：<b style="font-size:14px">{{ w.flow }} m³/s</b></span>
          </div>
          <div style="font-size:11px;color:var(--text-muted)">警戒 {{ w.warningLevel }}m | 保证 {{ w.guaranteeLevel }}m | {{ w.area }} · {{ w.updateTime }}</div>
        </div>
        <div v-if="!waterFiltered.length" style="text-align:center;color:var(--text-muted);padding:20px">无符合条件水文站</div>
      </template>

      <!-- 水库 -->
      <template v-if="monitor.type === 'reservoir' && !loading">
        <div v-for="r in reservoirList" :key="r.reservoirCode" class="card" style="cursor:pointer" @click="openStationDetail(r.reservoirCode)">
          <div class="row-between" style="margin-bottom:5px">
            <strong>{{ r.reservoirName }}</strong>
            <span class="tag" :class="resTagClass(r.status)">{{ r.status }}</span>
          </div>
          <div class="row-between" style="font-size:12.5px;margin-bottom:4px">
            <span>库水位：<b style="font-size:15px" :style="{ color: r.status === '超汛限' ? 'var(--red-warn)' : 'var(--primary-light)' }">{{ r.waterLevel.toFixed(2) }} m</b></span>
            <span>当前库容：<b>{{ r.storage }} 亿m³</b></span>
          </div>
          <div style="font-size:11px;color:var(--text-sub)">汛限水位：{{ r.floodLimitLevel }}m | 正常蓄水位：{{ r.normalLevel }}m | 入库 {{ r.inflow }} / 出库 {{ r.outflow }} m³/s</div>
        </div>
        <div v-if="!reservoirList.length" style="text-align:center;color:var(--text-muted);padding:20px">无水库数据</div>
      </template>

      <!-- 工情 -->
      <template v-if="monitor.type === 'gate' && !loading">
        <div v-for="g in gateList" :key="g.gateCode" class="card">
          <div class="row-between" style="margin-bottom:5px">
            <strong>{{ g.gateName }}</strong>
            <span class="tag tag-blue">{{ g.status }}</span>
          </div>
          <div style="font-size:12px;color:var(--text-sub)">闸门开启：<b>{{ g.openHoles }}</b>（开度 {{ g.gateOpening }}）</div>
          <div style="font-size:11.5px;margin-top:4px">闸上水位 {{ g.upstreamLevel }}m / 闸下 {{ g.downstreamLevel }}m · 泄量 <b>{{ g.discharge }} m³/s</b></div>
        </div>
        <div v-if="!gateList.length" style="text-align:center;color:var(--text-muted);padding:20px">无工情数据</div>
      </template>

      <!-- 视频 -->
      <template v-if="monitor.type === 'video' && !loading">
        <div v-for="v in videoList" :key="v.videoId" class="card" style="cursor:pointer" @click="openVideoFromList(v.videoId)">
          <div class="row-between">
            <strong>📹 {{ v.videoName }}</strong>
            <span class="tag" :class="v.videoStatus === '在线' ? 'tag-normal' : 'tag-gray'">{{ v.videoStatus }}</span>
          </div>
          <div style="font-size:11.5px;color:var(--text-sub);margin-top:4px">{{ v.area }} · {{ v.targetName }} · {{ v.protocol }}</div>
        </div>
        <div v-if="!videoList.length" style="text-align:center;color:var(--text-muted);padding:20px">无视频点位</div>
      </template>
    </div>
  </div>
</template>
