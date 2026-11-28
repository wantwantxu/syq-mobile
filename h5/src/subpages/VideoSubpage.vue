<script setup>
import { ref, computed, watch } from 'vue'
import { appState, showToast, closeSubpage, focusStationOnMap } from '../stores/appState'
import { mockData } from '../data/mockData'

const activeId = ref(appState.videoId || mockData.videos[0].videoId)
const stageFull = ref(false)

watch(() => appState.videoId, v => {
  if (v) activeId.value = v
})

const activeVid = computed(() => mockData.videos.find(v => v.videoId === activeId.value) || mockData.videos[0])

const relWater = computed(() => {
  const v = activeVid.value
  return mockData.waterStations.find(w => w.stcd === v.stationCode) ||
    mockData.reservoirs.find(r => r.reservoirCode === v.stationCode) || null
})

const relRain = computed(() => mockData.rainStations[0])

function goMap() {
  closeSubpage('video')
  focusStationOnMap(activeVid.value.stationCode)
}
</script>

<template>
  <div class="subpage-overlay">
    <div class="subpage-header">
      <button class="icon-btn" @click="closeSubpage('video')">←</button>
      <strong style="font-size:15px">水文视频联网监控</strong>
      <span class="brand-badge">GB/T 28181 预留</span>
    </div>
    <div class="subpage-body">
      <div class="card" style="padding:10px">
        <div class="video-stage" :class="{ fullscreen: stageFull }">
          <div class="row-between" style="font-size:11px;z-index:2">
            <span style="background:rgba(0,0,0,0.55);padding:2px 7px;border-radius:4px">● {{ activeVid.videoName }}</span>
            <span :style="{ background: activeVid.videoStatus === '在线' ? '#10B981' : '#64748B' }" style="padding:2px 7px;border-radius:4px">{{ activeVid.videoStatus }}</span>
          </div>

          <div style="text-align:center;z-index:2;padding:8px">
            <div style="font-size:13px;font-weight:700;color:#93C5FD;margin-bottom:4px">
              {{ activeVid.videoStatus === '在线' ? '【模拟监控画面占位 · 未接入真实视频流】' : '【监控前端设备离线 · 链路重连中】' }}
            </div>
            <div style="font-size:11px;color:#CBD5E1">
              预留接入协议：{{ activeVid.protocol }}（支持海康/大华水利视频网关转码）
            </div>
            <div style="margin-top:8px;display:inline-flex;gap:10px;background:rgba(15,23,42,0.75);padding:5px 10px;border-radius:6px;font-size:11px">
              <span>水尺标高叠字：{{ relWater ? relWater.waterLevel.toFixed(2) + ' m' : '71.86 m' }}</span>
              <span>|</span>
              <span>OSD时间：2026-11-28 {{ activeVid.updateTime }}</span>
            </div>
          </div>

          <div class="row-between" style="font-size:11px;z-index:2">
            <div style="display:flex;gap:5px">
              <button class="btn btn-sm" style="background:rgba(255,255,255,0.18);color:#fff" @click="showToast('已发送模拟云台预置位1指令')">预置位1</button>
              <button class="btn btn-sm" style="background:rgba(255,255,255,0.18);color:#fff" @click="showToast('已模拟抓取水尺高清图片存档')">抓拍存档</button>
            </div>
            <button class="btn btn-sm" style="background:rgba(255,255,255,0.22);color:#fff" @click="stageFull = !stageFull">全屏切换</button>
          </div>
        </div>

        <div style="margin-top:10px;background:var(--blue-bg);padding:8px 10px;border-radius:8px;font-size:12px">
          <div class="row-between">
            <strong>关联测站：{{ activeVid.targetName }}</strong>
            <span style="color:var(--primary-light);cursor:pointer;font-weight:700" @click="goMap">地图定位 ▸</span>
          </div>
          <div style="margin-top:4px;color:var(--text-sub);font-size:11.5px">
            实时水情：<b>{{ relWater ? relWater.waterLevel.toFixed(2) + 'm (' + relWater.status + ')' : '71.86m (超警)' }}</b> · 邻近1h雨量：<b>{{ relRain.rain1h }} mm</b>
          </div>
        </div>
      </div>

      <div class="card">
        <div class="card-header"><div class="card-title">监控点位列表（点击切换画面）</div></div>
        <div
          v-for="v in mockData.videos"
          :key="v.videoId"
          class="list-item row-between"
          style="padding:9px 6px;border-radius:8px;cursor:pointer"
          :style="{ background: v.videoId === activeVid.videoId ? 'var(--blue-bg)' : 'transparent' }"
          @click="activeId = v.videoId"
        >
          <div>
            <strong>{{ v.videoName }}</strong>
            <div style="font-size:11px;color:var(--text-muted)">{{ v.area }} · {{ v.targetName }}</div>
          </div>
          <span class="tag" :class="v.videoStatus === '在线' ? 'tag-normal' : 'tag-gray'">{{ v.videoStatus }}</span>
        </div>
      </div>
    </div>
  </div>
</template>
