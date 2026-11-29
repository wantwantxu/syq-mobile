<script setup>
import { ref, watch, computed } from 'vue'
import { appState, closeModal, selectGlobalRegion, showToast, dataVersion, focusStationOnMap, openStationDetail } from '../stores/appState'
import { apiConfig } from '../services/waterApi'

const regionOptions = [
  { val: 'ALL', label: '全省 · 湘资沅澧四水流域', desc: '省级全网水雨情总览' },
  { val: '湘江流域', label: '流域 · 湘江流域防汛区', desc: '含长沙、岳阳、湘潭、衡阳、永州' },
  { val: '资水流域', label: '流域 · 资水流域防汛区', desc: '含益阳、娄底及柘溪库区' },
  { val: '沅江流域', label: '流域 · 沅江流域防汛区', desc: '含怀化、常德及五强溪库区' },
  { val: '澧水流域', label: '流域 · 澧水流域防汛区', desc: '含张家界、常德石门段' },
  { val: '岳阳市', label: '市级 · 岳阳市（重点防汛区）', desc: '汨罗江、平江县、黄金洞水库' },
  { val: '长沙市', label: '市级 · 长沙市', desc: '湘江长沙站、浏阳河流域' },
  { val: '平江县', label: '县级 · 岳阳市平江县', desc: '基层防汛重点关注县区' }
]

const titles = {
  region: '选择行政区域 / 流域监测范围',
  notification: '值班消息与汛情通知',
  api: '统一数据适配层 (WaterApiService) 配置',
  about: '关于系统与业务规范参考声明',
  threshold: '预警等级与阈值配置说明'
}

const isOpen = computed(() => !!appState.modal.type)

const modalTitle = computed(() => {
  if (appState.modal.type === 'alarm') {
    const it = appState.modal.item
    return it ? `${it.name}（当前 ${it.count} 处）` : '报警指标详情'
  }
  return titles[appState.modal.type] || ''
})

const apiBaseUrl = ref('')
const apiUseMock = ref(true)

watch(() => appState.modal.type, type => {
  if (type === 'api') {
    apiBaseUrl.value = apiConfig.baseUrl
    apiUseMock.value = apiConfig.useMock
  }
})

function saveApiConfig() {
  apiConfig.baseUrl = apiBaseUrl.value.trim()
  apiConfig.useMock = apiUseMock.value
  closeModal()
  dataVersion.value++
  showToast(apiConfig.useMock ? '已启用演示模拟数据模式' : '已切换为实时后端接口模式（请求异常时自动兜底）')
}
</script>

