<script setup>
import { onMounted, onBeforeUnmount, watch } from 'vue'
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
import {
  appState, openModal, closeModal, closeSubpage, simulateLiveTick
} from './stores/appState'

let refreshTimer = null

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
  <div id="app-shell" :class="{ 'wide-mode': appState.wideMode }">
    <AppHeader />

    <div class="mock-banner">
      <span>⚠ 当前为【演示模拟数据】（API 适配层已就绪），非实时生产水情</span>
      <span class="banner-link" @click="openModal('api')">接口配置</span>
    </div>

    <main id="main-scroll-area" class="main-content" :class="{ 'map-mode': appState.currentTab === 'map' }">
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
    <ToastHost />
  </div>
</template>
