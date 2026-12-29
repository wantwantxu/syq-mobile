/**
 * 纯原生 Canvas 离线可视化图表库（无第三方依赖，支持暗色模式与交互回调）
 */

function setupCanvas(canvas) {
  const rect = canvas.parentElement.getBoundingClientRect()
  const dpr = window.devicePixelRatio || 1
  const w = rect.width || 320
  const h = rect.height || 200
  canvas.width = Math.round(w * dpr)
  canvas.height = Math.round(h * dpr)
  const ctx = canvas.getContext('2d')
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0)
  return { ctx, w, h }
}

export function drawLineChart(canvas, series, opts = {}, isDark = false) {
  if (!canvas || !series || !series.length) return null
  const { ctx, w, h } = setupCanvas(canvas)

  const pad = { top: 18, right: 16, bottom: 26, left: 42 }
  const plotW = w - pad.left - pad.right
  const plotH = h - pad.top - pad.bottom

  const allVals = series.filter(p => !p.missing && p.value !== null).map(p => p.value)
  if (opts.compareSeries) opts.compareSeries.forEach(p => allVals.push(p.value))
  if (opts.warnLine) allVals.push(opts.warnLine)

  let minV = allVals.length ? Math.min(...allVals) : 0
  let maxV = allVals.length ? Math.max(...allVals) : 10
  if (maxV === minV) { maxV += 1; minV = Math.max(0, minV - 1) }
  const margin = (maxV - minV) * 0.14
  minV = Math.max(0, minV - margin)
  maxV = maxV + margin

  ctx.strokeStyle = isDark ? 'rgba(148,163,184,0.14)' : '#E2E8F0'
  ctx.fillStyle = isDark ? '#94A3B8' : '#64748B'
  ctx.font = '10px sans-serif'
  ctx.lineWidth = 1

  for (let i = 0; i <= 4; i++) {
    const y = pad.top + (plotH * i) / 4
    const val = maxV - ((maxV - minV) * i) / 4
    ctx.beginPath(); ctx.moveTo(pad.left, y); ctx.lineTo(w - pad.right, y); ctx.stroke()
    ctx.fillText(val.toFixed(1), 4, y + 3)
  }

  if (opts.warnLine) {
    const wy = pad.top + ((maxV - opts.warnLine) / (maxV - minV)) * plotH
    ctx.save()
    ctx.strokeStyle = '#DC2626'
    ctx.setLineDash([4, 3])
    ctx.beginPath(); ctx.moveTo(pad.left, wy); ctx.lineTo(w - pad.right, wy); ctx.stroke()
    ctx.fillStyle = '#DC2626'
    ctx.fillText(`${opts.warnLabel || '警戒'} ${opts.warnLine}`, pad.left + 4, wy - 3)
    ctx.restore()
  }

  const getXY = (idx, val) => ({
    x: pad.left + (idx / Math.max(1, series.length - 1)) * plotW,
    y: pad.top + ((maxV - val) / (maxV - minV)) * plotH
  })

  if (opts.compareSeries) {
    ctx.save()
    ctx.strokeStyle = '#94A3B8'
    ctx.setLineDash([3, 3])
    ctx.lineWidth = 1.6
    ctx.beginPath()
    opts.compareSeries.forEach((pt, idx) => {
      const p = getXY(idx, pt.value)
      if (idx === 0) ctx.moveTo(p.x, p.y); else ctx.lineTo(p.x, p.y)
    })
    ctx.stroke()
    ctx.restore()
  }

  // 主过程曲线（自动跳过缺测点断开绘制）
  ctx.strokeStyle = opts.color || '#1677FF'
  ctx.lineWidth = 2.2
  ctx.beginPath()
  let penDown = false
  const hitPoints = []

  series.forEach((pt, idx) => {
    if (pt.missing || pt.value === null) { penDown = false; return }
    const p = getXY(idx, pt.value)
    hitPoints.push({ ...p, pt })
    if (!penDown) { ctx.moveTo(p.x, p.y); penDown = true }
    else { ctx.lineTo(p.x, p.y) }
  })
  ctx.stroke()

  const step = Math.max(1, Math.floor(series.length / 5))
  series.forEach((pt, idx) => {
    const x = pad.left + (idx / Math.max(1, series.length - 1)) * plotW
    if (idx % step === 0 || idx === series.length - 1) {
      ctx.fillStyle = isDark ? '#94A3B8' : '#64748B'
      ctx.fillText(pt.time, x - 14, h - 8)
    }
    if (!pt.missing && pt.value !== null) {
      const p = getXY(idx, pt.value)
      ctx.fillStyle = opts.color || '#1677FF'
      ctx.beginPath(); ctx.arc(p.x, p.y, 2.8, 0, Math.PI * 2); ctx.fill()
    }
  })

  let cleanup = null
  if (opts.onPointSelect) {
    canvas.onclick = e => {
      const r = canvas.getBoundingClientRect()
      const cx = e.clientX - r.left
      let nearest = null, best = 999
      hitPoints.forEach(hp => {
        const d = Math.abs(hp.x - cx)
        if (d < best) { best = d; nearest = hp.pt }
      })
      if (nearest) opts.onPointSelect(nearest)
    }
    cleanup = () => { canvas.onclick = null }
  }
  return cleanup
}

