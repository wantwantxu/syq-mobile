<script setup>
import { ref, computed, watch } from 'vue'
import {
  appState, dataVersion, showToast, copyText, closeSubpage,
  focusStationOnMap, openStationDetail, jumpToStationHistory, openVideo, openPlan
} from '../stores/appState'
import { mockData } from '../data/mockData'
import { waterApiService } from '../services/waterApi'
import { warnLevelTagClass } from '../utils/ui'
import ChartCanvas from '../components/ChartCanvas.vue'

const series = ref([])
const warnVal = ref(null)
const unit = ref('m')
const ackNote = ref('')

const warning = computed(() => mockData.warnings.find(w => w.warningId === appState.warningId) || null)

const histKind = computed(() => {
  const w = warning.value
  if (!w) return 'water'
  if (w.stationCode.startsWith('RES')) return 'reservoir'
  return w.warningType.includes('雨') ? 'rain' : 'water'
})

async function loadChart() {
  const w = warning.value
  if (!w) return
  const hType = histKind.value === 'reservoir' ? 'resLevel' : histKind.value === 'rain' ? 'rain' : 'waterLevel'
  unit.value = hType === 'rain' ? 'mm' : 'm'
  const hist = await waterApiService.getHistoricalData(hType, w.stationCode, 1)
  series.value = hist.series
  warnVal.value = hist.warnVal
}

watch(() => appState.warningId, loadChart, { immediate: true })

function shareWarning() {
  const w = warning.value
  if (!w) return
  const text = `【防汛预警通报】${w.title}（${w.warningLevel}）| 区域：${w.area} | 当前监测值：${w.currentValue}（阈值：${w.threshold}）| 发布时间：${w.warningTime}（演示数据）`
  copyText(text)
}

function submitAck() {
  const w = warning.value
  if (!w) return
  const note = ackNote.value.trim()
  if (!note) {
    showToast('请先填写现场核实或叫应落实说明')
    return
  }
  w.ackStatus = true
  w.warningStatus = '已签收 · 核实记录已存档'
  ackNote.value = ''
  dataVersion.value++
  showToast('已记录值班签收与现场核实信息（正式业务需同步至指挥中心数据库）')
}

function goMap() {
  closeSubpage('warningDetail')
  focusStationOnMap(warning.value.stationCode)
}

function goHistory() {
  closeSubpage('warningDetail')
  jumpToStationHistory(warning.value.stationCode, histKind.value)
}
</script>

<template>
  <div class="subpage-overlay">
    <div class="subpage-header">
      <button class="icon-btn" @click="closeSubpage('warningDetail')">←</button>
      <strong style="font-size:15px">预警详情与值班处置</strong>
      <button class="btn btn-sm" style="background:rgba(255,255,255,0.2);color:#fff" @click="shareWarning">分享</button>
    </div>
    <div class="subpage-body">
      <template v-if="warning">
        <div class="card" :style="{ borderTop: '4px solid ' + (warning.warningLevel === '红色' ? 'var(--red-warn)' : 'var(--orange-warn)') }">
          <div class="row-between" style="margin-bottom:6px">
            <span class="tag" :class="warnLevelTagClass(warning.warningLevel)">{{ warning.warningLevel }}预警 · {{ warning.warningType }}</span>
            <span style="font-size:11px;color:var(--text-muted)">编号：{{ warning.warningId }}</span>
          </div>
          <h3 style="font-size:16px;margin-bottom:8px">{{ warning.title }}</h3>
          <div style="font-size:12px;color:var(--text-sub);line-height:1.6">
            <div><b>行政区域：</b>{{ warning.area }}（{{ warning.basin }}）</div>
            <div><b>关联对象：</b>{{ warning.targetObj }} · {{ warning.stationName }}</div>
            <div><b>当前监测值：</b><span style="color:var(--red-warn);font-weight:800;font-size:14px">{{ warning.currentValue }}</span></div>
            <div><b>预警阈值：</b>{{ warning.threshold }}</div>
            <div><b>发布单位：</b>{{ warning.publisher }}（{{ warning.warningTime }}）</div>
            <div><b>业务状态：</b><span style="font-weight:700;color:var(--primary-light)">{{ warning.warningStatus }}</span></div>
          </div>
        </div>

        <div class="card">
          <div class="card-header"><div class="card-title">预警成因与汛情研判</div></div>
          <p style="font-size:12.5px;color:var(--text-main);line-height:1.6">{{ warning.reason }}</p>
        </div>

        <div class="card">
          <div class="card-header"><div class="card-title">关联测站过程趋势</div></div>
          <ChartCanvas kind="line" :series="series" color="#DC2626" :warn-line="warnVal" :unit="unit" height="175px" />
        </div>

        <div class="card">
          <div class="card-header"><div class="card-title">联动处置与查询入口</div></div>
          <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:7px">
            <button class="btn btn-outline btn-sm" @click="goMap">查看地图</button>
            <button class="btn btn-outline btn-sm" @click="openStationDetail(warning.stationCode)">实时数据</button>
            <button class="btn btn-outline btn-sm" @click="goHistory">历史过程</button>
            <button class="btn btn-outline btn-sm" @click="openVideo(warning.videoId)">关联视频</button>
            <button class="btn btn-outline btn-sm" @click="openPlan(warning.planId)">关联预案</button>
            <button class="btn btn-primary btn-sm" @click="shareWarning">复制通报</button>
          </div>
        </div>

        <div class="card">
          <div class="card-header"><div class="card-title">基层值班签收与核实上报</div></div>
          <div style="font-size:11.5px;color:var(--text-sub);margin-bottom:8px;background:var(--yellow-bg);padding:8px;border-radius:7px">
            权限与规范说明：值班员仅可提交“值班签收”与“现场核实记录”，预警解除需经水文中心监测数据回落至阈值以下并由值班长审批生效，系统不支持单方面强制伪造解除。
          </div>
          <textarea
            v-model="ackNote"
            class="input-ctrl"
            style="width:100%;height:62px;margin-bottom:8px"
            placeholder="填写现场水尺复核、堤防巡查或转移叫应落实情况..."
          ></textarea>
          <div style="display:flex;gap:8px">
            <button class="btn btn-primary" style="flex:1" @click="submitAck">{{ warning.ackStatus ? '补充核实记录' : '值班签收并上报核实' }}</button>
          </div>
        </div>
      </template>
      <div v-else style="text-align:center;color:var(--text-muted);padding:30px">未找到该预警记录</div>
    </div>
  </div>
</template>
