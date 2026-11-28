<script setup>
import { ref, computed, watch, onMounted, onBeforeUnmount } from 'vue'
import {
  appState, dataVersion, showToast,
  openStationDetail, openVideo, jumpToStationHistory
} from '../stores/appState'
import { mockData } from '../data/mockData'

const map = appState.map
const workspaceEl = ref(null)
const canvasEl = ref(null)

let renderedPoints = []
let rafId = 0
let ro = null
let unbindEvents = null

const layerDefs = [
  { key: 'rain', label: '雨量站' },
  { key: 'water', label: '水文站' },
  { key: 'reservoir', label: '水库' },
  { key: 'gate', label: '闸坝' },
  { key: 'video', label: '视频点' },
  { key: 'river', label: '河道水系' },
  { key: 'floodZone', label: '重点防汛区' },
  { key: 'warningOnly', label: '仅预警/超警' }
]

const periodChips = ['rain1h', 'rain3h', 'rain6h', 'rain24h', 'rain72h']

const basinOptions = ['ALL', '湘江流域', '资水流域', '沅江流域', '澧水流域']

function getFilteredEntities() {
  const kw = (map.search || '').trim().toLowerCase()
  const basin = map.basin || 'ALL'
  const layers = map.layers
  const list = []

  if (layers.rain) {
    mockData.rainStations.forEach(s => {
      list.push({ id: s.stcd, kind: 'rain', name: s.stationName, basin: s.basin, area: s.area, lon: s.longitude, lat: s.latitude, valText: `1h: ${s.rain1h}mm | 24h: ${s.rain24h}mm`, status: s.status, time: s.updateTime, isAbnormal: s.status !== '正常' })
    })
  }
  if (layers.water) {
    mockData.waterStations.forEach(s => {
      list.push({ id: s.stcd, kind: 'water', name: `${s.riverName}·${s.stationName}`, basin: s.basin, area: s.area, lon: s.longitude, lat: s.latitude, valText: `水位 ${s.waterLevel.toFixed(2)}m (警${s.warningLevel}m)`, status: s.status, time: s.updateTime, isAbnormal: s.status !== '正常' })
    })
  }
  if (layers.reservoir) {
    mockData.reservoirs.forEach(s => {
      list.push({ id: s.reservoirCode, kind: 'reservoir', name: s.reservoirName, basin: s.basin, area: s.area, lon: s.longitude, lat: s.latitude, valText: `库水位 ${s.waterLevel.toFixed(2)}m (汛限${s.floodLimitLevel}m)`, status: s.status, time: s.updateTime, isAbnormal: s.status !== '正常蓄水' })
    })
  }
  if (layers.gate) {
    mockData.gates.forEach(s => {
      list.push({ id: s.gateCode, kind: 'gate', name: s.gateName, basin: s.basin, area: s.area, lon: s.longitude, lat: s.latitude, valText: `${s.openHoles} · 下泄${s.discharge}m³/s`, status: s.status, time: s.updateTime, isAbnormal: false })
    })
  }
  if (layers.video) {
    mockData.videos.forEach((v, idx) => {
      const refSt = mockData.waterStations.find(x => x.stcd === v.stationCode) || mockData.reservoirs.find(x => x.reservoirCode === v.stationCode) || mockData.rainStations[idx % mockData.rainStations.length]
      list.push({ id: v.videoId, kind: 'video', name: v.videoName, basin: refSt.basin, area: v.area, lon: refSt.longitude + 0.06, lat: refSt.latitude - 0.05, valText: `视频状态：${v.videoStatus}`, status: v.videoStatus, time: v.updateTime, isAbnormal: v.videoStatus !== '在线' })
    })
  }

  return list.filter(item => {
    if (appState.regionFilter !== 'ALL' && !item.area.includes(appState.regionFilter) && !item.basin.includes(appState.regionFilter)) return false
    if (basin !== 'ALL' && item.basin !== basin) return false
    if (layers.warningOnly && !item.isAbnormal) return false
    if (kw && !item.name.toLowerCase().includes(kw) && !item.id.toLowerCase().includes(kw) && !item.area.includes(kw)) return false
    return true
  })
}

const entities = computed(() => {
  void dataVersion.value
  return getFilteredEntities()
})

