<script setup>
import { ref, computed, watch } from 'vue'
import { getThreeDams } from '../data/reservoirMatrix'
import { showToast } from '../stores/appState'
import ChartCanvas from './ChartCanvas.vue'

const props = defineProps({
  reservoir: { type: Object, required: true }
})

const TASK_STATUS_LABEL = { done: '已落实', progress: '推进中', todo: '待提升' }

const activeDam = ref('safety')
const expandedTask = ref('')
const checking = ref(false)
const checkDone = ref(false)
const checkResult = ref(null)
const ecoAdviceOpen = ref(false)
const ecoAdvice = ref([])
const patrolling = ref(false)
const records = ref([])
const extraFindings = ref(0)

const data = computed(() => getThreeDams(props.reservoir))
const damTabs = computed(() => [data.value.safety, data.value.eco, data.value.smart])
const activeData = computed(() => data.value[activeDam.value])

watch(() => props.reservoir?.reservoirCode, () => {
  expandedTask.value = ''
  checking.value = false
  checkDone.value = false
  checkResult.value = null
  ecoAdviceOpen.value = false
  ecoAdvice.value = []
  patrolling.value = false
  extraFindings.value = 0
  records.value = data.value.smart.records.map(r => ({ ...r }))
}, { immediate: true })

function damTag(status) {
  return status === 'done' ? 'tag-normal' : status === 'progress' ? 'tag-orange' : 'tag-gray'
}

function toggleTask(key) {
  expandedTask.value = expandedTask.value === key ? '' : key
}

function runSafetyCheck() {
  if (checking.value) return
  checking.value = true
  checkDone.value = false
  setTimeout(() => {
    checking.value = false
    checkDone.value = true
    checkResult.value = data.value.safety.check
    showToast('安全体检完成，已生成诊断结论')
  }, 900)
}

function toggleEcoAdvice() {
  ecoAdviceOpen.value = !ecoAdviceOpen.value
  if (ecoAdviceOpen.value) ecoAdvice.value = data.value.eco.advice
}

function runSmartPatrol() {
  if (patrolling.value) return
  patrolling.value = true
  setTimeout(() => {
    patrolling.value = false
    const res = props.reservoir
    const over = res.waterLevel > res.floodLimitLevel
    if (over) extraFindings.value += 1
    records.value.unshift({
      time: '刚刚',
      type: '无人机巡检',
      content: over
        ? '坝顶、坝坡、溢洪道及下游消能区巡检 1 架次，AI 识别溢洪道下游局部冲刷迹象 1 处（已生成处置工单）'
        : '坝顶、上下游坝坡、溢洪道巡检 1 架次（12 分钟），AI 识别未发现异常',
      result: over ? '关注' : '正常'
    })
    showToast(over ? '智能巡检完成：识别关注事项 1 处，已生成处置工单' : '智能巡检完成：未发现异常')
  }, 1000)
}
</script>

