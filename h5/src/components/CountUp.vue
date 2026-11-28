<script setup>
import { ref, watch, onMounted, onBeforeUnmount } from 'vue'

const props = defineProps({
  value: { type: [Number, String], default: 0 },
  duration: { type: Number, default: 650 },
  decimals: { type: Number, default: 2 }
})

const display = ref('')
let raf = 0

function targetDecimals(v) {
  const n = Number(v)
  if (!isFinite(n)) return 0
  const s = String(n)
  if (!s.includes('.')) return 0
  return Math.min(props.decimals, s.split('.')[1].length)
}

function format(v, dec) {
  const n = Number(v)
  if (!isFinite(n)) return String(v)
  return n.toFixed(dec)
}

function animate(from, to) {
  cancelAnimationFrame(raf)
  if (!isFinite(to)) {
    display.value = String(props.value)
    return
  }
  const dec = targetDecimals(to)
  const start = performance.now()
  const delta = to - from
  const step = now => {
    const p = Math.min(1, (now - start) / props.duration)
    const eased = 1 - Math.pow(1 - p, 3)
    display.value = format(from + delta * eased, dec)
    if (p < 1) raf = requestAnimationFrame(step)
    else display.value = format(to, dec)
  }
  raf = requestAnimationFrame(step)
}

onMounted(() => animate(0, Number(props.value) || 0))

watch(() => props.value, (nv, ov) => animate(Number(ov) || 0, Number(nv)))

onBeforeUnmount(() => cancelAnimationFrame(raf))
</script>

<template>
  <span class="count-up">{{ display }}</span>
</template>