const selectedEntity = computed(() => entities.value.find(e => e.id === map.selectedId) || null)

/* ---------------- 坐标与插值 ---------------- */
function geoToCanvas(lon, lat, width, height) {
  const minLon = 109.2, maxLon = 114.6
  const minLat = 25.5, maxLat = 30.2
  const normX = (lon - minLon) / (maxLon - minLon)
  const normY = 1 - (lat - minLat) / (maxLat - minLat)
  const cx = width / 2 + (normX - 0.5) * width * 0.88 * map.zoom + map.offsetX
  const cy = height / 2 + (normY - 0.5) * height * 0.86 * map.zoom + map.offsetY
  return { x: cx, y: cy }
}

function canvasToGeo(x, y, width, height) {
  const minLon = 109.2, maxLon = 114.6
  const minLat = 25.5, maxLat = 30.2
  const normX = ((x - map.offsetX - width / 2) / (width * 0.88 * map.zoom)) + 0.5
  const normY = ((y - map.offsetY - height / 2) / (height * 0.86 * map.zoom)) + 0.5
  return {
    lon: minLon + normX * (maxLon - minLon),
    lat: minLat + (1 - normY) * (maxLat - minLat)
  }
}

// 反距离权重法 (IDW) 动态空间插值
function computeIDWRainfall(lon, lat, periodKey) {
  let num = 0, den = 0
  for (const st of mockData.rainStations) {
    const dx = lon - st.longitude
    const dy = lat - st.latitude
    const distSq = dx * dx + dy * dy
    if (distSq < 0.0001) return st[periodKey]
    const w = 1 / Math.pow(distSq, 1.35)
    num += w * st[periodKey]
    den += w
  }
  return den > 0 ? num / den : 0
}

function getRainfallColor(mm, alpha) {
  if (mm >= 250) return `rgba(128, 0, 64, ${alpha})`
  if (mm >= 100) return `rgba(250, 0, 250, ${alpha})`
  if (mm >= 50) return `rgba(0, 40, 255, ${alpha})`
  if (mm >= 25) return `rgba(97, 184, 255, ${alpha})`
  if (mm >= 10) return `rgba(61, 184, 61, ${alpha})`
  if (mm >= 5) return `rgba(166, 242, 143, ${alpha})`
  return null
}