<template>
  <div class="td-wrap">
    <!-- 三个大坝总览 -->
    <div class="card">
      <div class="card-header">
        <div class="card-title">安全大坝 · 生态大坝 · 智能大坝</div>
        <span class="tag tag-blue">三个大坝</span>
      </div>
      <div class="td-dam-grid">
        <div
          v-for="d in damTabs"
          :key="d.key"
          class="td-dam-card"
          :class="{ active: activeDam === d.key }"
          @click="activeDam = d.key"
        >
          <div class="td-dam-name" :style="{ color: d.color }">{{ d.label }}</div>
          <div class="td-dam-pct" :style="{ color: d.color }">{{ d.progress }}<small>%</small></div>
          <div class="td-dam-track">
            <div class="td-dam-fill" :style="{ width: d.progress + '%', background: d.color }"></div>
          </div>
          <div class="td-dam-motto">{{ d.motto }}</div>
        </div>
      </div>
      <div class="td-policy">政策依据：{{ data.policy }} —— 以构建现代化水库运行管理矩阵为抓手，统筹推进"三个大坝"建设。</div>
    </div>

    <!-- ==================== 安全大坝 ==================== -->
    <template v-if="activeDam === 'safety'">
      <div class="card">
        <div class="card-header">
          <div class="card-title">安全大坝 · 总体评价</div>
          <span class="tag" :class="data.safety.safetyClass === '一类坝' ? 'tag-normal' : 'tag-orange'">安全鉴定：{{ data.safety.safetyClass }}</span>
        </div>
        <div class="td-headline">
          <div class="td-headline-score">
            <b>{{ data.safety.progress }}<small>%</small></b>
            <span>重点任务完成度</span>
          </div>
          <div class="td-motto-line">{{ data.safety.motto }}</div>
        </div>
        <div class="td-duty-list">
          <div v-for="d in data.safety.duties" :key="d.role" class="td-duty-item">
            <span class="td-duty-role">{{ d.role }}</span>
            <span class="td-duty-name">{{ d.name }}</span>
          </div>
        </div>
      </div>

      <div class="card">
        <div class="card-header">
          <div class="card-title">大坝安全监测</div>
          <span style="font-size:11px;color:var(--text-muted)">测点在线率 {{ data.safety.onlineRate }}%</span>
        </div>
        <div class="td-mon-grid">
          <div v-for="it in data.safety.indicators" :key="it.name" class="td-mon-item" :class="{ warn: !it.ok }">
            <div class="td-mon-val">{{ it.value }}<small>{{ it.unit }}</small></div>
            <div class="td-mon-name">{{ it.name }}</div>
            <div class="td-mon-limit">{{ it.limit }}</div>
          </div>
        </div>
        <div class="td-meta-row">
          <span>🐜 白蚁等害堤动物防治：{{ data.safety.whiteAnt }}</span>
          <span>🚶 巡视检查：{{ data.safety.patrol }}</span>
        </div>
        <button class="btn btn-primary" style="width:100%;margin-top:10px" :disabled="checking" @click="runSafetyCheck">
          {{ checking ? '正在开展安全体检…' : '一键安全体检' }}
        </button>

        <div v-if="checkDone && checkResult" class="td-check-result">
          <div class="row-between" style="margin-bottom:8px">
            <strong style="font-size:13px">体检结论</strong>
            <span class="tag" :class="checkResult.score >= 88 ? 'tag-normal' : 'tag-orange'">体检评分 {{ checkResult.score }} 分</span>
          </div>
          <div v-for="it in checkResult.items" :key="it.name" class="td-check-row">
            <span class="td-check-icon" :class="it.level">{{ it.level === 'ok' ? '✓' : '!' }}</span>
            <div>
              <div class="td-check-name">{{ it.name }}</div>
              <div class="td-check-note">{{ it.note }}</div>
            </div>
          </div>
          <div class="td-check-conclusion">{{ checkResult.conclusion }}</div>
        </div>
      </div>
    </template>

    <!-- ==================== 生态大坝 ==================== -->
    <template v-else-if="activeDam === 'eco'">
      <div class="card">
        <div class="card-header">
          <div class="card-title">生态流量保障</div>
          <span class="tag" :class="data.eco.ecoNow >= data.eco.target ? 'tag-normal' : 'tag-red'">
            {{ data.eco.ecoNow >= data.eco.target ? '下泄达标' : '下泄不足' }}
          </span>
        </div>
        <div class="td-eco-kpi">
          <div class="td-mon-item">
            <div class="td-mon-val">{{ data.eco.target }}<small>m³/s</small></div>
            <div class="td-mon-name">生态流量目标</div>
          </div>
          <div class="td-mon-item" :class="{ warn: data.eco.ecoNow < data.eco.target }">
            <div class="td-mon-val">{{ data.eco.ecoNow }}<small>m³/s</small></div>
            <div class="td-mon-name">当前下泄流量</div>
          </div>
          <div class="td-mon-item">
            <div class="td-mon-val">{{ data.eco.guarantee }}<small>%</small></div>
            <div class="td-mon-name">年度保证率</div>
          </div>
        </div>
        <div class="td-chart-title">近 24 小时生态流量下泄过程（红线为生态流量目标）</div>
        <ChartCanvas kind="line" :series="data.eco.series" color="#10B981" :warn-line="data.eco.target" warn-label="生态目标" unit="m³/s" height="170px" />
        <div class="td-eco-note">24h 达标率 {{ data.eco.rate24h }}% · 调度模式：{{ data.eco.mode }}</div>
      </div>

      <div class="card">
        <div class="card-header">
          <div class="card-title">生态调度建议</div>
          <button class="btn btn-outline btn-sm" @click="toggleEcoAdvice">{{ ecoAdviceOpen ? '收起' : '生成建议' }}</button>
        </div>
        <div v-if="ecoAdviceOpen" class="td-advice-list">
          <div v-for="(line, i) in ecoAdvice" :key="i" class="td-advice-item">
            <span class="td-advice-dot"></span>
            <span>{{ line }}</span>
          </div>
        </div>
        <div v-else class="td-eco-note">点击"生成建议"，结合当前下泄流量、目标与生态设施条件生成生态调度建议。</div>
      </div>

      <div class="card">
        <div class="card-header"><div class="card-title">水生态保护成效</div></div>
        <div class="td-eco-kpi four" style="margin-bottom:8px">
          <div class="td-mon-item">
            <div class="td-mon-val">{{ data.eco.waterQuality }}</div>
            <div class="td-mon-name">水质类别</div>
          </div>
          <div class="td-mon-item">
            <div class="td-mon-val" style="font-size:13px">{{ data.eco.trophic }}</div>
            <div class="td-mon-name">营养状态</div>
          </div>
          <div class="td-mon-item">
            <div class="td-mon-val">{{ data.eco.cleanTimes }}<small>次</small></div>
            <div class="td-mon-name">年度清漂</div>
          </div>
          <div class="td-mon-item">
            <div class="td-mon-val">{{ data.eco.cleanTons }}<small>t</small></div>
            <div class="td-mon-name">打捞漂浮物</div>
          </div>
        </div>
        <div class="td-facility">
          <div class="row-between td-facility-row"><span>生态流量泄放设施</span><b>{{ data.eco.ecoFacility }}</b></div>
          <div class="row-between td-facility-row"><span>分层取水</span><b>{{ data.eco.layering }}</b></div>
          <div class="row-between td-facility-row"><span>过鱼设施</span><b>{{ data.eco.fishway }}</b></div>
          <div class="row-between td-facility-row"><span>水域岸线"四乱"问题</span><b>{{ data.eco.sihu }} 处</b></div>
        </div>
      </div>
    </template>

    <!-- ==================== 智能大坝 ==================== -->
    <template v-else>
      <div class="card">
        <div class="card-header">
          <div class="card-title">"天空地水工"一体化感知体系</div>
          <span class="tag tag-blue">{{ data.smart.perception.length }} 类感知</span>
        </div>
        <div v-for="p in data.smart.perception" :key="p.key" class="td-perc-row">
          <span class="td-perc-tag">{{ p.tag }}</span>
          <div class="td-perc-main">
            <div class="row-between">
              <strong style="font-size:12.5px">{{ p.name }}</strong>
              <span class="td-perc-rate">{{ p.rate }}%</span>
            </div>
            <div class="td-perc-detail">{{ p.detail }}</div>
            <div class="td-perc-track">
              <div class="td-perc-fill" :style="{ width: p.rate + '%' }"></div>
            </div>
          </div>
        </div>
      </div>

      <div class="card">
        <div class="card-header">
          <div class="card-title">智能诊断体系</div>
          <span class="tag" :class="data.smart.healthIndex >= 90 ? 'tag-normal' : 'tag-orange'">坝体健康指数 {{ data.smart.healthIndex }} 分</span>
        </div>
        <div v-for="m in data.smart.diagnosisModels" :key="m.name" class="td-diag-row">
          <div class="row-between">
            <strong style="font-size:12.5px">{{ m.name }}</strong>
            <span class="tag" :class="m.level === 'ok' ? 'tag-normal' : 'tag-orange'">{{ m.result }}</span>
          </div>
          <div class="td-diag-model">{{ m.model }}</div>
          <div class="td-diag-note">{{ m.note }}</div>
        </div>
        <div class="td-diag-conclusion">诊断结论：{{ data.smart.diagConclusion }}</div>
      </div>

      <div class="card">
        <div class="card-header">
          <div class="card-title">智能决策支持（四预）</div>
          <span class="tag tag-blue">数据+机理双驱动</span>
        </div>
        <div class="td-decision-grid">
          <div v-for="t in data.smart.decisionTiles" :key="t.key" class="td-decision-tile">
            <div class="td-decision-label">{{ t.label }}</div>
            <div class="td-decision-val">{{ t.value }}</div>
            <div class="td-decision-desc">{{ t.desc }}</div>
          </div>
        </div>
      </div>

      <div class="card">
        <div class="card-header">
          <div class="card-title">智能运行维护</div>
          <button class="btn btn-primary btn-sm" :disabled="patrolling" @click="runSmartPatrol">
            {{ patrolling ? '巡检中…' : '启动智能巡检' }}
          </button>
        </div>
        <div class="td-maint-kpi">
          <div class="td-maint-box"><b>{{ data.smart.aiEvents }}</b><span>AI 识别场景(类)</span></div>
          <div class="td-maint-box"><b>{{ data.smart.aiFindings + extraFindings }}</b><span>识别隐患(处)</span></div>
          <div class="td-maint-box"><b>{{ data.smart.aiFixRate }}%</b><span>隐患整改率</span></div>
        </div>
        <div class="td-eco-note" style="margin-bottom:8px">无人机自动巡检频次：{{ data.smart.droneFreq }} · 融合视频监控、无人机与智能移动终端</div>
        <div v-for="(r, i) in records" :key="i" class="td-record">
          <div class="row-between">
            <span class="td-record-type">{{ r.type }}</span>
            <span class="tag" :class="r.result === '正常' ? 'tag-normal' : 'tag-orange'">{{ r.result }}</span>
          </div>
          <div class="td-record-content">{{ r.content }}</div>
          <div class="td-record-time">{{ r.time }}</div>
        </div>
      </div>
    </template>

    <!-- ==================== 重点任务落实（通用） ==================== -->
    <div class="card">
      <div class="card-header">
        <div class="card-title">重点任务落实 · {{ activeData.label }}（{{ activeData.tasks.length }} 项）</div>
        <span style="font-size:11px;color:var(--text-muted)">点击展开</span>
      </div>
      <div
        v-for="(t, i) in activeData.tasks"
        :key="t.key"
        class="td-task"
        :class="{ open: expandedTask === t.key }"
        @click="toggleTask(t.key)"
      >
        <div class="td-task-head">
          <span class="td-task-idx">{{ i + 1 }}</span>
          <span class="td-task-title">{{ t.title }}</span>
          <span class="tag" :class="damTag(t.status)">{{ TASK_STATUS_LABEL[t.status] }}</span>
          <span class="td-task-caret">{{ expandedTask === t.key ? '▾' : '▸' }}</span>
        </div>
        <div class="td-task-bar">
          <div class="td-task-fill" :style="{ width: t.progress + '%' }"></div>
        </div>
        <div v-if="expandedTask === t.key" class="td-task-body">
          <div class="td-task-block"><b>指导意见要求：</b>{{ t.requirement }}</div>
          <div class="td-task-block"><b>本库现状：</b>{{ t.current }}</div>
          <div class="td-task-block measure"><b>下一步措施：</b>{{ t.measure }}</div>
        </div>
      </div>
    </div>

    <div class="td-footnote">注：任务进度、监测数值、巡检记录等均为演示模拟数据，实际以水库管理单位台账及"三个大坝"实施方案为准。</div>
  </div>