<template>
  <Transition name="modal-fade">
    <div v-if="isOpen" class="modal-backdrop" @click.self="closeModal()">
      <div class="modal-card">
        <div class="modal-head">
          <span>{{ modalTitle }}</span>
          <button class="btn btn-outline btn-sm" @click="closeModal()">关闭</button>
        </div>
        <div class="modal-body">
          <!-- 报警指标详情 -->
          <div v-if="appState.modal.type === 'alarm'">
            <div style="background:var(--blue-bg);padding:8px 10px;border-radius:8px;font-size:11.5px;margin-bottom:10px;color:var(--text-main)">
              <b>判定阈值规则：</b>{{ appState.modal.item?.thresholdDesc }}
            </div>
            <template v-if="appState.modal.item?.stations?.length">
              <div
                v-for="st in appState.modal.item.stations"
                :key="st.stcd + st.time"
                class="card"
                style="margin:0 0 8px;padding:10px;background:var(--bg-sub)"
              >
                <div class="row-between" style="margin-bottom:4px">
                  <strong>{{ st.name }}</strong>
                  <span style="font-size:11px;color:var(--text-muted)">{{ st.time }}</span>
                </div>
                <div style="font-size:11.5px;color:var(--text-sub);margin-bottom:6px">
                  <div>所属区域：{{ st.area }} · {{ st.basin }}（站码：{{ st.stcd }}）</div>
                  <div style="margin-top:2px">实测/状态：<b style="color:var(--red-warn)">{{ st.val }}</b> ｜ 阈值：{{ st.limit }}</div>
                </div>
                <div style="display:flex;gap:6px">
                  <button class="btn btn-primary btn-sm" style="flex:1" @click="closeModal(); focusStationOnMap(st.stcd)">地图定位</button>
                  <button class="btn btn-outline btn-sm" style="flex:1" @click="closeModal(); openStationDetail(st.stcd)">测站档案</button>
                </div>
              </div>
            </template>
            <div v-else style="text-align:center;color:var(--normal);padding:18px;font-weight:600">✓ 当前监测范围内所有测站该项指标均正常，暂无触发记录</div>
          </div>

          <!-- 区域选择 -->
          <div v-else-if="appState.modal.type === 'region'" style="display:flex;flex-direction:column;gap:8px">
            <div
              v-for="o in regionOptions"
              :key="o.val"
              class="card modal-region-item"
              :class="{ selected: appState.regionFilter === o.val }"
              @click="selectGlobalRegion(o.val, o.label)"
            >
              <div class="row-between">
                <strong>{{ o.label }}</strong>
                <span v-if="appState.regionFilter === o.val" class="tag tag-blue">当前范围</span>
              </div>
              <div style="font-size:11px;color:var(--text-sub);margin-top:3px">{{ o.desc }}</div>
            </div>
          </div>

          <!-- 通知中心 -->
          <div v-else-if="appState.modal.type === 'notification'" style="display:flex;flex-direction:column;gap:8px">
            <div class="card" style="margin:0;padding:10px;border-left:3px solid var(--red-warn)">
              <div class="row-between"><strong>【红色预警】汨罗江平江站超警 1.36m</strong><span style="font-size:11px;color:var(--text-muted)">17:40</span></div>
              <div style="font-size:11.5px;color:var(--text-sub);margin-top:3px">请值班员重点监视水位涨势并核实沿河乡镇转移叫应落实情况。</div>
            </div>
            <div class="card" style="margin:0;padding:10px;border-left:3px solid var(--orange-warn)">
              <div class="row-between"><strong>【水库调度】黄金洞水库超汛限 0.85m</strong><span style="font-size:11px;color:var(--text-muted)">16:50</span></div>
              <div style="font-size:11.5px;color:var(--text-sub);margin-top:3px">水库已开启溢洪道按 420m³/s 下泄，请注意下游河道水位衔接。</div>
            </div>
            <div class="card" style="margin:0;padding:10px;border-left:3px solid var(--blue-warn)">
              <div class="row-between"><strong>【运维提醒】溆浦北斗溪站已切北斗备份</strong><span style="font-size:11px;color:var(--text-muted)">15:10</span></div>
              <div style="font-size:11.5px;color:var(--text-sub);margin-top:3px">主信道受暴雨影响丢包，北斗卫星短报文信道运行正常。</div>
            </div>
          </div>

          <!-- 接口配置 -->
          <div v-else-if="appState.modal.type === 'api'" style="line-height:1.6">
            <p style="margin-bottom:8px;color:var(--text-sub)">本系统已封装标准 RESTful 数据接口层，支持一键对接 SpringBoot 水利信息化后端服务：</p>
            <div style="margin-bottom:8px">
              <label style="font-weight:700;display:block;margin-bottom:3px">后端服务基地址 (Base URL)：</label>
              <input v-model="apiBaseUrl" type="text" class="input-ctrl" style="width:100%" />
            </div>
            <div class="row-between" style="margin-bottom:10px;padding:8px;background:var(--bg-sub);border-radius:8px">
              <span>启用内置演示模拟数据 (MOCK_DATA)</span>
              <label class="switch"><input v-model="apiUseMock" type="checkbox" /><span class="slider"></span></label>
            </div>
            <div style="font-size:11px;color:var(--text-muted);margin-bottom:10px">
              已预留接口方法：getRealTimeRainData()、getRealTimeWaterData()、getReservoirData()、getWarningList()、getHistoricalData()、getStationDetail()、getVideoList()、getPlanList()。
            </div>
            <button class="btn btn-primary" style="width:100%" @click="saveApiConfig()">保存接口配置</button>
          </div>

          <!-- 阈值说明 -->
          <div v-else-if="appState.modal.type === 'threshold'" style="font-size:12px;line-height:1.6;color:var(--text-sub)">
            <p style="margin-bottom:8px">系统支持按不同流域、河道断面及水库防洪特征值配置四级预警阈值（以下为演示标准，实际以当地水文业务规则为准）：</p>
            <div class="data-table-wrap">
              <table class="data-table">
                <tr><th>预警等级</th><th>暴雨(6h)参考</th><th>河道水位参考</th><th>响应要求</th></tr>
                <tr><td><span class="tag tag-blue">蓝色预警</span></td><td>30 ~ 49.9 mm</td><td>接近警戒 (距警0.5m)</td><td>关注水雨情变化</td></tr>
                <tr><td><span class="tag tag-yellow">黄色预警</span></td><td>50 ~ 69.9 mm</td><td>达到警戒水位</td><td>加密测报、巡堤查险</td></tr>
                <tr><td><span class="tag tag-orange">橙色预警</span></td><td>70 ~ 99.9 mm</td><td>超警戒 1.0m 以上</td><td>危险区人员转移准备</td></tr>
                <tr><td><span class="tag tag-red">红色预警</span></td><td>≥ 100.0 mm</td><td>接近或超保证水位</td><td>最高等级应急响应</td></tr>
              </table>
            </div>
          </div>

          <!-- 关于 -->
          <div v-else-if="appState.modal.type === 'about'" style="line-height:1.65;color:var(--text-sub)">
            <p style="margin-bottom:8px"><strong style="color:var(--text-main)">防汛水雨情综合监测 App（智慧水利移动业务端）</strong></p>
            <p style="margin-bottom:8px"><b>产品定位：</b>面向各级水利局、水文中心、防汛指挥部、水库管理单位及基层防汛值班人员，提供移动端水雨情监测、降雨等值线空间分析、洪水预警处置、时段统计与预案辅助。</p>
            <p style="margin-bottom:8px"><b>业务参考与免责声明：</b>本系统在交互与功能设计上参考了国家及地方公开水文信息服务与智慧水利建设经验。<b>本项目未宣称获得任何政府机构认证或官方推荐，当前展示的所有站点监测数值、降雨等值面及预警均为演示模拟数据。</b>正式工程部署时应结合当地水利厅、水文中心的实际测报规范、SL/T 水文通信规约及网络安全等保要求进行对接。</p>
          </div>
        </div>
      </div>
    </div>
  </Transition>
</template>

<style scoped>
.modal-region-item {
  margin: 0;
  padding: 10px;
  cursor: pointer;
  transition: border-color 0.15s, background 0.15s;
}

.modal-region-item.selected {
  border-color: var(--primary-light);
  background: var(--blue-bg);
}
</style>
