<script setup>
import { ref, computed, watch, nextTick, onMounted } from 'vue'
import { appState, dataVersion, openStationDetail } from '../stores/appState'
import { waterApiService } from '../services/waterApi'
import { mockData } from '../data/mockData'
import ChartCanvas from '../components/ChartCanvas.vue'

const stats = appState.stats

const subtabs = [
  { key: 'period', label: '时段统计' },
  { key: 'history', label: '历史查询' },
  { key: 'analysis', label: '综合研判' }
]

const domains = [
  { key: 'rain', label: '雨量时段统计' },
  { key: 'water', label: '水情时段统计' },
  { key: 'reservoir', label: '水库统计' }
]

const hourChips = [1, 3, 6, 12, 24, 48, 72]

function switchSubtab(sub) {
  stats.subtab = sub
  if (sub === 'history') {
    ensureHistStation()
    if (histStation.value) loadHistory()
  }
}

/* ---------------- 子模块A：时段统计 ---------------- */
const periodRain = ref(null)
const periodWater = ref(null)
const periodRes = ref(null)
const customStart = ref('')
const customEnd = ref('')

async function loadPeriod() {
  const dom = stats.periodDomain
  const h = stats.periodHours === 'custom' ? 36 : Number(stats.periodHours)
  if (dom === 'rain') {
    const rains = await waterApiService.getRealTimeRainData(appState.regionFilter)
    const scale = h <= 1 ? 0.22 : h <= 3 ? 0.45 : h <= 6 ? 0.68 : h <= 12 ? 0.85 : h <= 24 ? 1.0 : h <= 48 ? 1.25 : 1.42
    const computedList = rains.map(r => ({
      name: r.stationName,
      area: r.area,
      val: Number((r.rain24h * scale).toFixed(1))
    })).sort((a, b) => b.val - a.val)
    const avg = (computedList.reduce((s, x) => s + x.val, 0) / (computedList.length || 1)).toFixed(1)
    const maxSt = computedList[0] || { name: '-', val: 0 }
    periodRain.value = {
      h,
      avg,
      maxSt,
      heavyCount: computedList.filter(x => x.val >= 50).length,
      torrentialCount: computedList.filter(x => x.val >= 100).length,
      bars: computedList.slice(0, 7).map(x => ({ label: x.name.replace(/雨量站|站/g, ''), value: x.val }))
    }
  } else if (dom === 'water') {
    const waters = await waterApiService.getRealTimeWaterData(appState.regionFilter)
    const topW = waters[0] || mockData.waterStations[0]
    const hist = await waterApiService.getHistoricalData('waterLevel', topW.stcd, 1)
    periodWater.value = { topW, series: hist.series, warnLine: topW.warningLevel }
  } else {
    const resList = await waterApiService.getReservoirData(appState.regionFilter)
    periodRes.value = {
      list: resList,
      totalStorage: resList.reduce((s, r) => s + r.storage, 0).toFixed(2),
      overCount: resList.filter(r => r.status === '超汛限').length
    }
  }
}

watch(() => [stats.periodDomain, stats.periodHours, appState.regionFilter, dataVersion.value], loadPeriod, { immediate: true })

function setPeriodHours(h) {
  stats.periodHours = h
}

/* ---------------- 子模块B：历史查询 ---------------- */
const histStation = ref('')
const history = ref(null)
const inspectText = ref('点击图表查看时刻数值')

const histOptions = computed(() => {
  const t = stats.histType
  if (t === 'rain') return mockData.rainStations.map(s => ({ value: s.stcd, label: `${s.stationName} (${s.area})` }))
  if (t === 'waterLevel' || t === 'waterFlow') return mockData.waterStations.map(s => ({ value: s.stcd, label: `${s.riverName}·${s.stationName}` }))
  return mockData.reservoirs.map(s => ({ value: s.reservoirCode, label: `${s.reservoirName} (${s.area})` }))
})

const histUnit = computed(() => stats.histType === 'rain' ? 'mm' : stats.histType.includes('Level') ? 'm' : 'm³/s')

function ensureHistStation() {
  const opts = histOptions.value
  if (!opts.some(o => o.value === histStation.value)) {
    histStation.value = opts[0]?.value || ''
    return false
  }
  return true
}