</template>

<style scoped>
.td-dam-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 7px;
  margin-bottom: 9px;
}
.td-dam-card {
  background: var(--bg-sub);
  border: 1px solid var(--border);
  border-radius: 10px;
  padding: 9px 7px;
  cursor: pointer;
  transition: all 0.15s;
}
.td-dam-card:active { transform: scale(0.97); }
.td-dam-card.active {
  background: var(--bg-card);
  border-color: var(--primary-light);
  box-shadow: 0 0 0 2px rgba(22, 119, 255, 0.16);
}
.td-dam-name { font-size: 12.5px; font-weight: 800; }
.td-dam-pct {
  font-size: 19px;
  font-weight: 800;
  line-height: 1.25;
  font-variant-numeric: tabular-nums;
}
.td-dam-pct small { font-size: 10px; font-weight: 500; }
.td-dam-track {
  height: 5px;
  border-radius: 99px;
  background: var(--border);
  overflow: hidden;
  margin: 4px 0 5px;
}
.td-dam-fill { height: 100%; border-radius: 99px; transition: width 0.4s ease; }
.td-dam-motto { font-size: 9.5px; color: var(--text-muted); line-height: 1.35; }

.td-policy {
  font-size: 10.5px;
  color: var(--text-muted);
  line-height: 1.55;
}

