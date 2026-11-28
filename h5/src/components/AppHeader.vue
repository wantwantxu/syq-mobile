<script setup>
import { ref, onMounted, onBeforeUnmount } from 'vue'
import { appState, refreshAllData, openModal, switchTab, toggleWideMode } from '../stores/appState'

const clock = ref('--:--:--')
let clockTimer = null

function tick() {
  clock.value = new Date().toTimeString().slice(0, 8)
}

onMounted(() => {
  tick()
  clockTimer = setInterval(tick, 1000)
})

onBeforeUnmount(() => clearInterval(clockTimer))

const rainStreaks = Array.from({ length: 12 }, (_, i) => ({
  left: `${(i * 37 + 11) % 100}%`,
  delay: `${((i * 0.41) % 2.4).toFixed(2)}s`,
  duration: `${(1.25 + (i % 5) * 0.34).toFixed(2)}s`,
  height: `${8 + (i % 3) * 4}px`
}))

function openNotification() {
  appState.unreadCount = 0
  openModal('notification')
}
</script>

<template>
  <header class="app-header">
    <div class="header-aurora" aria-hidden="true">
      <i class="aurora a1"></i>
      <i class="aurora a2"></i>
      <i class="aurora a3"></i>
    </div>
    <div class="header-sheen" aria-hidden="true"></div>
    <div class="header-rain" aria-hidden="true">
      <i
        v-for="(s, i) in rainStreaks"
        :key="i"
        :style="{ left: s.left, animationDelay: s.delay, animationDuration: s.duration, height: s.height }"
      ></i>
    </div>

    <div class="header-top-row">
      <div class="brand-title">
        <span class="brand-logo">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
            <path d="M12 2.69l5.66 5.66a8 8 0 1 1-11.31 0z" />
            <path d="M8 14c1.5 1 3.5 1 5 0s3.5-1 5 0" />
          </svg>
          <span class="ping ping-a"></span>
          <span class="ping ping-b"></span>
        </span>
        <span class="brand-name">防汛水雨情监测</span>
        <span class="brand-badge">值班版</span>
        <span class="live-tag"><i class="live-dot"></i>实时</span>
      </div>
      <div class="header-actions">
        <button class="icon-btn desktop-only-btn" title="切换宽屏/手机视图" @click="toggleWideMode()">
          <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="3" width="20" height="14" rx="2" /><line x1="8" y1="21" x2="16" y2="21" /><line x1="12" y1="17" x2="12" y2="21" /></svg>
        </button>
        <button class="icon-btn" :class="{ spinning: appState.isRefreshing }" title="刷新监测数据" @click="refreshAllData()">
          <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><polyline points="23 4 23 10 17 10" /><path d="M20.49 15a9 9 0 1 1-2.12-9.36L23 10" /></svg>
        </button>
        <button class="icon-btn bell-btn" title="值班消息通知" @click="openNotification()">
          <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" /><path d="M13.73 21a2 2 0 0 1-3.46 0" /></svg>
          <span v-if="appState.unreadCount > 0" class="badge-dot">{{ appState.unreadCount }}</span>
        </button>
        <button class="icon-btn" title="值班员信息" @click="switchTab('mine')">
          <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2" /><circle cx="12" cy="7" r="4" /></svg>
        </button>
      </div>
    </div>

    <div class="header-meta-row">
      <div class="region-selector" @click="openModal('region')">
        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z" /><circle cx="12" cy="10" r="3" /></svg>
        <span>{{ appState.regionLabel }}</span>
        <span>▾</span>
      </div>
      <div class="weather-pill">
        <span><span class="weather-icon">⛈</span> 暴雨 24~29℃</span>
        <span style="opacity:0.6">|</span>
        <span>{{ clock }}</span>
      </div>
    </div>

    <div class="header-wave" aria-hidden="true">
      <svg viewBox="0 0 960 18" preserveAspectRatio="none">
        <path class="wave-b" d="M0,9 C40,3 80,3 120,9 C160,15 200,15 240,9 C280,3 320,3 360,9 C400,15 440,15 480,9 C520,3 560,3 600,9 C640,15 680,15 720,9 C760,3 800,3 840,9 C880,15 920,15 960,9 L960,18 L0,18 Z" transform="translate(0,2)" />
        <path class="wave-a" d="M0,9 C40,3 80,3 120,9 C160,15 200,15 240,9 C280,3 320,3 360,9 C400,15 440,15 480,9 C520,3 560,3 600,9 C640,15 680,15 720,9 C760,3 800,3 840,9 C880,15 920,15 960,9 L960,18 L0,18 Z" />
      </svg>
    </div>
  </header>
</template>
