<script setup>
import { ref, onMounted, onBeforeUnmount, watch } from 'vue'
import AppHeader from './components/AppHeader.vue'
import BottomNav from './components/BottomNav.vue'
import AppModal from './components/AppModal.vue'
import ToastHost from './components/ToastHost.vue'
import HomeView from './views/HomeView.vue'
import MapView from './views/MapView.vue'
import WarningView from './views/WarningView.vue'
import StatsView from './views/StatsView.vue'
import MineView from './views/MineView.vue'
import MonitorSubpage from './subpages/MonitorSubpage.vue'
import StationSubpage from './subpages/StationSubpage.vue'
import WarningDetailSubpage from './subpages/WarningDetailSubpage.vue'
import VideoSubpage from './subpages/VideoSubpage.vue'
import PlanSubpage from './subpages/PlanSubpage.vue'
import AlarmBoard from './components/AlarmBoard.vue'
import {
  appState, openModal, closeModal, closeSubpage, simulateLiveTick, refreshAllData
} from './stores/appState'

let refreshTimer = null
const pullDistance = ref(0)
const pullReady = ref(false)
const pullRefreshing = ref(false)
let pullStartY = null

function currentScrollTop() {
  const el = document.querySelector('#main-scroll-area')
  return Math.max(window.scrollY || 0, el?.scrollTop || 0)
}

function onPullStart(e) {
  if (appState.modal.type || appState.alarmBoard || Object.values(appState.subpages).some(Boolean)) return
  pullStartY = currentScrollTop() <= 0 ? e.touches[0].clientY : null
}

function onPullMove(e) {
  if (pullStartY === null) return
  const dy = e.touches[0].clientY - pullStartY
  if (dy <= 0) {
    pullDistance.value = 0
    pullReady.value = false
    return
  }
  pullDistance.value = Math.min(84, dy * 0.55)
  pullReady.value = pullDistance.value >= 54
}

async function onPullEnd() {
  if (pullStartY === null) return
  if (pullReady.value) {
    pullRefreshing.value = true
    try {
      await refreshAllData()
    } finally {
      pullRefreshing.value = false
    }
  }
  pullStartY = null
  pullDistance.value = 0
  pullReady.value = false
}

function setupAutoRefresh() {
  clearInterval(refreshTimer)
  const sec = Number(appState.autoRefresh)
  if (sec > 0) refreshTimer = setInterval(simulateLiveTick, sec * 1000)
}

watch(() => appState.autoRefresh, setupAutoRefresh, { immediate: true })

watch(
  () => appState.isDark,
  v => document.body.classList.toggle('dark-mode', v),
  { immediate: true }
)

function onKeydown(e) {
  if (e.key !== 'Escape') return
  if (appState.modal.type) {
    closeModal()
    return
  }
  const order = ['plan', 'video', 'warningDetail', 'station', 'monitor']
  const top = order.find(name => appState.subpages[name])
  if (top) closeSubpage(top)
}

onMounted(() => window.addEventListener('keydown', onKeydown))
onBeforeUnmount(() => {
  window.removeEventListener('keydown', onKeydown)
  clearInterval(refreshTimer)
})
</script>

<template>
  <div id="app-shell">
    <AppHeader />

    <div class="mock-banner">
      <span>⚠ 当前为【演示模拟数据】（API 适配层已就绪），非实时生产水情</span>
      <span class="banner-link" @click="openModal('api')">接口配置</span>
    </div>

    <main
      id="main-scroll-area"
      class="main-content"
      :class="{ 'map-mode': appState.currentTab === 'map' }"
      @touchstart.passive="onPullStart"
      @touchmove.passive="onPullMove"
      @touchend.passive="onPullEnd"
      @touchcancel.passive="onPullEnd"
    >
      <div
        v-if="pullDistance > 0 || pullRefreshing"
        class="pull-indicator"
        :style="{ height: (pullRefreshing ? 40 : pullDistance) + 'px' }"
      >
        <span>{{ pullRefreshing ? '刷新中…' : pullReady ? '松开立即刷新' : '下拉立即刷新' }}</span>
      </div>
      <HomeView v-if="appState.currentTab === 'home'" />
      <MapView v-else-if="appState.currentTab === 'map'" />
      <WarningView v-else-if="appState.currentTab === 'warning'" />
      <StatsView v-else-if="appState.currentTab === 'stats'" />
      <MineView v-else-if="appState.currentTab === 'mine'" />
    </main>

    <BottomNav />

    <Transition name="subpage">
      <MonitorSubpage v-if="appState.subpages.monitor" />
    </Transition>
    <Transition name="subpage">
      <StationSubpage v-if="appState.subpages.station" />
    </Transition>
    <Transition name="subpage">
      <WarningDetailSubpage v-if="appState.subpages.warningDetail" />
    </Transition>
    <Transition name="subpage">
      <VideoSubpage v-if="appState.subpages.video" />
    </Transition>
    <Transition name="subpage">
      <PlanSubpage v-if="appState.subpages.plan" />
    </Transition>

    <AppModal />
    <AlarmBoard v-if="appState.alarmBoard" />
    <ToastHost />
  </div>
</template>

<style scoped>
.pull-indicator {
  display: flex;
  align-items: center;
  justify-content: center;
  flex: 0 0 auto;
  overflow: hidden;
  color: var(--text-sub, #8fb6e5);
  font-size: 11px;
  letter-spacing: 1px;
}
.pull-indicator span {
  padding: 3px 10px;
  border-radius: 20px;
  background: rgba(22, 119, 255, 0.12);
  border: 1px solid rgba(96, 165, 250, 0.25);
}
</style>