.td-headline {
  display: flex;
  align-items: center;
  gap: 12px;
  background: var(--red-bg);
  border-radius: 10px;
  padding: 9px 11px;
  margin-bottom: 9px;
}
.td-headline-score { text-align: center; flex: 0 0 auto; }
.td-headline-score b {
  display: block;
  font-size: 22px;
  font-weight: 800;
  color: var(--red-warn);
  line-height: 1.1;
  font-variant-numeric: tabular-nums;
}
.td-headline-score b small { font-size: 10px; font-weight: 500; }
.td-headline-score span { font-size: 10px; color: var(--text-sub); }
.td-motto-line {
  font-size: 12px;
  font-weight: 600;
  color: var(--text-main);
  line-height: 1.5;
}

.td-duty-list {
  display: flex;
  flex-direction: column;
  gap: 5px;
}
.td-duty-item {
  display: flex;
  gap: 8px;
  font-size: 11.5px;
  line-height: 1.5;
}
.td-duty-role {
  flex: 0 0 88px;
  color: var(--text-sub);
  font-weight: 600;
}
.td-duty-name { color: var(--text-main); flex: 1; }

.td-mon-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 6px;
}
.td-mon-item {
  background: var(--bg-sub);
  border: 1px solid var(--border);
  border-radius: 9px;
  padding: 8px 4px;
  text-align: center;
}
.td-mon-item.warn {
  background: var(--red-bg);
  border-color: rgba(220, 38, 38, 0.3);
}
.td-mon-val {
  font-size: 16px;
  font-weight: 800;
  color: var(--text-main);
  line-height: 1.2;
  font-variant-numeric: tabular-nums;
}
.td-mon-val small { font-size: 9.5px; font-weight: 500; margin-left: 1px; }
.td-mon-item.warn .td-mon-val { color: var(--red-warn); }
.td-mon-name { font-size: 10.5px; color: var(--text-sub); margin-top: 3px; }
.td-mon-limit { font-size: 9.5px; color: var(--text-muted); margin-top: 2px; }

