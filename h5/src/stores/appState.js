import { reactive, ref } from 'vue'
import { mockData } from '../data/mockData'

export const dataVersion = ref(0)
export const lastUpdateTime = ref('刚刚')

export const appState = reactive({
  currentTab: 'home',
  wideMode: false,
  isDark: false,
  regionFilter: 'ALL',
  regionLabel: '全省 · 湘资沅澧四水流域',
  favorites: ['60104820', '60104800', 'RES001', '60105100'],
  autoRefresh: 60,
  isRefreshing: false,
  unreadCount: 3,
  homeRainSort: 'rain1h',
  toast: { message: '', visible: false },
  modal: { type: null, item: null },
  subpages: { monitor: false, station: false, warningDetail: false, video: false, plan: false },
  monitor: { type: 'rain', search: '', statusFilter: 'ALL', sortMode: 'default' },
  warning: { subView: 'overview', level: 'ALL', type: 'ALL' },
  stats: {
    subtab: 'period',
    periodDomain: 'rain',
    periodHours: 24,
    histType: 'rain',
    histDays: 1,
    histTableMode: false,
    pendingHistory: null
  },
  stationCode: null,
  warningId: null,
  videoId: null,
  planId: null,
  map: {
    zoom: 1,
    offsetX: 0,
    offsetY: 0,
    selectedId: null,
    isolinePeriod: 'rain1h',
    alpha: 55,
    showIsoline: true,
    showContour: true,
    showLegend: true,
    showList: false,
    fullscreen: false,
    search: '',
    basin: 'ALL',
    pendingFocus: null,
    layers: {
      rain: true,
      water: true,
      reservoir: true,
      gate: true,
      video: true,
      river: true,
      warningOnly: false,
      floodZone: true
    }
  }
})

let toastTimer = null
export function showToast(message) {
  appState.toast.message = message
  appState.toast.visible = true
  clearTimeout(toastTimer)
  toastTimer = setTimeout(() => { appState.toast.visible = false }, 2200)
}

export function switchTab(tab, subParam) {
  appState.currentTab = tab
  if (tab === 'stats' && subParam) appState.stats.subtab = subParam
  window.scrollTo({ top: 0 })
  const scroller = document.getElementById('main-scroll-area')
  if (scroller) scroller.scrollTop = 0
}

export function openModal(type) {
  appState.modal.type = type
  appState.modal.item = null
}

export function openAlarmItemModal(item) {
  appState.modal.type = 'alarm'
  appState.modal.item = item
}

export function closeModal() {
  appState.modal.type = null
  appState.modal.item = null
}

export function openSubpage(name) {
  appState.subpages[name] = true
}

export function closeSubpage(name) {
  appState.subpages[name] = false
}

export function openMonitor(type = 'rain') {
  appState.monitor.type = type
  openSubpage('monitor')
}

export function openStationDetail(code) {
  appState.stationCode = code
  openSubpage('station')
}

export function openWarningDetail(id) {
  appState.warningId = id
  openSubpage('warningDetail')
}

export function openVideo(id) {
  appState.videoId = id || null
  openSubpage('video')
}

export function openPlan(id) {
  appState.planId = id || null
  openSubpage('plan')
}

export function focusStationOnMap(id) {
  appState.map.pendingFocus = { id, nonce: Date.now() }
  switchTab('map')
}

export function jumpToStationHistory(code, kind) {
  appState.stats.pendingHistory = { code, kind, nonce: Date.now() }
  switchTab('stats', 'history')
}

export function selectGlobalRegion(val, label) {
  appState.regionFilter = val
  appState.regionLabel = label
  closeModal()
  dataVersion.value++
  showToast(`已切换监测范围：${label}`)
}

export function toggleFavorite(code) {
  const idx = appState.favorites.indexOf(code)
  if (idx >= 0) {
    appState.favorites.splice(idx, 1)
    showToast('已取消关注该测站')
  } else {
    appState.favorites.push(code)
    showToast('已加入首页重点关注站点')
  }
}

export function simulateLiveTick() {
  mockData.rainStations.forEach(st => {
    if (st.rain1h > 10) {
      st.rain1h = Number((st.rain1h + 0.5).toFixed(1))
      st.rain3h = Number((st.rain3h + 0.5).toFixed(1))
      st.rain24h = Number((st.rain24h + 0.5).toFixed(1))
    }
    st.updateTime = new Date().toTimeString().slice(0, 5)
  })
  lastUpdateTime.value = new Date().toTimeString().slice(0, 5)
  dataVersion.value++
}

export function refreshAllData() {
  if (appState.isRefreshing) return
  appState.isRefreshing = true
  simulateLiveTick()
  showToast('水雨情监测数据已同步刷新')
  setTimeout(() => { appState.isRefreshing = false }, 900)
}

export function toggleWideMode() {
  appState.wideMode = !appState.wideMode
}

export async function copyText(text) {
  try {
    if (navigator.clipboard && navigator.clipboard.writeText) {
      await navigator.clipboard.writeText(text)
      showToast('预警通报文本已复制到剪贴板')
      return
    }
    throw new Error('clipboard unavailable')
  } catch (e) {
    const ta = document.createElement('textarea')
    ta.value = text
    ta.style.position = 'fixed'
    ta.style.opacity = '0'
    document.body.appendChild(ta)
    ta.select()
    try {
      document.execCommand('copy')
      showToast('预警通报文本已复制到剪贴板')
    } catch (err) {
      showToast('复制失败，请手动长按复制')
    }
    document.body.removeChild(ta)
  }
}
