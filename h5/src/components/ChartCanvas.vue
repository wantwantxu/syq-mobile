<script setup>
import { ref, onMounted, onBeforeUnmount, watch, nextTick } from 'vue'
import { drawLineChart, drawBarChart, drawDonutChart } from '../utils/charts'
import { appState } from '../stores/appState'

const props = defineProps({
  kind: { type: String, default: 'line' },
  series: { type: Array, default: null },
  items: { type: Array, default: null },
  slices: { type: Array, default: null },
  color: { type: String, default: '' },
  warnLine: { type: Number, default: null },
  warnLabel: { type: String, default: '' },
  compareSeries: { type: Array, default: null },
  unit: { type: String, default: '' },
  height: { type: String, default: '' },
  onPointSelect: { type: Function, default: null }
})

const canvasEl = ref(null)
let cleanup = null
let ro = null

function render() {
  const el = canvasEl.value
  if (!el) return
  if (cleanup) { cleanup(); cleanup = null }
  if (props.kind === 'line') {
    if (!props.series || !props.series.length) return
    cleanup = drawLineChart(el, props.series, {
      color: props.color || undefined,
      warnLine: props.warnLine,
      warnLabel: props.warnLabel,
      compareSeries: props.compareSeries,
      unit: props.unit,
      onPointSelect: props.onPointSelect
    }, appState.isDark)
  } else if (props.kind === 'bar') {
    if (!props.items || !props.items.length) return
    drawBarChart(el, props.items, props.color || '#1677FF', appState.isDark)
  } else if (props.kind === 'donut') {
    if (!props.slices || !props.slices.length) return
    drawDonutChart(el, props.slices, appState.isDark)
  }
}

onMounted(() => {
  const host = canvasEl.value?.parentElement
  if (host) {
    ro = new ResizeObserver(() => render())
    ro.observe(host)
  }
  nextTick(render)
})

onBeforeUnmount(() => {
  if (ro) ro.disconnect()
  if (cleanup) cleanup()
})

watch(
  () => [props.series, props.items, props.slices, props.color, props.warnLine, props.warnLabel, props.compareSeries, appState.isDark],
  () => nextTick(render),
  { deep: true }
)
</script>

<template>
  <div v-if="kind === 'donut'" class="donut-box">
    <canvas ref="canvasEl"></canvas>
  </div>
  <div v-else class="chart-box" :style="height ? { height } : null">
    <canvas ref="canvasEl"></canvas>
  </div>
</template>