async function loadHistory() {
  if (!histStation.value) return
  const days = stats.histDays === 'custom' ? 5 : Number(stats.histDays)
  const type = stats.histType
  const { series, warnVal } = await waterApiService.getHistoricalData(type, histStation.value, days)
  const validVals = series.filter(p => !p.missing && p.value !== null).map(p => p.value)
  const missingCount = series.filter(p => p.missing).length
  const maxV = validVals.length ? Math.max(...validVals) : 0
  const minV = validVals.length ? Math.min(...validVals) : 0
  const avgV = validVals.length ? (validVals.reduce((a, b) => a + b, 0) / validVals.length).toFixed(2) : 0
  const sumV = validVals.reduce((a, b) => a + b, 0).toFixed(1)
  history.value = {
    series,
    warnVal,
    missingCount,
    maxV,
    minV,
    avgV,
    sumV,
    validCount: validVals.length,
    unit: type === 'rain' ? 'mm' : type.includes('Level') ? 'm' : 'm³/s',
    type
  }
  inspectText.value = '点击图表查看时刻数值'
}

watch(
  () => [histOptions.value, histStation.value, stats.histType, stats.histDays, dataVersion.value],
  () => {
    if (!ensureHistStation()) return
    if (stats.subtab === 'history') loadHistory()
  }
)

function onHistoryPointSelect(pt) {
  inspectText.value = `${pt.time} → ${pt.missing ? '缺测' : pt.value + ' ' + (history.value?.unit || '')}`
}

function setHistDays(days) {
  stats.histDays = days
}

function toggleHistoryTableMode() {
  stats.histTableMode = !stats.histTableMode
}

/* 从预警详情/站点详情跳转来的联动查询 */
watch(() => stats.pendingHistory, ph => {
  if (!ph) return
  stats.subtab = 'history'
  stats.histType = ph.kind === 'reservoir' ? 'resLevel' : ph.kind === 'water' ? 'waterLevel' : 'rain'
  nextTick(() => {
    if (histOptions.value.some(o => o.value === ph.code)) histStation.value = ph.code
    stats.pendingHistory = null
  })
}, { immediate: true })

onMounted(() => {
  if (stats.subtab === 'history') {
    ensureHistStation()
    if (histStation.value) loadHistory()
  }
})

/* ---------------- 子模块C：综合研判 ---------------- */
const basinBars = [
  { label: '湘江流域', value: 123.5 },
  { label: '资水流域', value: 90.5 },
  { label: '沅江流域', value: 87.8 },
  { label: '澧水流域', value: 108.5 }
]

const warnSlices = [
  { label: '红色', value: 2, color: '#DC2626' },
  { label: '橙色', value: 2, color: '#EA580C' },
  { label: '黄色', value: 1, color: '#D97706' },
  { label: '蓝色', value: 1, color: '#2563EB' }
]

const curFlood = [69.2, 69.6, 70.1, 70.7, 71.3, 71.86].map((v, i) => ({ time: `${13 + i}:00`, value: v }))
const histFlood = [69.8, 70.4, 71.1, 71.6, 72.1, 72.35].map((v, i) => ({ time: `${13 + i}:00`, value: v }))
</script>

