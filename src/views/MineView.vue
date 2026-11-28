<script setup>
import { computed } from 'vue'
import { appState, openModal, openMonitor, showToast } from '../stores/appState'
import { apiConfig } from '../services/waterApi'

const favCount = computed(() => appState.favorites.length)

function toggleDark(e) {
  appState.isDark = e.target.checked
}

function onAutoRefresh(e) {
  appState.autoRefresh = Number(e.target.value)
  showToast(e.target.value === '0' ? '已切换为手动刷新' : `自动刷新周期已设为 ${e.target.options[e.target.selectedIndex].text}`)
}
</script>

<template>
  <section class="tab-page">
    <div class="card" style="background:linear-gradient(135deg,#0F4C81,#1677FF);color:#fff;border:none">
      <div style="display:flex;align-items:center;gap:12px">
        <div style="width:48px;height:48px;border-radius:50%;background:rgba(255,255,255,0.2);display:flex;align-items:center;justify-content:center;font-size:20px;font-weight:800">陈</div>
        <div style="flex:1">
          <div style="font-size:16px;font-weight:700">陈建国 <span class="brand-badge" style="margin-left:4px">防汛值班长</span></div>
          <div style="font-size:11.5px;opacity:0.88;margin-top:3px">省水文水资源勘测中心 · 汛情值班室</div>
          <div style="font-size:11px;opacity:0.78;margin-top:2px">值班班次：主汛期 A 班 (08:00 - 20:00)</div>
        </div>
      </div>
    </div>

    <div class="card">
      <div class="card-header"><div class="card-title">关注站点与流域管理</div></div>
      <div class="list-item row-between" @click="openMonitor('rain')">
        <span>已关注重点监测站点</span>
        <span style="color:var(--primary-light);font-weight:700">{{ favCount }} 个测站 ▸</span>
      </div>
      <div class="list-item row-between" @click="openModal('region')">
        <span>默认关注流域范围</span>
        <span style="color:var(--text-sub)">{{ appState.regionLabel }} ▸</span>
      </div>
    </div>

    <div class="card">
      <div class="card-header"><div class="card-title">值班提醒与系统参数</div></div>
      <div class="list-item row-between">
        <div>
          <div style="font-weight:600">超警/暴雨红色预警强提醒</div>
          <div style="font-size:11px;color:var(--text-muted)">接收河道超警、水库超汛限即时推送</div>
        </div>
        <label class="switch">
          <input type="checkbox" checked @change="showToast('预警订阅设置已保存')" />
          <span class="slider"></span>
        </label>
      </div>
      <div class="list-item row-between">
        <div>
          <div style="font-weight:600">夜间值班深色护眼模式</div>
          <div style="font-size:11px;color:var(--text-muted)">降低夜间防汛值班屏幕眩光</div>
        </div>
        <label class="switch">
          <input type="checkbox" :checked="appState.isDark" @change="toggleDark" />
          <span class="slider"></span>
        </label>
      </div>
      <div class="list-item row-between">
        <span>数据自动刷新周期</span>
        <select class="select-ctrl" style="padding:4px 8px;font-size:12px" :value="appState.autoRefresh" @change="onAutoRefresh">
          <option value="0">手动刷新</option>
          <option value="30">每 30 秒</option>
          <option value="60">每 1 分钟</option>
          <option value="300">每 5 分钟</option>
        </select>
      </div>
      <div class="list-item row-between">
        <span>地图默认专题图层</span>
        <select
          class="select-ctrl"
          style="padding:4px 8px;font-size:12px"
          @change="showToast('默认图层已更新为：' + $event.target.options[$event.target.selectedIndex].text)"
        >
          <option value="isoline">降雨等值面 + 全部测站</option>
          <option value="warning">仅预警/超警站点</option>
          <option value="reservoir">重点水库与河道水系</option>
        </select>
      </div>
    </div>

    <div class="card">
      <div class="card-header"><div class="card-title">数据接口与系统声明</div></div>
      <div class="list-item row-between" @click="openModal('api')">
        <span>SpringBoot 后端 API 适配层配置</span>
        <span class="tag tag-blue">{{ apiConfig.useMock ? 'MOCK 演示模式' : '实时接口' }} ▸</span>
      </div>
      <div class="list-item row-between" @click="openModal('about')">
        <span>关于系统与业务规范参考声明</span>
        <span style="color:var(--text-sub)">v2.4.0 ▸</span>
      </div>
    </div>
  </section>
</template>