.td-meta-row {
  display: flex;
  flex-direction: column;
  gap: 4px;
  font-size: 11px;
  color: var(--text-sub);
  background: var(--bg-sub);
  border-radius: 8px;
  padding: 7px 9px;
  margin-top: 8px;
  line-height: 1.45;
}

.td-check-result {
  margin-top: 10px;
  background: var(--bg-sub);
  border: 1px solid var(--border);
  border-radius: 10px;
  padding: 10px;
  animation: fadeInUp 0.25s ease;
}
@keyframes fadeInUp {
  from { opacity: 0; transform: translateY(6px); }
  to { opacity: 1; transform: translateY(0); }
}
.td-check-row {
  display: flex;
  gap: 7px;
  align-items: flex-start;
  padding: 5px 0;
  border-bottom: 1px dashed var(--border);
}
.td-check-row:last-of-type { border-bottom: none; }
.td-check-icon {
  flex: 0 0 16px;
  width: 16px;
  height: 16px;
  border-radius: 50%;
  font-size: 10px;
  font-weight: 800;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  margin-top: 1px;
}
.td-check-icon.ok { background: var(--normal); }
.td-check-icon.warn { background: var(--orange-warn); }
.td-check-name { font-size: 12px; font-weight: 700; color: var(--text-main); }
.td-check-note { font-size: 11px; color: var(--text-sub); line-height: 1.5; }
.td-check-conclusion {
  margin-top: 8px;
  font-size: 11.5px;
  line-height: 1.6;
  color: var(--text-main);
  background: var(--blue-bg);
  border-radius: 8px;
  padding: 7px 9px;
}

