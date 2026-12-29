<script setup>
import { ref, computed, watch } from 'vue'
import {
  appState, dataVersion, toggleFavorite, closeSubpage,
  openVideo, focusStationOnMap, jumpToStationHistory
} from '../stores/appState'
import { waterApiService } from '../services/waterApi'
import ChartCanvas from '../components/ChartCanvas.vue'
import ReservoirMatrixPanel from '../components/ReservoirMatrixPanel.vue'
import ThreeDamsPanel from '../components/ThreeDamsPanel.vue'
import { getReservoirMatrix, getThreeDams } from '../data/reservoirMatrix'

const detail = ref(null)
const series = ref([])
const warnVal = ref(null)
const unit = ref('mm')
const kind = ref('rain')
const detailTab = ref('overview')

const code = computed(() => appState.stationCode)
const isFav = computed(() => !!code.value && appState.favorites.includes(code.value))
const title = computed(() => {
  const d = detail.value?.data
  if (!d) return '站点监测详情'
  return kind.value === 'reservoir' ? d.reservoirName : d.stationName
})

const matrixScore = computed(() =>
  detail.value?.kind === 'reservoir' ? getReservoirMatrix(detail.value.data).summary.score : null
)
const damsBrief = computed(() =>
  detail.value?.kind === 'reservoir' ? getThreeDams(detail.value.data) : null
)

async function load() {
  if (!code.value) return
  const d = await waterApiService.getStationDetail(code.value)
  if (!d) return
  detail.value = d
  kind.value = d.kind
  let hType = 'rain'
  if (d.kind === 'water') hType = 'waterLevel'
  else if (d.kind === 'reservoir') hType = 'resLevel'
  unit.value = hType === 'rain' ? 'mm' : 'm'
  const hist = await waterApiService.getHistoricalData(hType, code.value, 1)
  series.value = hist.series
  warnVal.value = hist.warnVal
}

watch(code, () => { detailTab.value = 'overview' })
watch([code, dataVersion], load, { immediate: true })

function goMap() {
  closeSubpage('station')
  focusStationOnMap(code.value)
}

function goHistory() {
  closeSubpage('station')
  jumpToStationHistory(code.value, kind.value)
}
</script>