/* ---------------- 画布渲染 ---------------- */
function renderMap() {
  rafId = 0
  const canvas = canvasEl.value
  const ws = workspaceEl.value
  if (!canvas || !ws) return
  const rect = ws.getBoundingClientRect()
  if (rect.width < 4 || rect.height < 4) return
  const dpr = window.devicePixelRatio || 1
  const tw = Math.round(rect.width * dpr)
  const th = Math.round(rect.height * dpr)
  if (canvas.width !== tw || canvas.height !== th) {
    canvas.width = tw
    canvas.height = th
  }
  const ctx = canvas.getContext('2d')
  const w = rect.width
  const h = rect.height
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0)
  ctx.clearRect(0, 0, w, h)

  const isDark = appState.isDark

  // 1. 底图与经纬网格
  ctx.fillStyle = isDark ? '#0F172A' : '#EBF2F7'
  ctx.fillRect(0, 0, w, h)

  ctx.strokeStyle = isDark ? 'rgba(148,163,184,0.12)' : 'rgba(15,76,129,0.08)'
  ctx.lineWidth = 1
  for (let lon = 109.5; lon <= 114.5; lon += 0.5) {
    const p1 = geoToCanvas(lon, 25.5, w, h)
    const p2 = geoToCanvas(lon, 30.2, w, h)
    ctx.beginPath(); ctx.moveTo(p1.x, p1.y); ctx.lineTo(p2.x, p2.y); ctx.stroke()
  }
  for (let lat = 26.0; lat <= 30.0; lat += 0.5) {
    const p1 = geoToCanvas(109.2, lat, w, h)
    const p2 = geoToCanvas(114.6, lat, w, h)
    ctx.beginPath(); ctx.moveTo(p1.x, p1.y); ctx.lineTo(p2.x, p2.y); ctx.stroke()
  }

  // 2. 省级行政边界
  const boundaryCoords = [
    [110.1, 29.9], [111.8, 29.8], [113.4, 29.6], [114.3, 28.8], [114.1, 27.4],
    [113.7, 25.8], [111.9, 25.7], [110.8, 26.3], [109.5, 27.1], [109.4, 28.9], [110.1, 29.9]
  ]
  ctx.beginPath()
  boundaryCoords.forEach((pt, idx) => {
    const p = geoToCanvas(pt[0], pt[1], w, h)
    if (idx === 0) ctx.moveTo(p.x, p.y); else ctx.lineTo(p.x, p.y)
  })
  ctx.closePath()
  ctx.fillStyle = isDark ? '#162238' : '#F8FAFC'
  ctx.fill()
  ctx.strokeStyle = isDark ? '#334155' : '#94A3B8'
  ctx.lineWidth = 1.6
  ctx.stroke()

  // 3. 降雨等值面与等值线（IDW 动态插值 + Marching Squares）
  if (map.showIsoline) {
    const periodKey = map.isolinePeriod
    const alpha = map.alpha / 100
    const showLines = map.showContour

    const cellSize = 14
    const cols = Math.ceil(w / cellSize)
    const rows = Math.ceil(h / cellSize)
    const grid = Array.from({ length: rows + 1 }, () => new Float32Array(cols + 1))

    for (let r = 0; r <= rows; r++) {
      for (let c = 0; c <= cols; c++) {
        const geo = canvasToGeo(c * cellSize, r * cellSize, w, h)
        grid[r][c] = computeIDWRainfall(geo.lon, geo.lat, periodKey)
      }
    }

    for (let r = 0; r < rows; r++) {
      for (let c = 0; c < cols; c++) {
        const val = (grid[r][c] + grid[r][c + 1] + grid[r + 1][c] + grid[r + 1][c + 1]) / 4
        const fill = getRainfallColor(val, alpha)
        if (fill) {
          ctx.fillStyle = fill
          ctx.fillRect(c * cellSize, r * cellSize, cellSize + 0.6, cellSize + 0.6)
        }
      }
    }

    if (showLines) {
      const levels = [5, 10, 25, 50, 100, 250]
      levels.forEach(lvl => {
        ctx.strokeStyle = lvl >= 100 ? '#800040' : lvl >= 50 ? '#1D4ED8' : '#0F766E'
        ctx.lineWidth = lvl >= 50 ? 1.5 : 1
        ctx.beginPath()
        let labelDrawn = false
        for (let r = 0; r < rows; r++) {
          for (let c = 0; c < cols; c++) {
            const v0 = grid[r][c], v1 = grid[r][c + 1], v2 = grid[r + 1][c + 1], v3 = grid[r + 1][c]
            const pts = []
            if ((v0 - lvl) * (v1 - lvl) < 0) pts.push({ x: (c + (lvl - v0) / (v1 - v0)) * cellSize, y: r * cellSize })
            if ((v1 - lvl) * (v2 - lvl) < 0) pts.push({ x: (c + 1) * cellSize, y: (r + (lvl - v1) / (v2 - v1)) * cellSize })
            if ((v3 - lvl) * (v2 - lvl) < 0) pts.push({ x: (c + (lvl - v3) / (v2 - v3)) * cellSize, y: (r + 1) * cellSize })
            if ((v0 - lvl) * (v3 - lvl) < 0) pts.push({ x: c * cellSize, y: (r + (lvl - v0) / (v3 - v0)) * cellSize })
            if (pts.length >= 2) {
              ctx.moveTo(pts[0].x, pts[0].y)
              ctx.lineTo(pts[1].x, pts[1].y)
              if (!labelDrawn && r > 6 && c > 4) {
                labelDrawn = true
                ctx.save()
                ctx.fillStyle = isDark ? '#F8FAFC' : '#0F172A'
                ctx.font = 'bold 9.5px sans-serif'
                ctx.fillText(`${lvl}mm`, pts[0].x + 2, pts[0].y - 2)
                ctx.restore()
              }
            }
          }
        }
        ctx.stroke()
      })
    }
  }

  // 4. 重点防汛区高亮圈
  if (map.layers.floodZone) {
    const fz = geoToCanvas(113.72, 28.68, w, h)
    ctx.save()
    ctx.beginPath()
    ctx.arc(fz.x, fz.y, 38 * map.zoom, 0, Math.PI * 2)
    ctx.fillStyle = 'rgba(220, 38, 38, 0.12)'
    ctx.fill()
    ctx.setLineDash([4, 3])
    ctx.strokeStyle = '#DC2626'
    ctx.lineWidth = 1.4
    ctx.stroke()
    ctx.fillStyle = '#DC2626'
    ctx.font = 'bold 10px sans-serif'
    ctx.fillText('平江重点防汛警戒区', fz.x - 42, fz.y - 42 * map.zoom)
    ctx.restore()
  }

  // 5. 河道水系
  if (map.layers.river) {
    const rivers = [
      { name: '湘江', pts: [[111.65, 26.18], [112.6, 26.9], [112.88, 27.18], [112.96, 28.21], [113.1, 29.3]] },
      { name: '汨罗江', pts: [[113.95, 28.65], [113.58, 28.70], [113.25, 28.78], [112.95, 28.88]] },
      { name: '资水', pts: [[111.12, 27.2], [111.22, 28.36], [112.14, 28.52], [112.45, 28.85]] },
      { name: '沅江', pts: [[110.2, 27.4], [110.92, 28.76], [111.48, 28.90], [112.1, 29.0]] },
      { name: '澧水', pts: [[110.08, 29.68], [110.8, 29.45], [111.38, 29.58], [112.0, 29.4]] }
    ]
    rivers.forEach(rv => {
      ctx.beginPath()
      rv.pts.forEach((pt, idx) => {
        const p = geoToCanvas(pt[0], pt[1], w, h)
        if (idx === 0) ctx.moveTo(p.x, p.y); else ctx.lineTo(p.x, p.y)
      })
      ctx.strokeStyle = '#38BDF8'
      ctx.lineWidth = 2.4
      ctx.stroke()
    })
  }

  // 6. 测站与工程实体
  const list = getFilteredEntities()
  renderedPoints = []

  list.forEach(item => {
    const pos = geoToCanvas(item.lon, item.lat, w, h)
    const isSelected = map.selectedId === item.id
    const color = item.isAbnormal ? '#DC2626' : item.kind === 'reservoir' ? '#0284C7' : item.kind === 'video' ? '#7C3AED' : '#10B981'

    if (isSelected || item.isAbnormal) {
      ctx.beginPath()
      ctx.arc(pos.x, pos.y, isSelected ? 15 : 11, 0, Math.PI * 2)
      ctx.fillStyle = item.isAbnormal ? 'rgba(220,38,38,0.22)' : 'rgba(22,119,255,0.22)'
      ctx.fill()
    }

    ctx.fillStyle = color
    ctx.strokeStyle = '#FFFFFF'
    ctx.lineWidth = 1.8

    ctx.beginPath()
    if (item.kind === 'rain') {
      ctx.arc(pos.x, pos.y, 6, 0, Math.PI * 2)
    } else if (item.kind === 'water') {
      ctx.moveTo(pos.x, pos.y - 7)
      ctx.lineTo(pos.x + 7, pos.y + 6)
      ctx.lineTo(pos.x - 7, pos.y + 6)
      ctx.closePath()
    } else if (item.kind === 'reservoir') {
      ctx.moveTo(pos.x, pos.y - 7)
      ctx.lineTo(pos.x + 7, pos.y)
      ctx.lineTo(pos.x, pos.y + 7)
      ctx.lineTo(pos.x - 7, pos.y)
      ctx.closePath()
    } else {
      ctx.rect(pos.x - 5.5, pos.y - 5.5, 11, 11)
    }
    ctx.fill()
    ctx.stroke()

    ctx.fillStyle = isDark ? '#F1F5F9' : '#1E293B'
    ctx.font = isSelected ? 'bold 11px sans-serif' : '10px sans-serif'
    ctx.fillText(item.name.replace(/雨量站|水文站/, ''), pos.x + 9, pos.y + 3)

    renderedPoints.push({ ...item, screenX: pos.x, screenY: pos.y })
  })
}

