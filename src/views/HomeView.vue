<script setup>
import { ref, computed, watch } from 'vue'
import {
  appState, dataVersion, lastUpdateTime,
  openMonitor, switchTab, openStationDetail, openWarningDetail, openVideo, openPlan
} from '../stores/appState'
import { waterApiService } from '../services/waterApi'
import { mockData } from '../data/mockData'
import { warnLevelTagClass } from '../utils/ui'
import CountUp from '../components/CountUp.vue'

const rains = ref([])
const waters = ref([])
const reservoirs = ref([])
const warnings = ref([])

async function load() {
  const rf = appState.regionFilter
  const [r, w, res, warn] = await Promise.all([
    waterApiService.getRealTimeRainData(rf),
    waterApiService.getRealTimeWaterData(rf),
    waterApiService.getReservoirData(rf),
    waterApiService.getWarningList(rf)
  ])
  rains.value = r
  waters.value = w
  reservoirs.value = res
  warnings.value = warn
}

watch(() => [appState.regionFilter, dataVersion.value], load, { immediate: true })

const kpis = computed(() => {
  const totalRainSt = rains.value.length
  const abnormalRain = rains.value.filter(r => r.status !== '正常').length
  const normalSt = totalRainSt - abnormalRain
  const exceedRivers = waters.value.filter(w => w.status === '超警' || w.status === '超保证').length
  const exceedRes = reservoirs.value.filter(r => r.status === '超汛限').length
  const maxRainObj = [...rains.value].sort((a, b) => b.rain24h - a.rain24h)[0]
  const maxWaterObj = [...waters.value].sort((a, b) => b.waterLevel - a.waterLevel)[0]
  return [
    { label: '雨量站总数', val: totalRainSt, unit: '处', cls: 'info', act: () => openMonitor('rain') },
    { label: '正常站点', val: normalSt, unit: '处', cls: 'ok', act: () => openMonitor('rain') },
    { label: '异常/暴雨站', val: abnormalRain, unit: '处', cls: abnormalRain > 0 ? 'warn' : '', act: () => openMonitor('rain') },
    { label: '当前预警', val: warnings.value.length, unit: '条', cls: warnings.value.length > 0 ? 'danger' : '', act: () => switchTab('warning') },
    { label: '超警河道', val: exceedRivers, unit: '条', cls: exceedRivers > 0 ? 'danger' : 'ok', act: () => openMonitor('water') },
    { label: '超汛限水库', val: exceedRes, unit: '座', cls: exceedRes > 0 ? 'danger' : 'ok', act: () => openMonitor('reservoir') },
    { label: '最大24h雨量', val: maxRainObj ? maxRainObj.rain24h : 0, unit: 'mm', cls: 'warn', act: () => maxRainObj && openStationDetail(maxRainObj.stcd) },
    { label: '最高河道水位', val: maxWaterObj ? maxWaterObj.waterLevel.toFixed(2) : '--', unit: 'm', cls: 'info', act: () => maxWaterObj && openStationDetail(maxWaterObj.stcd) }
  ]
})

const maxRain = computed(() => ({
  max1h: rains.value.length ? Math.max(...rains.value.map(r => r.rain1h)) : 0,
  max3h: rains.value.length ? Math.max(...rains.value.map(r => r.rain3h)) : 0,
  max6h: rains.value.length ? Math.max(...rains.value.map(r => r.rain6h)) : 0,
  max24h: rains.value.length ? Math.max(...rains.value.map(r => r.rain24h)) : 0
}))

const sortedRains = computed(() =>
  [...rains.value].sort((a, b) => b[appState.homeRainSort] - a[appState.homeRainSort])
)

const topRain = computed(() => sortedRains.value[0])

const sortedWaters = computed(() => {
  const sorted = [...waters.value].sort((a, b) => (b.status === '超警' ? 1 : 0) - (a.status === '超警' ? 1 : 0))
  return sorted.slice(0, 4)
})

const homeWarnings = computed(() => warnings.value.slice(0, 3))

const favItems = computed(() => {
  void dataVersion.value
  const items = []
  appState.favorites.forEach(code => {
    const r = mockData.rainStations.find(x => x.stcd === code)
    if (r) items.push({ code, name: r.stationName, sub: `${r.area} · 雨量站`, val: `1h: ${r.rain1h}mm / 24h: ${r.rain24h}mm`, status: r.status })
    const w = mockData.waterStations.find(x => x.stcd === code)
    if (w) items.push({ code, name: `${w.riverName}·${w.stationName}`, sub: `${w.area} · 水文站`, val: `水位 ${w.waterLevel.toFixed(2)}m (${w.trend})`, status: w.status })
    const res = mockData.reservoirs.find(x => x.reservoirCode === code)
    if (res) items.push({ code, name: res.reservoirName, sub: `${res.area} · 水库`, val: `库水位 ${res.waterLevel.toFixed(2)}m (汛限${res.floodLimitLevel}m)`, status: res.status })
  })
  return items
})