<template>
  <div class="subpage-overlay">
    <div class="subpage-header">
      <button class="icon-btn" @click="closeSubpage('station')">←</button>
      <strong style="font-size:15px">{{ title }}</strong>
      <button
        class="btn btn-sm"
        style="background:rgba(255,255,255,0.2);color:#fff"
        @click="toggleFavorite(code)"
      >{{ isFav ? '★ 已关注' : '☆ 关注' }}</button>
    </div>
    <div class="subpage-body">
      <template v-if="detail">
        <div class="card">
          <div class="row-between" style="margin-bottom:8px">
            <div>
              <strong style="font-size:15px">{{ title }}</strong>
              <div style="font-size:11px;color:var(--text-muted)">站码：{{ detail.data.stcd || detail.data.reservoirCode }} · {{ detail.data.area }} · {{ detail.data.basin }}</div>
            </div>
            <span class="tag" :class="detail.data.status.includes('正常') ? 'tag-normal' : 'tag-red'">{{ detail.data.status }}</span>
          </div>
          <div style="font-size:11.5px;color:var(--text-sub);margin-bottom:10px">
            地理坐标：{{ detail.data.longitude }}°E, {{ detail.data.latitude }}°N · 数据更新时间：{{ detail.data.updateTime }}
          </div>

          <div v-if="kind === 'rain'" class="rain-summary-grid">
            <div class="rain-period-box"><div class="rain-period-val">{{ detail.data.rain1h }}</div><div class="rain-period-lbl">1h雨量(mm)</div></div>
            <div class="rain-period-box"><div class="rain-period-val">{{ detail.data.rain3h }}</div><div class="rain-period-lbl">3h雨量(mm)</div></div>
            <div class="rain-period-box"><div class="rain-period-val">{{ detail.data.rain6h }}</div><div class="rain-period-lbl">6h雨量(mm)</div></div>
            <div class="rain-period-box"><div class="rain-period-val">{{ detail.data.rain24h }}</div><div class="rain-period-lbl">24h雨量(mm)</div></div>
          </div>

          <div v-else-if="kind === 'water'" class="kpi-grid">
            <div class="kpi-item" :class="detail.data.status === '超警' ? 'danger' : 'info'">
              <div class="kpi-val">{{ detail.data.waterLevel.toFixed(2) }}<span class="kpi-unit">m</span></div>
              <div class="kpi-label">当前水位</div>
            </div>
            <div class="kpi-item warn">
              <div class="kpi-val">{{ detail.data.warningLevel.toFixed(2) }}<span class="kpi-unit">m</span></div>
              <div class="kpi-label">警戒水位</div>
            </div>
            <div class="kpi-item danger">
              <div class="kpi-val">{{ detail.data.guaranteeLevel.toFixed(2) }}<span class="kpi-unit">m</span></div>
              <div class="kpi-label">保证水位</div>
            </div>
            <div class="kpi-item ok">
              <div class="kpi-val">{{ detail.data.flow }}<span class="kpi-unit">m³/s</span></div>
              <div class="kpi-label">实时流量</div>
            </div>
          </div>

          <div v-else class="kpi-grid">
            <div class="kpi-item" :class="detail.data.status === '超汛限' ? 'danger' : 'info'">
              <div class="kpi-val">{{ detail.data.waterLevel.toFixed(2) }}<span class="kpi-unit">m</span></div>
              <div class="kpi-label">当前库水位</div>
            </div>
            <div class="kpi-item warn">
              <div class="kpi-val">{{ detail.data.floodLimitLevel.toFixed(2) }}<span class="kpi-unit">m</span></div>
              <div class="kpi-label">汛限水位</div>
            </div>
            <div class="kpi-item ok">
              <div class="kpi-val">{{ detail.data.storage }}<span class="kpi-unit">亿m³</span></div>
              <div class="kpi-label">当前库容</div>
            </div>
            <div class="kpi-item info">
              <div class="kpi-val">{{ detail.data.inflow }}/{{ detail.data.outflow }}</div>
              <div class="kpi-label">入/出库(m³/s)</div>
            </div>
          </div>
        </div>

        <!-- 水库专属：现代化管理矩阵 / 三个大坝 -->
        <div v-if="kind === 'reservoir'" class="seg-tabs" style="margin-bottom:10px">
          <div class="seg-tab" :class="{ active: detailTab === 'overview' }" @click="detailTab = 'overview'">监测概览</div>
          <div class="seg-tab" :class="{ active: detailTab === 'matrix' }" @click="detailTab = 'matrix'">管理矩阵</div>
          <div class="seg-tab" :class="{ active: detailTab === 'dams' }" @click="detailTab = 'dams'">三个大坝</div>
        </div>

        <template v-if="kind !== 'reservoir' || detailTab === 'overview'">
          <div v-if="kind === 'reservoir' && damsBrief" class="card">
            <div class="card-header">
              <div class="card-title">"三个大坝"建设概况</div>
              <span class="card-more" @click="detailTab = 'matrix'">管理矩阵 ▸</span>
            </div>
            <div class="res-entry-grid">
              <div class="res-entry" @click="detailTab = 'matrix'">
                <div class="res-entry-val" style="color:var(--primary-light)">{{ matrixScore }}<small>分</small></div>
                <div class="res-entry-lbl">矩阵建设指数</div>
              </div>
              <div class="res-entry" @click="detailTab = 'dams'">
                <div class="res-entry-val" style="color:#DC2626">{{ damsBrief.safety.progress }}<small>%</small></div>
                <div class="res-entry-lbl">安全大坝</div>
              </div>
              <div class="res-entry" @click="detailTab = 'dams'">
                <div class="res-entry-val" style="color:#10B981">{{ damsBrief.eco.progress }}<small>%</small></div>
                <div class="res-entry-lbl">生态大坝</div>
              </div>
              <div class="res-entry" @click="detailTab = 'dams'">
                <div class="res-entry-val" style="color:#2563EB">{{ damsBrief.smart.progress }}<small>%</small></div>
                <div class="res-entry-lbl">智能大坝</div>
              </div>
            </div>
            <div class="res-entry-note">依据水利部《关于推进安全大坝、生态大坝、智能大坝建设的指导意见》，以现代化水库运行管理矩阵为抓手统筹推进</div>
          </div>

          <div class="card">
            <div class="card-header"><div class="card-title">近 24 小时监测过程线</div></div>
            <ChartCanvas kind="line" :series="series" color="#1677FF" :warn-line="warnVal" :unit="unit" />
          </div>

          <div class="card">
            <div class="card-header"><div class="card-title">联动业务操作</div></div>
            <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px">
              <button class="btn btn-primary btn-sm" @click="goMap">GIS地图定位</button>
              <button class="btn btn-outline btn-sm" @click="openVideo()">查看视频监控</button>
              <button class="btn btn-outline btn-sm" @click="goHistory">多日历史查询</button>
            </div>
          </div>
        </template>

        <ReservoirMatrixPanel v-else-if="detailTab === 'matrix'" :reservoir="detail.data" />
        <ThreeDamsPanel v-else-if="detailTab === 'dams'" :reservoir="detail.data" />
      </template>
      <div v-else style="text-align:center;color:var(--text-muted);padding:30px">站点信息加载中...</div>
    </div>
  </div>
</template>

<style scoped>
.res-entry-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 7px;
}
.res-entry {
  background: var(--bg-sub);
  border: 1px solid var(--border);
  border-radius: 10px;
  padding: 9px 4px;
  text-align: center;
  cursor: pointer;
  transition: transform 0.12s, border-color 0.15s;
}
.res-entry:active { transform: scale(0.96); }
.res-entry-val {
  font-size: 18px;
  font-weight: 800;
  line-height: 1.2;
  font-variant-numeric: tabular-nums;
}
.res-entry-val small { font-size: 9.5px; font-weight: 500; margin-left: 1px; }
.res-entry-lbl { font-size: 10.5px; color: var(--text-sub); margin-top: 3px; }
.res-entry-note {
  font-size: 10.5px;
  color: var(--text-muted);
  line-height: 1.5;
  margin-top: 8px;
}
</style>