.td-eco-kpi {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 6px;
  margin-bottom: 10px;
}
.td-eco-kpi .td-mon-item { padding: 8px 3px; }
.td-eco-kpi.four { grid-template-columns: repeat(4, 1fr); }

.td-chart-title {
  font-size: 11px;
  color: var(--text-sub);
  font-weight: 600;
  margin-bottom: 4px;
}
.td-eco-note {
  font-size: 11px;
  color: var(--text-sub);
  line-height: 1.55;
}

.td-advice-list {
  display: flex;
  flex-direction: column;
  gap: 7px;
  animation: fadeInUp 0.25s ease;
}
.td-advice-item {
  display: flex;
  gap: 7px;
  font-size: 11.5px;
  line-height: 1.6;
  color: var(--text-main);
}
.td-advice-dot {
  flex: 0 0 6px;
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: var(--normal);
  margin-top: 6px;
}

.td-facility {
  border-top: 1px solid var(--border);
  padding-top: 4px;
}
.td-facility-row {
  font-size: 11.5px;
  padding: 5px 0;
  border-bottom: 1px dashed var(--border);
  align-items: flex-start;
}
.td-facility-row:last-child { border-bottom: none; }
.td-facility-row span { color: var(--text-sub); flex: 0 0 108px; }
.td-facility-row b { color: var(--text-main); text-align: right; font-weight: 600; line-height: 1.5; }

.td-perc-row {
  display: flex;
  gap: 8px;
  align-items: flex-start;
  padding: 7px 0;
  border-bottom: 1px dashed var(--border);
}
.td-perc-row:last-child { border-bottom: none; padding-bottom: 2px; }
.td-perc-tag {
  flex: 0 0 24px;
  width: 24px;
  height: 24px;
  border-radius: 7px;
  background: var(--blue-bg);
  color: var(--blue-warn);
  font-size: 11px;
  font-weight: 800;
  display: flex;
  align-items: center;
  justify-content: center;
}
.td-perc-main { flex: 1; min-width: 0; }
.td-perc-rate {
  font-size: 11px;
  font-weight: 700;
  color: var(--primary-light);
  font-variant-numeric: tabular-nums;
}
.td-perc-detail {
  font-size: 10.5px;
  color: var(--text-sub);
  line-height: 1.5;
  margin: 2px 0 4px;
}
.td-perc-track {
  height: 4px;
  border-radius: 99px;
  background: var(--bg-sub);
  border: 1px solid var(--border);
  overflow: hidden;
}
.td-perc-fill {
  height: 100%;
  background: linear-gradient(90deg, #2563EB, #38BDF8);
  border-radius: 99px;
}

.td-diag-row {
  background: var(--bg-sub);
  border: 1px solid var(--border);
  border-radius: 9px;
  padding: 8px 9px;
  margin-bottom: 7px;
}
.td-diag-model { font-size: 10.5px; color: var(--text-muted); margin-top: 2px; }
.td-diag-note { font-size: 11px; color: var(--text-sub); line-height: 1.5; margin-top: 3px; }
.td-diag-conclusion {
  font-size: 11.5px;
  line-height: 1.6;
  color: var(--text-main);
  background: var(--blue-bg);
  border-radius: 8px;
  padding: 8px 9px;
}

.td-decision-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 7px;
}
.td-decision-tile {
  background: var(--bg-sub);
  border: 1px solid var(--border);
  border-radius: 10px;
  padding: 9px 10px;
}
.td-decision-label {
  font-size: 10.5px;
  color: var(--text-sub);
  font-weight: 600;
}
.td-decision-val {
  font-size: 17px;
  font-weight: 800;
  color: var(--primary-light);
  line-height: 1.3;
  font-variant-numeric: tabular-nums;
}
.td-decision-desc {
  font-size: 10px;
  color: var(--text-muted);
  line-height: 1.4;
  margin-top: 2px;
}