export function drawBarChart(canvas, items, barColor = '#1677FF', isDark = false) {
  if (!canvas || !items || !items.length) return
  const { ctx, w, h } = setupCanvas(canvas)

  const pad = { top: 20, right: 12, bottom: 28, left: 38 }
  const plotW = w - pad.left - pad.right
  const plotH = h - pad.top - pad.bottom
  const maxV = Math.max(...items.map(i => i.value), 10) * 1.15

  ctx.strokeStyle = isDark ? 'rgba(148,163,184,0.14)' : '#E2E8F0'
  ctx.fillStyle = isDark ? '#94A3B8' : '#64748B'
  ctx.font = '10px sans-serif'
  for (let i = 0; i <= 3; i++) {
    const y = pad.top + (plotH * i) / 3
    ctx.beginPath(); ctx.moveTo(pad.left, y); ctx.lineTo(w - pad.right, y); ctx.stroke()
    ctx.fillText(Math.round(maxV * (1 - i / 3)), 4, y + 3)
  }

  const slotW = plotW / items.length
  const barW = Math.min(28, slotW * 0.56)

  items.forEach((it, idx) => {
    const bh = (it.value / maxV) * plotH
    const x = pad.left + idx * slotW + (slotW - barW) / 2
    const y = pad.top + plotH - bh

    ctx.fillStyle = it.value >= 100 ? '#DC2626' : barColor
    ctx.beginPath()
    if (ctx.roundRect) ctx.roundRect(x, y, barW, bh, [4, 4, 0, 0])
    else ctx.rect(x, y, barW, bh)
    ctx.fill()

    ctx.fillStyle = isDark ? '#F1F5F9' : '#1E293B'
    ctx.font = 'bold 9.5px sans-serif'
    ctx.fillText(it.value, x - 2, y - 4)

    ctx.fillStyle = isDark ? '#94A3B8' : '#475569'
    ctx.font = '9.5px sans-serif'
    ctx.fillText(it.label.slice(0, 4), x - 4, h - 9)
  })
}

export function drawDonutChart(canvas, slices, isDark = false) {
  if (!canvas || !slices || !slices.length) return
  const dpr = window.devicePixelRatio || 1
  canvas.width = 140 * dpr
  canvas.height = 140 * dpr
  const ctx = canvas.getContext('2d')
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0)

  const total = slices.reduce((s, x) => s + x.value, 0) || 1
  let start = -Math.PI / 2
  slices.forEach(s => {
    const angle = (s.value / total) * Math.PI * 2
    ctx.beginPath()
    ctx.moveTo(70, 70)
    ctx.arc(70, 70, 56, start, start + angle)
    ctx.closePath()
    ctx.fillStyle = s.color
    ctx.fill()
    start += angle
  })

  ctx.beginPath()
  ctx.arc(70, 70, 32, 0, Math.PI * 2)
  ctx.fillStyle = isDark ? '#131C31' : '#FFFFFF'
  ctx.fill()

  ctx.fillStyle = isDark ? '#F1F5F9' : '#1E293B'
  ctx.font = 'bold 14px sans-serif'
  ctx.textAlign = 'center'
  ctx.fillText(`${total}条`, 70, 75)
  ctx.textAlign = 'start'
}