function scheduleRender() {
  if (!rafId) rafId = requestAnimationFrame(renderMap)
}

/* ---------------- 交互 ---------------- */
function handleMapTap(x, y, w, h) {
  let hit = null
  let minD = 22
  for (const p of renderedPoints) {
    const d = Math.hypot(p.screenX - x, p.screenY - y)
    if (d < minD) { minD = d; hit = p }
  }

  if (hit) {
    map.selectedId = hit.id
    scheduleRender()
  } else {
    map.selectedId = null
    scheduleRender()
    if (map.showIsoline) {
      const geo = canvasToGeo(x, y, w, h)
      const estRain = computeIDWRainfall(geo.lon, geo.lat, map.isolinePeriod)
      if (estRain >= 1) {
        showToast(`空间插值查询 (${geo.lon.toFixed(2)}°E, ${geo.lat.toFixed(2)}°N)：${map.isolinePeriod.replace('rain', '')}累计估算雨量 ${estRain.toFixed(1)} mm（演示插值）`)
      }
    }
  }
}

function bindEvents() {
  const canvas = canvasEl.value
  if (!canvas) return
  let startX = 0, startY = 0, moved = false, dragging = false

  const onDown = (clientX, clientY) => {
    dragging = true
    startX = clientX
    startY = clientY
    moved = false
  }

  const onMove = (clientX, clientY) => {
    if (!dragging) return
    const dx = clientX - startX
    const dy = clientY - startY
    if (Math.abs(dx) > 3 || Math.abs(dy) > 3) moved = true
    map.offsetX += dx
    map.offsetY += dy
    startX = clientX
    startY = clientY
    scheduleRender()
  }

  const onUp = (clientX, clientY) => {
    if (!dragging) return
    dragging = false
    if (!moved) {
      const rect = canvas.getBoundingClientRect()
      handleMapTap(clientX - rect.left, clientY - rect.top, rect.width, rect.height)
    }
  }

  const onMouseDown = e => onDown(e.clientX, e.clientY)
  const onMouseMove = e => onMove(e.clientX, e.clientY)
  const onMouseUp = e => onUp(e.clientX, e.clientY)

  const onTouchStart = e => {
    if (e.touches.length === 1) onDown(e.touches[0].clientX, e.touches[0].clientY)
  }
  const onTouchMove = e => {
    if (e.touches.length === 1) onMove(e.touches[0].clientX, e.touches[0].clientY)
  }
  const onTouchEnd = e => {
    if (e.changedTouches.length === 1) onUp(e.changedTouches[0].clientX, e.changedTouches[0].clientY)
  }

  canvas.addEventListener('mousedown', onMouseDown)
  window.addEventListener('mousemove', onMouseMove)
  window.addEventListener('mouseup', onMouseUp)
  canvas.addEventListener('touchstart', onTouchStart, { passive: true })
  canvas.addEventListener('touchmove', onTouchMove, { passive: true })
  canvas.addEventListener('touchend', onTouchEnd)

  unbindEvents = () => {
    canvas.removeEventListener('mousedown', onMouseDown)
    window.removeEventListener('mousemove', onMouseMove)
    window.removeEventListener('mouseup', onMouseUp)
    canvas.removeEventListener('touchstart', onTouchStart)
    canvas.removeEventListener('touchmove', onTouchMove)
    canvas.removeEventListener('touchend', onTouchEnd)
  }
}

