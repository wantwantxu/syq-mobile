<script setup>
import { ref, computed, watch } from 'vue'
import { appState, closeSubpage } from '../stores/appState'
import { mockData } from '../data/mockData'

const activePlanId = ref(appState.planId)

watch(() => appState.planId, v => { activePlanId.value = v })

const activePlan = computed(() => mockData.plans.find(p => p.planId === activePlanId.value) || null)

function backToList() {
  activePlanId.value = null
}
</script>

<template>
  <div class="subpage-overlay">
    <div class="subpage-header">
      <button class="icon-btn" @click="closeSubpage('plan')">←</button>
      <strong style="font-size:15px">数字化防汛预案库</strong>
      <span class="brand-badge">辅助处置</span>
    </div>
    <div class="subpage-body">
      <template v-if="activePlan">
        <div style="margin-bottom:8px">
          <button class="btn btn-outline btn-sm" @click="backToList">← 返回全部预案列表</button>
        </div>
        <div class="card">
          <div class="row-between" style="margin-bottom:6px">
            <span class="tag tag-orange">{{ activePlan.planType }}</span>
            <span style="font-size:11px;color:var(--text-muted)">{{ activePlan.version }}</span>
          </div>
          <h3 style="font-size:15.5px;margin-bottom:8px">{{ activePlan.planName }}</h3>
          <div style="font-size:12px;color:var(--text-sub);line-height:1.65">
            <div><b>适用区域：</b>{{ activePlan.area }}</div>
            <div><b>适用工程：</b>{{ activePlan.targetProject }}</div>
            <div><b>风险等级：</b><span style="color:var(--red-warn);font-weight:700">{{ activePlan.riskLevel }}</span></div>
            <div><b>启动条件：</b>{{ activePlan.condition }}</div>
          </div>
        </div>

        <div class="card">
          <div class="card-header"><div class="card-title">标准化应急响应流程图</div></div>
          <div>
            <div v-for="(st, i) in activePlan.steps" :key="i" class="flow-step">
              <div style="font-size:11px;color:var(--primary-light);font-weight:700">阶段 {{ i + 1 }}</div>
              <div style="font-size:12.5px;font-weight:600;margin-top:2px">{{ st }}</div>
            </div>
          </div>
        </div>

        <div class="card">
          <div class="card-header"><div class="card-title">组织职责与处置措施</div></div>
          <p style="font-size:12px;margin-bottom:6px"><b>组织职责：</b>{{ activePlan.orgDuty }}</p>
          <p style="font-size:12px;margin-bottom:6px"><b>处置措施：</b>{{ activePlan.measures }}</p>
          <p style="font-size:12px;margin-bottom:6px"><b>应急物资：</b>{{ activePlan.materials }}</p>
          <p style="font-size:12px;color:var(--primary-light)"><b>值班联系：</b>{{ activePlan.contacts }}</p>
          <div style="font-size:11px;color:var(--text-muted);margin-top:8px">注：预案内容为演示数据，实际业务以各级防指正式印发版本为准。</div>
        </div>
      </template>

      <template v-else>
        <div class="card" style="padding:10px">
          <div style="font-size:12px;color:var(--text-sub)">涵盖防汛总体、水库、河道防洪、山洪灾害、暴雨应急、超警处置、超汛限处置及工程险情等预案体系。</div>
        </div>
        <div
          v-for="p in mockData.plans"
          :key="p.planId"
          class="card"
          style="cursor:pointer"
          @click="activePlanId = p.planId"
        >
          <div class="row-between" style="margin-bottom:5px">
            <span class="tag tag-blue">{{ p.planType }}</span>
            <span style="font-size:11px;color:var(--text-muted)">{{ p.version }}</span>
          </div>
          <div style="font-size:14px;font-weight:700;margin-bottom:4px">{{ p.planName }}</div>
          <div style="font-size:11.5px;color:var(--text-sub)">适用区域：{{ p.area }} · {{ p.targetProject }}</div>
        </div>
      </template>
    </div>
  </div>
</template>
