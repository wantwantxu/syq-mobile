<script setup>
import { ref, computed } from 'vue'
import { getReservoirMatrix, STATUS_LABEL } from '../data/reservoirMatrix'

const props = defineProps({
  reservoir: { type: Object, required: true }
})

const selectedKey = ref('cover')

const matrixData = computed(() => getReservoirMatrix(props.reservoir))

const selectedRow = computed(() =>
  matrixData.value.matrix.find(row => row.items.some(i => i.key === selectedKey.value)) || matrixData.value.matrix[0]
)
const selected = computed(() =>
  selectedRow.value.items.find(i => i.key === selectedKey.value) || selectedRow.value.items[0]
)

function statusTag(status) {
  return status === 'done' ? 'tag-normal' : status === 'progress' ? 'tag-orange' : 'tag-gray'
}
</script>

<template>
  <div class="mx-wrap">
    <!-- 矩阵建设总览 -->
    <div class="card">
      <div class="card-header">
        <div class="card-title">现代化水库运行管理矩阵</div>
        <span class="tag tag-blue">4×4 矩阵</span>
      </div>

      <div class="mx-summary">
        <div class="mx-score-ring" :style="{ background: `conic-gradient(var(--primary-light) 0 ${matrixData.summary.score}%, var(--bg-sub) ${matrixData.summary.score}% 100%)` }">
          <div class="mx-score-num">{{ matrixData.summary.score }}<small>分</small></div>
          <div class="mx-score-lbl">矩阵建设指数</div>
        </div>
        <div class="mx-bars">
          <div v-for="row in matrixData.matrix" :key="row.key" class="mx-bar-row">
            <span class="mx-bar-name">{{ row.short }}</span>
            <div class="mx-bar-track">
              <div class="mx-bar-fill" :style="{ width: row.avg + '%', background: row.color }"></div>
            </div>
            <span class="mx-bar-val">{{ row.avg }}</span>
          </div>
        </div>
      </div>

      <div class="mx-counts">
        <span><i class="mx-dot done"></i>达标 {{ matrixData.summary.done }}</span>
        <span><i class="mx-dot progress"></i>推进中 {{ matrixData.summary.progress }}</span>
        <span><i class="mx-dot todo"></i>待提升 {{ matrixData.summary.todo }}</span>
        <span class="mx-count-total">共 {{ matrixData.summary.total }} 项</span>
      </div>
      <div class="mx-policy">政策依据：{{ matrixData.policy }}</div>
    </div>

    <!-- 4×4 矩阵 -->
    <div class="card">
      <div class="card-header">
        <div class="card-title">"四全 · 四制 · 四预 · 四管" 矩阵总览</div>
        <span style="font-size:11px;color:var(--text-muted)">点击单元格查看</span>
      </div>

      <div class="mx-grid">
        <template v-for="row in matrixData.matrix" :key="row.key">
          <div class="mx-rowhead" :style="{ background: row.color }">{{ row.short }}</div>
          <div
            v-for="cell in row.items"
            :key="cell.key"
            class="mx-cell"
            :class="[cell.status, { active: selected.key === cell.key }]"
            @click="selectedKey = cell.key"
          >
            <span class="mx-cell-dot"></span>
            <span class="mx-cell-name">{{ cell.name }}</span>
            <span class="mx-cell-score">{{ cell.score }}</span>
          </div>
        </template>
      </div>

      <div class="mx-legend">
        <span><i class="mx-dot done"></i>达标</span>
        <span><i class="mx-dot progress"></i>推进中</span>
        <span><i class="mx-dot todo"></i>待提升</span>
        <span style="margin-left:auto;color:var(--text-muted)">格内数字为单项得分</span>
      </div>
    </div>

    <!-- 选中单元详情 -->
    <div class="card mx-detail">
      <div class="row-between" style="margin-bottom:8px">
        <div class="mx-detail-title">
          <span class="mx-detail-row" :style="{ background: selectedRow.color }">{{ selectedRow.short }}</span>
          <strong>{{ selected.name }}</strong>
        </div>
        <span class="tag" :class="statusTag(selected.status)">{{ STATUS_LABEL[selected.status] }} · {{ selected.score }} 分</span>
      </div>

      <div class="mx-detail-desc">{{ selectedRow.name }}（{{ selectedRow.desc }}）</div>
      <div class="mx-detail-summary">{{ selected.summary }}</div>

      <div class="mx-facts">
        <div v-for="(f, i) in selected.facts" :key="i" class="mx-fact">
          <div class="mx-fact-val" :class="{ warn: f.ok === false }">{{ f.value }}</div>
          <div class="mx-fact-lbl">{{ f.label }}</div>
        </div>
      </div>

      <div class="mx-advice">
        <b>提升建议：</b>{{ selected.advice }}
      </div>
    </div>

    <div class="mx-footnote">注：矩阵得分、进度及责任人信息为演示模拟数据，实际以省级矩阵平台及水库管理单位台账为准。</div>
  </div>
</template>

<style scoped>
.mx-summary {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 10px;
}

