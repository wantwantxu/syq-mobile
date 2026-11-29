import { reactive } from 'vue'
import { mockData } from '../data/mockData'

/**
 * 统一数据适配层：所有页面通过此服务层获取数据，
 * 预留 SpringBoot 后端 RESTful API 地址配置与 MOCK 切换逻辑。
 */
export const apiConfig = reactive({
  useMock: true,
  baseUrl: 'http://10.43.12.88:8080/api/v1/hydrology',
  timeout: 8000
})

function clone(obj) {
  return JSON.parse(JSON.stringify(obj))
}

async function request(endpoint, mockSupplier) {
  if (apiConfig.useMock) {
    return clone(mockSupplier())
  }
  try {
    const controller = new AbortController()
    const timer = setTimeout(() => controller.abort(), apiConfig.timeout)
    const res = await fetch(`${apiConfig.baseUrl}${endpoint}`, { signal: controller.signal })
    clearTimeout(timer)
    if (!res.ok) throw new Error(`HTTP ${res.status}`)
    return await res.json()
  } catch (err) {
    console.warn(`[waterApiService] 后端接口 ${endpoint} 请求失败，自动回退至模拟演示数据:`, err)
    return clone(mockSupplier())
  }
}

function filterByRegion(list, regionFilter) {
  if (!regionFilter || regionFilter === 'ALL') return list
  return list.filter(item =>
    (item.area && item.area.includes(regionFilter)) ||
    (item.county && item.county.includes(regionFilter)) ||
    (item.basin && item.basin.includes(regionFilter))
  )
}

export const waterApiService = {
  getRealTimeRainData(regionFilter = 'ALL') {
    return request(`/realtime/rain?region=${regionFilter}`, () =>
      filterByRegion(clone(mockData.rainStations), regionFilter)
    )
  },

  getRealTimeWaterData(regionFilter = 'ALL') {
    return request(`/realtime/water?region=${regionFilter}`, () =>
      filterByRegion(clone(mockData.waterStations), regionFilter)
    )
  },

  getReservoirData(regionFilter = 'ALL') {
    return request(`/realtime/reservoir?region=${regionFilter}`, () =>
      filterByRegion(clone(mockData.reservoirs), regionFilter)
    )
  },

  getGateData(regionFilter = 'ALL') {
    return request(`/realtime/gate?region=${regionFilter}`, () =>
      filterByRegion(clone(mockData.gates), regionFilter)
    )
  },

  getWarningList(regionFilter = 'ALL') {
    return request(`/warnings?region=${regionFilter}`, () => {
      const list = clone(mockData.warnings)
      if (regionFilter === 'ALL') return list
      return list.filter(w => w.area.includes(regionFilter) || w.basin.includes(regionFilter))
    })
  },

  getAlarmCategoryStats(regionFilter = 'ALL') {
    return request(`/alarms/category-stats?region=${regionFilter}`, () =>
      mockData.alarmStatusCatalog.map(grp => ({
        groupId: grp.groupId,
        groupName: grp.groupName,
        items: grp.items.map(it => {
          const filteredStations = regionFilter === 'ALL'
            ? it.stations
            : it.stations.filter(s => s.area.includes(regionFilter) || s.basin.includes(regionFilter))
          const count = regionFilter === 'ALL' ? it.count : filteredStations.length
          return {
            ...it,
            count,
            level: count === 0 ? 'zero' : it.level,
            stations: filteredStations
          }
        })
      }))
    )
  },

  getVideoList(regionFilter = 'ALL') {
    return request(`/videos?region=${regionFilter}`, () => {
      const list = clone(mockData.videos)
      if (regionFilter === 'ALL') return list
      return list.filter(v => v.area.includes(regionFilter))
    })
  },

  getPlanList() {
    return request('/plans', () => clone(mockData.plans))
  },

  getStationDetail(code) {
    return request(`/station/${code}`, () => {
      const r = mockData.rainStations.find(x => x.stcd === code)
      if (r) return { kind: 'rain', data: clone(r) }
      const w = mockData.waterStations.find(x => x.stcd === code)
      if (w) return { kind: 'water', data: clone(w) }
      const res = mockData.reservoirs.find(x => x.reservoirCode === code)
      if (res) return { kind: 'reservoir', data: clone(res) }
      return null
    })
  },

  // 生成合理的历史时间序列模拟数据（含偶发缺测点标记，用于缺测提示演示）
  getHistoricalData(type, stationCode, days = 1) {
    return request(`/history?type=${type}&stcd=${stationCode}&days=${days}`, () => {
      const pointsCount = days <= 1 ? 24 : days <= 3 ? 36 : days <= 7 ? 28 : 30
      const now = new Date(2026, 10, 28, 18, 0)
      const stepMs = (days * 24 * 3600 * 1000) / pointsCount
      const series = []
      let baseVal = 10
      let warnVal = null
      let guaranteeVal = null

      if (type === 'rain') {
        const st = mockData.rainStations.find(s => s.stcd === stationCode) || mockData.rainStations[0]
        baseVal = st.rain1h || 12
      } else if (type === 'waterLevel' || type === 'waterFlow') {
        const st = mockData.waterStations.find(s => s.stcd === stationCode) || mockData.waterStations[0]
        baseVal = type === 'waterLevel' ? st.waterLevel : st.flow
        warnVal = type === 'waterLevel' ? st.warningLevel : null
        guaranteeVal = type === 'waterLevel' ? st.guaranteeLevel : null
      } else {
        const st = mockData.reservoirs.find(s => s.reservoirCode === stationCode) || mockData.reservoirs[0]
        baseVal = type === 'resLevel' ? st.waterLevel : type === 'resInflow' ? st.inflow : st.outflow
        warnVal = type === 'resLevel' ? st.floodLimitLevel : null
        guaranteeVal = type === 'resLevel' ? st.normalLevel : null
      }

      let seed = stationCode.split('').reduce((acc, c) => acc + c.charCodeAt(0), 0)
      const rand = () => {
        seed = (seed * 9301 + 49297) % 233280
        return seed / 233280
      }

      for (let i = 0; i < pointsCount; i++) {
        const t = new Date(now.getTime() - (pointsCount - 1 - i) * stepMs)
        const label = days <= 1
          ? `${String(t.getHours()).padStart(2, '0')}:00`
          : `${t.getMonth() + 1}/${t.getDate()} ${String(t.getHours()).padStart(2, '0')}h`
        const progress = i / (pointsCount - 1)
        let val
        if (type === 'rain') {
          const wave = Math.sin(progress * Math.PI) * baseVal * (0.4 + rand() * 0.7)
          val = Number(Math.max(0, wave).toFixed(1))
        } else if (type === 'waterLevel' || type === 'resLevel') {
          val = Number((baseVal - 1.8 * (1 - progress) + (rand() - 0.45) * 0.22).toFixed(2))
        } else {
          val = Math.round(baseVal * (0.45 + 0.58 * Math.sin(progress * Math.PI * 0.85) + (rand() - 0.5) * 0.1))
        }
        const missing = (i === 7 && days >= 3)
        series.push({ time: label, value: missing ? null : val, missing })
      }
      return { series, warnVal, guaranteeVal }
    })
  }
}
