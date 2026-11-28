<script setup>
import { ref, computed, watch } from 'vue'
import { appState, dataVersion, openWarningDetail, openModal } from '../stores/appState'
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

async function load() {
  list.value = await waterApiService.getWarningList(appState.regionFilter)
}

watch(() => [appState.regionFilter, dataVersion.value], load, { immediate: true })

const filtered = computed(() => list.value.filter(w => {
  if (appState.warning.level !== 'ALL' && w.warningLevel !== appState.warning.level) return false
  if (appState.warning.type !== 'ALL' && w.warningType !== appState.warning.type) return false
  return true
}))
</script>

<template>
  <section class="tab-page">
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
  </section>
</template>