.mx-score-ring {
  flex: 0 0 88px;
  width: 88px;
  height: 88px;
  border-radius: 50%;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  position: relative;
}
.mx-score-ring::before {
  content: "";
  position: absolute;
  inset: 6px;
  border-radius: 50%;
  background: var(--bg-card);
}
.mx-score-num,
.mx-score-lbl { position: relative; z-index: 1; }
.mx-score-num {
  font-size: 22px;
  font-weight: 800;
  color: var(--primary-light);
  line-height: 1.1;
  font-variant-numeric: tabular-nums;
}
.mx-score-num small { font-size: 10px; font-weight: 500; margin-left: 1px; }
.mx-score-lbl { font-size: 10px; color: var(--text-sub); margin-top: 2px; }

.mx-bars {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 7px;
}
.mx-bar-row {
  display: flex;
  align-items: center;
  gap: 6px;
}
.mx-bar-name {
  width: 26px;
  font-size: 11px;
  font-weight: 700;
  color: var(--text-sub);
  flex: 0 0 auto;
}
.mx-bar-track {
  flex: 1;
  height: 7px;
  border-radius: 99px;
  background: var(--bg-sub);
  border: 1px solid var(--border);
  overflow: hidden;
}
.mx-bar-fill {
  height: 100%;
  border-radius: 99px;
  transition: width 0.4s ease;
}
.mx-bar-val {
  width: 22px;
  text-align: right;
  font-size: 11px;
  font-weight: 700;
  color: var(--text-main);
  font-variant-numeric: tabular-nums;
}

.mx-counts {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 11px;
  color: var(--text-sub);
  background: var(--bg-sub);
  border-radius: 8px;
  padding: 7px 9px;
  margin-bottom: 8px;
  flex-wrap: wrap;
}
.mx-counts span { display: inline-flex; align-items: center; gap: 4px; }
.mx-count-total { margin-left: auto; color: var(--text-muted); }

.mx-dot {
  display: inline-block;
  width: 7px;
  height: 7px;
  border-radius: 50%;
  background: var(--text-muted);
}
.mx-dot.done { background: var(--normal); }
.mx-dot.progress { background: var(--orange-warn); }
.mx-dot.todo { background: var(--text-muted); }

.mx-policy {
  font-size: 10.5px;
  color: var(--text-muted);
  line-height: 1.5;
}

.mx-grid {
  display: grid;
  grid-template-columns: 32px repeat(4, minmax(0, 1fr));
  gap: 5px;
}

.mx-rowhead {
  border-radius: 7px;
  color: #fff;
  font-size: 11px;
  font-weight: 700;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 4px 2px;
}

.mx-cell {
  background: var(--bg-sub);
  border: 1px solid var(--border);
  border-radius: 7px;
  padding: 6px 3px;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 3px;
  cursor: pointer;
  transition: all 0.15s;
  min-height: 52px;
}
.mx-cell:active { transform: scale(0.96); }
.mx-cell.done { background: var(--normal-bg); border-color: rgba(16, 185, 129, 0.32); }
.mx-cell.progress { background: var(--orange-bg); border-color: rgba(234, 88, 12, 0.3); }
.mx-cell.todo { background: var(--bg-sub); border-style: dashed; }
.mx-cell.active {
  box-shadow: 0 0 0 2px var(--primary-light);
  border-color: var(--primary-light);
}

.mx-cell-dot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: var(--text-muted);
}
.mx-cell.done .mx-cell-dot { background: var(--normal); }
.mx-cell.progress .mx-cell-dot { background: var(--orange-warn); }

.mx-cell-name {
  font-size: 11px;
  font-weight: 700;
  color: var(--text-main);
  white-space: nowrap;
}
.mx-cell-score {
  font-size: 9.5px;
  color: var(--text-muted);
  font-variant-numeric: tabular-nums;
}

.mx-legend {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 10.5px;
  color: var(--text-sub);
  margin-top: 8px;
}
.mx-legend span { display: inline-flex; align-items: center; gap: 4px; }

.mx-detail { border-left: 3px solid var(--primary-light); }

.mx-detail-title {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 14px;
}
.mx-detail-row {
  color: #fff;
  font-size: 10.5px;
  font-weight: 700;
  padding: 2px 6px;
  border-radius: 5px;
}

.mx-detail-desc {
  font-size: 11px;
  color: var(--text-muted);
  margin-bottom: 6px;
}

.mx-detail-summary {
  font-size: 12.5px;
  color: var(--text-main);
  line-height: 1.65;
  margin-bottom: 10px;
}

.mx-facts {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(72px, 1fr));
  gap: 6px;
  margin-bottom: 10px;
}
.mx-fact {
  background: var(--bg-sub);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 7px 5px;
  text-align: center;
}
.mx-fact-val {
  font-size: 11.5px;
  font-weight: 700;
  color: var(--text-main);
  line-height: 1.35;
  word-break: break-word;
}
.mx-fact-val.warn { color: var(--red-warn); }
.mx-fact-lbl {
  font-size: 10px;
  color: var(--text-muted);
  margin-top: 3px;
}

.mx-advice {
  font-size: 12px;
  line-height: 1.6;
  color: var(--text-sub);
  background: var(--blue-bg);
  border-radius: 8px;
  padding: 8px 10px;
}
.mx-advice b { color: var(--blue-warn); }

.mx-footnote {
  font-size: 10.5px;
  color: var(--text-muted);
  line-height: 1.5;
  padding: 0 4px;
}
</style>