onMounted(() => {
  bindEvents()
  if (workspaceEl.value) {
    ro = new ResizeObserver(() => scheduleRender())
    ro.observe(workspaceEl.value)
  }
  scheduleRender()
  if (map.pendingFocus) {
    setTimeout(consumeFocus, 120)
  }
})

onBeforeUnmount(() => {
  if (ro) ro.disconnect()
  if (unbindEvents) unbindEvents()
  if (rafId) cancelAnimationFrame(rafId)
})

watch(() => appState.map, scheduleRender, { deep: true })
watch(() => appState.isDark, scheduleRender)
watch(() => appState.regionFilter, scheduleRender)
watch(() => dataVersion.value, scheduleRender)

function consumeFocus() {
  const focus = map.pendingFocus
  if (!focus) return
  map.pendingFocus = null
  setTimeout(() => {
    const p = renderedPoints.find(pt => pt.id === focus.id)
    map.selectedId = p ? p.id : focus.id
    scheduleRender()
  }, 90)
}

watch(() => map.pendingFocus, focus => {
  if (focus) consumeFocus()
})

/* ---------------- 工具操作 ---------------- */
function toggleLayer(key) {
  map.layers[key] = !map.layers[key]
}

function setIsolinePeriod(p) {
  map.isolinePeriod = p
}

