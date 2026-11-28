<script setup>
import { appState, switchTab } from '../stores/appState'

const tabs = [
  { key: 'home', label: '首页' },
  { key: 'map', label: '地图' },
  { key: 'warning', label: '预警' },
  { key: 'stats', label: '统计' },
  { key: 'mine', label: '我的' }
]
</script>

<template>
  <nav class="bottom-nav">
    <div
      v-for="t in tabs"
      :key="t.key"
      class="nav-item"
      :class="{ active: appState.currentTab === t.key }"
      :data-tab="t.key"
      @click="switchTab(t.key)"
    >
      <svg v-if="t.key === 'home'" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" /><polyline points="9 22 9 12 15 12 15 22" /></svg>
      <svg v-else-if="t.key === 'map'" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polygon points="1 6 1 22 8 18 16 22 23 18 23 2 16 6 8 2 1 6" /><line x1="8" y1="2" x2="8" y2="18" /><line x1="16" y1="6" x2="16" y2="22" /></svg>
      <svg v-else-if="t.key === 'warning'" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z" /><line x1="12" y1="9" x2="12" y2="13" /><line x1="12" y1="17" x2="12.01" y2="17" /></svg>
      <svg v-else-if="t.key === 'stats'" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="20" x2="18" y2="10" /><line x1="12" y1="20" x2="12" y2="4" /><line x1="6" y1="20" x2="6" y2="14" /></svg>
      <svg v-else width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2" /><circle cx="12" cy="7" r="4" /></svg>
      <span>{{ t.label }}</span>
    </div>
  </nav>
</template>