function waterStatusClass(status) {
  if (status === '超警') return 'tag-red'
  if (status === '接近警戒') return 'tag-yellow'
  return 'tag-normal'
}

function favStatusClass(status) {
  return (status === '正常' || status === '正常蓄水') ? 'tag-normal' : 'tag-red'
}
</script>

<template>
  <section class="tab-page">
    <!-- 1. 防汛态势摘要 -->
    <div class="card">
      <div class="card-header">
        <div class="card-title">防汛态势总览</div>
        <span style="font-size:11px;color:var(--text-muted)">更新: {{ lastUpdateTime === '刚刚' ? '刚刚' : lastUpdateTime }}</span>
      </div>
      <div class="kpi-grid">
        <div v-for="(k, idx) in kpis" :key="idx" class="kpi-item" :class="k.cls" @click="k.act()">
          <div class="kpi-val">
            <CountUp :value="k.val" /><span class="kpi-unit">{{ k.unit }}</span>
          </div>
          <div class="kpi-label">{{ k.label }}</div>
        </div>
      </div>
    </div>

    <!-- 快捷业务入口 -->
    <div class="quick-nav-grid">
      <div class="quick-btn" @click="openMonitor('rain')">
        <div class="quick-icon" style="background:linear-gradient(135deg,#1677FF,#0958D9)">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M20 16.2A4.5 4.5 0 0 0 17.5 8h-1.8A7 7 0 1 0 4 14.9" /><path d="M16 14v6" /><path d="M8 14v6" /><path d="M12 16v6" /></svg>
        </div>
        <span class="quick-label">实时监测</span>
      </div>
      <div class="quick-btn" @click="switchTab('stats', 'history')">
        <div class="quick-icon" style="background:linear-gradient(135deg,#0D9488,#0F766E)">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><polyline points="22 12 18 12 15 21 9 3 6 12 2 12" /></svg>
        </div>
        <span class="quick-label">历史查询</span>
      </div>
      <div class="quick-btn" @click="openVideo()">
        <div class="quick-icon" style="background:linear-gradient(135deg,#2563EB,#1D4ED8)">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><polygon points="23 7 16 12 23 17 23 7" /><rect x="1" y="5" width="15" height="14" rx="2" /></svg>
        </div>
        <span class="quick-label">视频监控</span>
      </div>
      <div class="quick-btn" @click="openPlan()">
        <div class="quick-icon" style="background:linear-gradient(135deg,#D97706,#B45309)">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" /><polyline points="14 2 14 8 20 8" /><line x1="16" y1="13" x2="8" y2="13" /><line x1="16" y1="17" x2="8" y2="17" /></svg>
        </div>
        <span class="quick-label">防汛预案</span>
      </div>
    </div>

    <!-- 2. 实时雨情摘要 -->
    <div class="card">
      <div class="card-header">
        <div class="card-title">实时雨情摘要</div>
        <div style="display:flex;align-items:center;gap:8px">
          <select v-model="appState.homeRainSort" class="select-ctrl" style="padding:3px 6px;font-size:11px;min-width:auto">
            <option value="rain1h">按1h雨量排序</option>
            <option value="rain3h">按3h雨量排序</option>
            <option value="rain24h">按24h雨量排序</option>
          </select>
          <span class="card-more" @click="openMonitor('rain')">全部 ▸</span>
        </div>
      </div>
      <div class="rain-summary-grid">
        <div class="rain-period-box"><div class="rain-period-val">{{ maxRain.max1h }}</div><div class="rain-period-lbl">1h最大(mm)</div></div>
        <div class="rain-period-box"><div class="rain-period-val">{{ maxRain.max3h }}</div><div class="rain-period-lbl">3h最大(mm)</div></div>
        <div class="rain-period-box"><div class="rain-period-val">{{ maxRain.max6h }}</div><div class="rain-period-lbl">6h最大(mm)</div></div>
        <div class="rain-period-box"><div class="rain-period-val">{{ maxRain.max24h }}</div><div class="rain-period-lbl">24h最大(mm)</div></div>
      </div>
      <div
        id="home-rain-highlight"
        style="background:var(--bg-sub);padding:7px 10px;border-radius:8px;font-size:11.5px;margin-bottom:8px;display:flex;justify-content:space-between;align-items:center"
      >
        <template v-if="topRain">
          <span>最大雨量站：<b style="color:var(--primary-light)">{{ topRain.stationName }}</b> ({{ topRain[appState.homeRainSort] }}mm)</span>
          <span>强降雨中心：<b>{{ topRain.area }}{{ topRain.county }}</b></span>
        </template>
        <span v-else>当前区域暂无降雨记录</span>
      </div>
      <div>
        <div
          v-for="(r, i) in sortedRains.slice(0, 4)"
          :key="r.stcd"
          class="list-item row-between"
          @click="openStationDetail(r.stcd)"
        >
          <div>
            <span
              style="display:inline-block;width:16px;height:16px;border-radius:4px;text-align:center;font-size:10.5px;font-weight:700;margin-right:5px"
              :style="{ background: i < 2 ? 'var(--red-bg)' : 'var(--bg-sub)', color: i < 2 ? 'var(--red-warn)' : 'var(--text-sub)' }"
            >{{ i + 1 }}</span>
            <strong>{{ r.stationName }}</strong>
            <span style="font-size:11px;color:var(--text-muted);margin-left:4px">{{ r.area }}</span>
          </div>
          <div style="text-align:right">
            <span style="font-weight:800" :style="{ color: r[appState.homeRainSort] >= 50 ? 'var(--red-warn)' : 'var(--primary-light)' }">{{ r[appState.homeRainSort] }} mm</span>
            <div style="font-size:10.5px;color:var(--text-muted)">24h累计 {{ r.rain24h }}mm</div>
          </div>
        </div>
      </div>
    </div>

    <!-- 3. 重点河道水情 -->
    <div class="card">
      <div class="card-header">
        <div class="card-title">重点河道水情</div>
        <span class="card-more" @click="openMonitor('water')">水情/水库 ▸</span>
      </div>
      <div>
        <div v-for="w in sortedWaters" :key="w.stcd" class="list-item" @click="openStationDetail(w.stcd)">
          <div class="row-between">
            <div>
              <strong style="font-size:13.5px">{{ w.riverName }} · {{ w.stationName }}</strong>
              <span style="font-size:11px;color:var(--text-muted);margin-left:4px">{{ w.area }}</span>
            </div>
            <span class="tag" :class="waterStatusClass(w.status)">{{ w.status }}</span>
          </div>
          <div class="row-between" style="margin-top:5px;font-size:12px">
            <span>
              当前水位：<b style="font-size:14px" :style="{ color: w.status === '超警' ? 'var(--red-warn)' : 'var(--primary-light)' }">{{ w.waterLevel.toFixed(2) }}m</b>
              <small style="color:var(--text-sub)">({{ w.trend }} {{ w.changeRate }})</small>
            </span>
            <span style="color:var(--text-sub)">流量 <b>{{ w.flow }}</b> m³/s</span>
          </div>
          <div class="row-between" style="margin-top:4px;font-size:11px;color:var(--text-muted)">
            <span>警戒 {{ w.warningLevel.toFixed(2) }}m / 保证 {{ w.guaranteeLevel.toFixed(2) }}m</span>
            <span v-if="w.exceedVal > 0" style="color:var(--red-warn);font-weight:700">超警 +{{ w.exceedVal.toFixed(2) }}m (持续{{ w.exceedHours }})</span>
            <span v-else>更新 {{ w.updateTime }}</span>
          </div>
        </div>
        <div v-if="!sortedWaters.length" style="color:var(--text-muted);text-align:center;padding:12px">当前筛选区域暂无河道水文站</div>
      </div>
    </div>

    <!-- 4. 最新预警信息 -->
    <div class="card">
      <div class="card-header">
        <div class="card-title">最新预警信息</div>
        <span class="card-more" @click="switchTab('warning')">预警中心 ▸</span>
      </div>
      <div>
        <div v-for="w in homeWarnings" :key="w.warningId" class="list-item" @click="openWarningDetail(w.warningId)">
          <div class="row-between">
            <div style="display:flex;align-items:center;gap:6px">
              <span class="tag" :class="warnLevelTagClass(w.warningLevel)">{{ w.warningLevel }}预警</span>
              <strong style="font-size:13px">{{ w.title }}</strong>
            </div>
            <span style="font-size:11px;color:var(--text-muted)">{{ w.warningTime.slice(11) }}</span>
          </div>
          <div class="row-between" style="margin-top:4px;font-size:11.5px;color:var(--text-sub)">
            <span>{{ w.area }} · {{ w.warningType }}</span>
            <span>{{ w.publisher }}</span>
          </div>
        </div>
        <div v-if="!homeWarnings.length" style="color:var(--text-muted);text-align:center;padding:12px">当前区域暂无生效预警</div>
      </div>
    </div>

    <!-- 5. 重点关注站点 -->
    <div class="card">
      <div class="card-header">
        <div class="card-title">我的关注站点</div>
        <span class="card-more" @click="openMonitor('rain')">+ 添加关注</span>
      </div>
      <div>
        <div v-for="(it, idx) in favItems" :key="it.code + idx" class="list-item row-between" @click="openStationDetail(it.code)">
          <div>
            <strong>★ {{ it.name }}</strong>
            <div style="font-size:11px;color:var(--text-muted)">{{ it.sub }}</div>
          </div>
          <div style="text-align:right">
            <div style="font-weight:700;font-size:12px">{{ it.val }}</div>
            <span class="tag" :class="favStatusClass(it.status)" style="margin-top:2px">{{ it.status }}</span>
          </div>
        </div>
        <div v-if="!favItems.length" style="text-align:center;color:var(--text-muted);padding:10px">暂未关注测站，点击右上角添加</div>
      </div>
    </div>
  </section>
</template>