function toggleLegend() {
  map.showLegend = !map.showLegend
}

function toggleFullscreen() {
  map.fullscreen = !map.fullscreen
  setTimeout(scheduleRender, 80)
}

function toggleList() {
  map.showList = !map.showList
  setTimeout(scheduleRender, 60)
}

function zoomMap(factor) {
  map.zoom = Math.max(0.7, Math.min(3.2, map.zoom * factor))
}

function resetMapView() {
  map.zoom = 1
  map.offsetX = 0
  map.offsetY = 0
}

function closeSheet() {
  map.selectedId = null
}

function focusPoint(id) {
  map.selectedId = id
  scheduleRender()
}

function sheetDetail() {
  const e = selectedEntity.value
  if (!e) return
  if (e.kind === 'video') openVideo(e.id)
  else openStationDetail(e.id)
}

function sheetHistory() {
  const e = selectedEntity.value
  if (!e) return
  jumpToStationHistory(e.id, e.kind)
}
</script>

<template>
  <section class="tab-page map-page-flex">
    <div class="map-toolbar">
      <div class="filter-bar" style="margin-bottom:6px">
        <input v-model="map.search" type="text" class="input-ctrl" placeholder="搜索站名/站码/河道..." />
        <select v-model="map.basin" class="select-ctrl">
          <option v-for="b in basinOptions" :key="b" :value="b">{{ b === 'ALL' ? '全部流域' : b }}</option>
        </select>
        <button class="btn btn-sm" :class="map.showList ? 'btn-primary' : 'btn-outline'" @click="toggleList()">列表联动</button>
      </div>
      <div class="chip-row" style="padding-bottom:2px">
        <div
          v-for="l in layerDefs"
          :key="l.key"
          class="chip"
          :class="{ active: map.layers[l.key] }"
          @click="toggleLayer(l.key)"
        >{{ l.label }}</div>
      </div>
    </div>

    <div class="map-workspace" :class="{ fullscreen: map.fullscreen }" ref="workspaceEl">
      <canvas id="gis-canvas" ref="canvasEl"></canvas>

      <!-- 等值面/等值线分析控制面板 -->
      <div class="map-isoline-panel">
        <div class="row-between" style="margin-bottom:6px">
          <strong style="color:var(--primary-light);display:flex;align-items:center;gap:4px">
            <span>🌧 降雨等值面/等值线分析</span>
            <span class="tag tag-blue" style="font-size:10px;padding:1px 5px">IDW动态插值</span>
          </strong>
          <label class="switch" style="transform:scale(0.82)">
            <input v-model="map.showIsoline" type="checkbox" />
            <span class="slider"></span>
          </label>
        </div>
        <div v-show="map.showIsoline">
          <div style="display:flex;gap:4px;margin-bottom:6px;flex-wrap:wrap">
            <button
              v-for="p in periodChips"
              :key="p"
              class="chip"
              :class="{ active: map.isolinePeriod === p }"
              @click="setIsolinePeriod(p)"
            >{{ p.replace('rain', '') }}h</button>
          </div>
          <div class="row-between" style="gap:8px;font-size:11px;color:var(--text-sub)">
            <span>透明度 <b>{{ map.alpha }}%</b></span>
            <input v-model.number="map.alpha" type="range" min="15" max="85" style="flex:1;accent-color:var(--primary-light)" />
            <label style="display:inline-flex;align-items:center;gap:3px;cursor:pointer">
              <input v-model="map.showContour" type="checkbox" /> 等值线
            </label>
          </div>
        </div>
      </div>

      <!-- 右侧工具栏 -->
      <div class="map-float-right">
        <button class="map-ctrl-btn" title="放大" @click="zoomMap(1.22)">+</button>
        <button class="map-ctrl-btn" title="缩小" @click="zoomMap(0.82)">−</button>
        <button class="map-ctrl-btn" title="复位全图" @click="resetMapView()">复位</button>
        <button class="map-ctrl-btn" :class="{ active: map.showLegend }" title="图例开关" @click="toggleLegend()">图例</button>
        <button class="map-ctrl-btn" :class="{ active: map.fullscreen }" title="全屏切换" @click="toggleFullscreen()">全屏</button>
      </div>

      <!-- 图例浮窗 -->
      <div v-if="map.showLegend" class="map-legend-box">
        <div style="font-weight:700;margin-bottom:4px;color:var(--text-main)">降雨等值面分级 (mm)</div>
        <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:3px;margin-bottom:6px">
          <span><i style="display:inline-block;width:9px;height:9px;background:#A6F28F;border-radius:2px"></i> ≥5</span>
          <span><i style="display:inline-block;width:9px;height:9px;background:#3DB83D;border-radius:2px"></i> ≥10</span>
          <span><i style="display:inline-block;width:9px;height:9px;background:#61B8FF;border-radius:2px"></i> ≥25</span>
          <span><i style="display:inline-block;width:9px;height:9px;background:#0000FF;border-radius:2px"></i> ≥50</span>
          <span><i style="display:inline-block;width:9px;height:9px;background:#FA00FA;border-radius:2px"></i> ≥100</span>
          <span><i style="display:inline-block;width:9px;height:9px;background:#800040;border-radius:2px"></i> ≥250</span>
        </div>
        <div style="font-weight:700;margin-bottom:3px;color:var(--text-main)">测站与工程图例</div>
        <div style="display:flex;flex-wrap:wrap;gap:6px;color:var(--text-sub)">
          <span>● 雨量站</span>
          <span>▲ 水文站</span>
          <span>◆ 水库</span>
          <span>■ 闸坝/视频</span>
          <span style="color:var(--red-warn)">● 超警/红色</span>
        </div>
      </div>

      <!-- 底部站点详情卡片 -->
      <div v-if="selectedEntity" class="station-bottom-sheet">
        <div class="row-between" style="margin-bottom:6px">
          <div>
            <strong style="font-size:14px">{{ selectedEntity.name }}</strong>
            <span class="tag" :class="selectedEntity.isAbnormal ? 'tag-red' : 'tag-normal'" style="margin-left:5px">{{ selectedEntity.status }}</span>
          </div>
          <button class="btn btn-outline btn-sm" @click="closeSheet()">✕</button>
        </div>
        <div style="font-size:12px;color:var(--text-sub);margin-bottom:8px">
          <div>所属范围：{{ selectedEntity.area }} · {{ selectedEntity.basin }}</div>
          <div style="margin-top:2px;color:var(--text-main);font-weight:700">
            {{ selectedEntity.valText }}
            <span style="font-weight:400;color:var(--text-muted);font-size:11px">({{ selectedEntity.time }})</span>
          </div>
        </div>
        <div style="display:flex;gap:6px">
          <button class="btn btn-primary btn-sm" style="flex:1" @click="sheetDetail()">查看详情</button>
          <button class="btn btn-outline btn-sm" style="flex:1" @click="openVideo()">关联视频</button>
          <button class="btn btn-outline btn-sm" style="flex:1" @click="sheetHistory()">历史过程</button>
        </div>
      </div>
    </div>

    <!-- 地图联动站点列表 -->
    <div
      v-if="map.showList"
      style="max-height:210px;overflow-y:auto;background:var(--bg-card);border-top:1px solid var(--border);padding:8px 12px"
    >
      <div
        v-for="e in entities"
        :key="e.id"
        class="list-item row-between"
        style="padding:7px 6px;border-radius:6px"
        :style="{ background: map.selectedId === e.id ? 'var(--blue-bg)' : 'transparent' }"
        @click="focusPoint(e.id)"
      >
        <div>
          <strong>{{ e.name }}</strong>
          <span style="font-size:11px;color:var(--text-muted);margin-left:4px">{{ e.area }}</span>
        </div>
        <span style="font-size:11.5px;font-weight:700" :style="{ color: e.isAbnormal ? 'var(--red-warn)' : 'var(--primary-light)' }">{{ e.valText }}</span>
      </div>
      <div v-if="!entities.length" style="text-align:center;color:var(--text-muted);padding:10px">无匹配测站</div>
    </div>
  </section>
</template>