<template>
  <section class="tab-page">
    <div class="card" style="padding:8px">
      <div class="seg-tabs">
        <div
          v-for="s in subtabs"
          :key="s.key"
          class="seg-tab"
          :class="{ active: stats.subtab === s.key }"
          @click="switchSubtab(s.key)"
        >{{ s.label }}</div>
      </div>
    </div>

    <!-- 子模块A：时段统计 -->
    <div v-if="stats.subtab === 'period'">
      <div class="card">
        <div class="card-header">
          <div class="card-title">统计业务对象与时段</div>
        </div>
        <div class="seg-tabs" style="margin-bottom:8px">
          <div
            v-for="d in domains"
            :key="d.key"
            class="seg-tab"
            :class="{ active: stats.periodDomain === d.key }"
            @click="stats.periodDomain = d.key"
          >{{ d.label }}</div>
        </div>
        <div class="chip-row">
          <div
            v-for="h in hourChips"
            :key="h"
            class="chip"
            :class="{ active: stats.periodHours === h }"
            @click="setPeriodHours(h)"
          >{{ h }}小时</div>
          <div class="chip" :class="{ active: stats.periodHours === 'custom' }" @click="setPeriodHours('custom')">自定义</div>
        </div>
        <div v-if="stats.periodHours === 'custom'" style="display:flex;gap:6px;margin-top:4px;align-items:center;flex-wrap:wrap">
          <input v-model="customStart" type="datetime-local" class="input-ctrl" style="padding:5px;font-size:11px" />
          <span>至</span>
          <input v-model="customEnd" type="datetime-local" class="input-ctrl" style="padding:5px;font-size:11px" />
          <button class="btn btn-primary btn-sm" @click="loadPeriod()">计算</button>
        </div>
      </div>

      <!-- 雨量时段统计 -->
      <template v-if="stats.periodDomain === 'rain' && periodRain">
        <div class="card">
          <div class="card-header"><div class="card-title">近 {{ periodRain.h }} 小时区域雨量统计指标</div></div>
          <div class="kpi-grid">
            <div class="kpi-item info"><div class="kpi-val">{{ periodRain.avg }}<span class="kpi-unit">mm</span></div><div class="kpi-label">面平均雨量</div></div>
            <div class="kpi-item danger"><div class="kpi-val">{{ periodRain.maxSt.val }}<span class="kpi-unit">mm</span></div><div class="kpi-label">最大点雨量</div></div>
            <div class="kpi-item warn"><div class="kpi-val">{{ periodRain.heavyCount }}<span class="kpi-unit">站</span></div><div class="kpi-label">≥50mm暴雨站</div></div>
            <div class="kpi-item danger"><div class="kpi-val">{{ periodRain.torrentialCount }}<span class="kpi-unit">站</span></div><div class="kpi-label">≥100mm大暴雨</div></div>
          </div>
          <div style="font-size:11.5px;color:var(--text-sub);margin-top:8px">最大降雨站点：<b>{{ periodRain.maxSt.name }}</b>（{{ periodRain.maxSt.val }} mm）</div>
        </div>
        <div class="card">
          <div class="card-header"><div class="card-title">雨量站时段降雨排名柱状图 (mm)</div></div>
          <ChartCanvas kind="bar" :items="periodRain.bars" color="#1677FF" />
        </div>
      </template>

      <!-- 水情时段统计 -->
      <template v-else-if="stats.periodDomain === 'water' && periodWater">
        <div class="card">
          <div class="card-header"><div class="card-title">重点断面水情时段特征统计（{{ periodWater.topW.stationName }}）</div></div>
          <div class="kpi-grid">
            <div class="kpi-item danger"><div class="kpi-val">{{ periodWater.topW.waterLevel.toFixed(2) }}<span class="kpi-unit">m</span></div><div class="kpi-label">时段最高水位</div></div>
            <div class="kpi-item info"><div class="kpi-val">{{ (periodWater.topW.waterLevel - 1.95).toFixed(2) }}<span class="kpi-unit">m</span></div><div class="kpi-label">时段最低水位</div></div>
            <div class="kpi-item warn"><div class="kpi-val">{{ periodWater.topW.flow }}<span class="kpi-unit">m³/s</span></div><div class="kpi-label">洪峰流量</div></div>
            <div class="kpi-item danger"><div class="kpi-val">{{ periodWater.topW.exceedHours }}<span class="kpi-unit"></span></div><div class="kpi-label">超警持续时长</div></div>
          </div>
          <div style="font-size:11.5px;color:var(--text-sub);margin-top:8px">洪峰出现时间：今日 18:10 · 当前上涨速率：<b>{{ periodWater.topW.changeRate }}</b></div>
        </div>
        <div class="card">
          <div class="card-header"><div class="card-title">水位过程与警戒水位对比线</div></div>
          <ChartCanvas kind="line" :series="periodWater.series" :warn-line="periodWater.warnLine" color="#0F4C81" unit="m" />
        </div>
      </template>

      <!-- 水库统计 -->
      <template v-else-if="stats.periodDomain === 'reservoir' && periodRes">
        <div class="card">
          <div class="card-header"><div class="card-title">大中型水库蓄水与汛限占用统计</div></div>
          <div class="kpi-grid">
            <div class="kpi-item info"><div class="kpi-val">{{ periodRes.list.length }}<span class="kpi-unit">座</span></div><div class="kpi-label">监测水库数</div></div>
            <div class="kpi-item ok"><div class="kpi-val">{{ periodRes.totalStorage }}<span class="kpi-unit">亿m³</span></div><div class="kpi-label">当前总蓄水量</div></div>
            <div class="kpi-item danger"><div class="kpi-val">{{ periodRes.overCount }}<span class="kpi-unit">座</span></div><div class="kpi-label">超汛限水库</div></div>
            <div class="kpi-item warn"><div class="kpi-val">78.4<span class="kpi-unit">%</span></div><div class="kpi-label">防洪库容占用</div></div>
          </div>
        </div>
        <div class="card">
          <div class="card-header"><div class="card-title">水库入库 / 出库流量对比 (m³/s)</div></div>
          <div class="data-table-wrap">
            <table class="data-table">
              <tr><th>水库名称</th><th>库水位(m)</th><th>汛限(m)</th><th>入库流量</th><th>出库流量</th><th>状态</th></tr>
              <tr v-for="r in periodRes.list" :key="r.reservoirCode" style="cursor:pointer" @click="openStationDetail(r.reservoirCode)">
                <td><b>{{ r.reservoirName }}</b></td>
                <td :style="{ color: r.status === '超汛限' ? 'var(--red-warn)' : 'inherit', fontWeight: 700 }">{{ r.waterLevel.toFixed(2) }}</td>
                <td>{{ r.floodLimitLevel.toFixed(2) }}</td>
                <td>{{ r.inflow }}</td>
                <td>{{ r.outflow }}</td>
                <td><span class="tag" :class="r.status === '超汛限' ? 'tag-red' : 'tag-normal'">{{ r.status }}</span></td>
              </tr>
            </table>
          </div>
        </div>
      </template>
    </div>

    <!-- 子模块B：历史查询 -->
    <div v-if="stats.subtab === 'history'">
      <div class="card">
        <div class="card-header">
          <div class="card-title">历史水雨情过程查询</div>
          <button class="btn btn-outline btn-sm" @click="toggleHistoryTableMode()">{{ stats.histTableMode ? '切换过程曲线' : '切换数据表' }}</button>
        </div>
        <div class="filter-bar">
          <select v-model="stats.histType" class="select-ctrl" style="flex:1">
            <option value="rain">雨量站历史雨量 (mm)</option>
            <option value="waterLevel">河道水位历史 (m)</option>
            <option value="waterFlow">河道流量历史 (m³/s)</option>
            <option value="resLevel">水库水位历史 (m)</option>
            <option value="resInflow">水库入库流量 (m³/s)</option>
            <option value="resOutflow">水库出库流量 (m³/s)</option>
          </select>
          <select v-model="histStation" class="select-ctrl" style="flex:1">
            <option v-for="o in histOptions" :key="o.value" :value="o.value">{{ o.label }}</option>
          </select>
        </div>
        <div class="chip-row">
          <div class="chip" :class="{ active: stats.histDays === 1 }" @click="setHistDays(1)">最近24小时</div>
          <div class="chip" :class="{ active: stats.histDays === 3 }" @click="setHistDays(3)">最近3天</div>
          <div class="chip" :class="{ active: stats.histDays === 7 }" @click="setHistDays(7)">最近7天</div>
          <div class="chip" :class="{ active: stats.histDays === 30 }" @click="setHistDays(30)">最近30天</div>
          <div class="chip" :class="{ active: stats.histDays === 'custom' }" @click="setHistDays('custom')">自定义起止</div>
        </div>
        <div v-if="stats.histDays === 'custom'" style="display:flex;gap:6px;margin-top:4px;align-items:center;flex-wrap:wrap">
          <input type="date" class="input-ctrl" style="padding:5px;font-size:11.5px" />
          <span>至</span>
          <input type="date" class="input-ctrl" style="padding:5px;font-size:11.5px" />
          <button class="btn btn-primary btn-sm" @click="loadHistory()">查询</button>
        </div>
      </div>

      <template v-if="history">
        <div class="card">
          <div class="kpi-grid">
            <div class="kpi-item danger"><div class="kpi-val">{{ history.maxV }}<span class="kpi-unit">{{ history.unit }}</span></div><div class="kpi-label">最大值</div></div>
            <div class="kpi-item info"><div class="kpi-val">{{ history.minV }}<span class="kpi-unit">{{ history.unit }}</span></div><div class="kpi-label">最小值</div></div>
            <div class="kpi-item ok"><div class="kpi-val">{{ history.avgV }}<span class="kpi-unit">{{ history.unit }}</span></div><div class="kpi-label">平均值</div></div>
            <div class="kpi-item warn">
              <div class="kpi-val">{{ history.type === 'rain' ? history.sumV : history.validCount }}<span class="kpi-unit">{{ history.type === 'rain' ? 'mm' : '条' }}</span></div>
              <div class="kpi-label">{{ history.type === 'rain' ? '时段累计' : '有效记录' }}</div>
            </div>
          </div>
          <div
            v-if="history.missingCount > 0"
            style="margin-top:8px;font-size:11px;color:var(--orange-warn);background:var(--orange-bg);padding:5px 8px;border-radius:6px"
          >⚠ 缺测提示：该查询时段内存在 {{ history.missingCount }} 个通信缺测时段（已做断点标注，未做虚假插值填充）。</div>
        </div>

        <div class="card">
          <div class="card-header">
            <div class="card-title">{{ stats.histTableMode ? '历史整编数据明细表' : '历史时间序列过程曲线（点击看明细）' }}</div>
            <span v-if="!stats.histTableMode" style="font-size:11px;color:var(--primary-light)">{{ inspectText }}</span>
          </div>
          <div v-if="stats.histTableMode" class="data-table-wrap" style="max-height:280px">
            <table class="data-table">
              <tr><th>观测时间</th><th>监测值 ({{ history.unit }})</th><th>数据质量标识</th></tr>
              <tr v-for="(p, i) in [...history.series].reverse()" :key="i">
                <td>{{ p.time }}</td>
                <td>
                  <span v-if="p.missing" style="color:var(--red-warn)">缺测 (--)</span>
                  <b v-else>{{ p.value }}</b>
                </td>
                <td>
                  <span v-if="p.missing" class="tag tag-orange">通信缺测</span>
                  <span v-else class="tag tag-normal">正常遥测</span>
                </td>
              </tr>
            </table>
          </div>
          <ChartCanvas
            v-else
            kind="line"
            :series="history.series"
            :warn-line="history.warnVal"
            :color="history.type === 'rain' ? '#1677FF' : '#0D9488'"
            :unit="history.unit"
            :on-point-select="onHistoryPointSelect"
          />
        </div>
      </template>
    </div>

    <!-- 子模块C：综合研判 -->
    <div v-if="stats.subtab === 'analysis'">
      <div class="card">
        <div class="card-header"><div class="card-title">四大流域 24h 平均降雨对比 (mm)</div></div>
        <ChartCanvas kind="bar" :items="basinBars" color="#0F4C81" height="190px" />
      </div>
      <div class="card">
        <div class="card-header"><div class="card-title">当前生效预警等级分布</div></div>
        <div style="display:flex;align-items:center;gap:14px">
          <ChartCanvas kind="donut" :slices="warnSlices" />
          <div style="flex:1;font-size:12px;line-height:1.9">
            <div><span class="tag tag-red">红色预警</span> <b>2 条</b>（占 33.3%）</div>
            <div><span class="tag tag-orange">橙色预警</span> <b>2 条</b>（占 33.3%）</div>
            <div><span class="tag tag-yellow">黄色预警</span> <b>1 条</b>（占 16.7%）</div>
            <div><span class="tag tag-blue">蓝色预警</span> <b>1 条</b>（占 16.7%）</div>
          </div>
        </div>
      </div>
      <div class="card">
        <div class="card-header"><div class="card-title">典型洪水过程对比（2026当前 vs 2024典型年）</div></div>
        <ChartCanvas
          kind="line"
          :series="curFlood"
          :compare-series="histFlood"
          :warn-line="70.5"
          color="#DC2626"
          unit="m"
          height="190px"
        />
      </div>
    </div>
  </section>
</template>