.td-maint-kpi {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 6px;
  margin-bottom: 8px;
}
.td-maint-box {
  background: var(--bg-sub);
  border: 1px solid var(--border);
  border-radius: 9px;
  padding: 8px 4px;
  text-align: center;
}
.td-maint-box b {
  display: block;
  font-size: 16px;
  font-weight: 800;
  color: var(--primary-light);
  line-height: 1.2;
  font-variant-numeric: tabular-nums;
}
.td-maint-box span { font-size: 10px; color: var(--text-sub); }

.td-record {
  background: var(--bg-sub);
  border: 1px solid var(--border);
  border-radius: 9px;
  padding: 8px 9px;
  margin-bottom: 6px;
  animation: fadeInUp 0.25s ease;
}
.td-record-type { font-size: 11.5px; font-weight: 700; color: var(--text-main); }
.td-record-content { font-size: 11px; color: var(--text-sub); line-height: 1.55; margin-top: 4px; }
.td-record-time { font-size: 10px; color: var(--text-muted); margin-top: 3px; }

.td-task {
  border-bottom: 1px solid var(--border);
  padding: 9px 0;
  cursor: pointer;
}
.td-task:first-of-type { padding-top: 2px; }
.td-task:last-child { border-bottom: none; padding-bottom: 2px; }
.td-task-head {
  display: flex;
  align-items: center;
  gap: 7px;
}
.td-task-idx {
  flex: 0 0 18px;
  width: 18px;
  height: 18px;
  border-radius: 5px;
  background: var(--primary-bg);
  color: var(--primary-light);
  font-size: 10.5px;
  font-weight: 800;
  display: flex;
  align-items: center;
  justify-content: center;
}
.td-task-title {
  flex: 1;
  font-size: 12.5px;
  font-weight: 700;
  color: var(--text-main);
  line-height: 1.4;
}
.td-task-caret { font-size: 10px; color: var(--text-muted); }
.td-task-bar {
  height: 4px;
  border-radius: 99px;
  background: var(--bg-sub);
  border: 1px solid var(--border);
  overflow: hidden;
  margin: 6px 0 0 25px;
}
.td-task-fill {
  height: 100%;
  border-radius: 99px;
  background: linear-gradient(90deg, var(--primary-light), #38BDF8);
  transition: width 0.4s ease;
}
.td-task-body {
  margin: 8px 0 0 25px;
  display: flex;
  flex-direction: column;
  gap: 6px;
  animation: fadeInUp 0.22s ease;
}
.td-task-block {
  font-size: 11.5px;
  line-height: 1.65;
  color: var(--text-sub);
  background: var(--bg-sub);
  border-radius: 8px;
  padding: 7px 9px;
}
.td-task-block b { color: var(--text-main); }
.td-task-block.measure {
  background: var(--blue-bg);
}
.td-task-block.measure b { color: var(--blue-warn); }

.td-footnote {
  font-size: 10.5px;
  color: var(--text-muted);
  line-height: 1.5;
  padding: 0 4px;
}
</style>
