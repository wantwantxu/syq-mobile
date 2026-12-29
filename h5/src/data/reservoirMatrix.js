import { mockData } from './mockData'

/**
 * 水库现代化管理矩阵 & "三个大坝" 演示数据模型
 * 政策依据：
 *  1. 水利部《关于加快构建现代化水库运行管理矩阵的指导意见》（2023 年 8 月）——"四全""四制""四预""四管" 4×4 矩阵
 *  2. 水利部《关于推进安全大坝、生态大坝、智能大坝建设的指导意见》（2026 年 11 月）
 * 说明：以下指标、进度、责任人等均为前端演示模拟数据，不代表真实工程状况。
 */

export const POLICY = {
  matrix: '水利部《关于加快构建现代化水库运行管理矩阵的指导意见》（2023 年 8 月印发）',
  dams: '水利部《关于推进安全大坝、生态大坝、智能大坝建设的指导意见》（2026 年 11 月印发）'
}

export const STATUS_LABEL = { done: '达标', progress: '推进中', todo: '待提升' }

const DEFAULT_PROFILE = {
  size: '中型', damType: '混凝土重力坝', builtYear: 1985,
  manager: '水库管理所', staff: 30,
  safetyClass: '一类坝', safetyValid: '2025-01 鉴定，有效期至 2030-01',
  reinforced: '运行状况良好，未列入除险加固', hazards: 2, hazardsFixed: 2,
  maturity: 'standard',
  onlineRate: 97.5, sensorCount: 50, cameras: 24, drones: 1, beidou: 4,
  forecastHours: 6, accuracy: 92, twinLevel: 'standard', twinLabel: 'L2 级（数据底板+专业模型）',
  drills: 2, checkups: 4, facilityRate: 98, patrol: '每日 2 次',
  dutyGov: '属地县级人民政府（分管负责人）',
  dutyDept: '属地县级水行政主管部门（分管负责人）',
  dutyUnit: '水库管理单位（主要负责人）',
  dutyPatrol: '专职巡查员 2 名',
  whiteAnt: '诱杀装置 36 套，未见活动',
  generators: 4, satPhones: 3, drawdown: '72 小时放空至死水位',
  ecoTarget: 2.0, ecoGuarantee: 97.5, waterQuality: 'Ⅱ类', trophic: '中营养',
  layering: '未建设', fishway: '规划中', ecoFacility: '已建（生态放水设施）',
  retrofitNote: '已配套生态流量泄放设施并加装在线流量计',
  cleanTimes: 10, cleanTons: 60, sihu: 0,
  ecoValue: '库区生态环境持续改善，正探索水生态产品价值实现与碳汇评估。',
  builtNote: '已建立竣工数字档案与监测测点台账，正推进 BIM 轻量化建模。',
  healthIndex: 92, diagConclusion: '坝体及近坝岸坡工作性态总体平稳',
  planVersion: 'V2026.1',
  aiEvents: 8, droneFreq: '每周 2 次', aiFindings: 4, aiFixRate: 100,
  disp: 3.0, seep: 1.8, seepLimit: 3.0, uplift: 0.20, slopeDisp: 3.0,
  satPatches: 0, underwaterFreq: '每季度 1 次', piezometers: 12, dispPoints: 8, crackMeters: 4,
  slopeFactor: 1.42, ecoMode: '生态基流保障调度'
}

const PROFILES = {
  RES001: {
    size: '中型', damType: '浆砌石重力坝', builtYear: 1978,
    manager: '平江县黄金洞水库管理所', staff: 26,
    safetyClass: '二类坝', safetyValid: '2025-09 鉴定，有效期至 2030-09',
    reinforced: '2019 年完成除险加固', hazards: 3, hazardsFixed: 3,
    maturity: 'basic',
    onlineRate: 96.5, sensorCount: 42, cameras: 18, drones: 1, beidou: 4,
    forecastHours: 6, accuracy: 91.5, twinLevel: 'basic', twinLabel: 'L2 级（基础数据底板）',
    drills: 2, checkups: 4, facilityRate: 97, patrol: '每日 2 次',
    dutyGov: '平江县人民政府（分管副县长）',
    dutyDept: '平江县水利局（分管副局长）',
    dutyUnit: '黄金洞水库管理所（所长）',
    dutyPatrol: '专职巡查员 2 名',
    whiteAnt: '诱杀装置 36 套，未见活动',
    generators: 4, satPhones: 3, drawdown: '72 小时放空至死水位',
    ecoTarget: 1.20, ecoGuarantee: 96.2, waterQuality: 'Ⅱ类', trophic: '中营养',
    layering: '未建设', fishway: '规划中', ecoFacility: '已建（利用灌溉放水涵管）',
    retrofitNote: '2019 年除险加固同步改造放水涵管，保障生态基流下泄',
    cleanTimes: 9, cleanTons: 46, sihu: 0,
    ecoValue: '库区已创建省级水利风景区，年接待研学与生态观光约 3.2 万人次；碳汇评估处于前期研究阶段。',
    builtNote: '建设年代较早，已完成历史图纸数字化与 BIM 轻量化建模，数智资产随除险加固同步移交。',
    healthIndex: 86, diagConclusion: '坝体整体稳定，渗流与扬压力指标受高水位影响偏高，需持续跟踪',
    planVersion: 'V2026.2',
    aiEvents: 6, droneFreq: '每周 1 次', aiFindings: 5, aiFixRate: 100,
    disp: 2.1, seep: 2.4, seepLimit: 3.0, uplift: 0.23, slopeDisp: 3.2,
    satPatches: 0, underwaterFreq: '每半年 1 次', piezometers: 8, dispPoints: 6, crackMeters: 3,
    slopeFactor: 1.38, ecoMode: '生态基流保障调度'
  },
  RES002: {
    size: '大型', damType: '混凝土面板堆石坝', builtYear: 1995,
    manager: '长沙市株树桥水库管理局', staff: 68,
    safetyClass: '一类坝', safetyValid: '2024-06 鉴定，有效期至 2029-06',
    reinforced: '运行状况良好，未列入除险加固', hazards: 2, hazardsFixed: 2,
    maturity: 'standard',
    onlineRate: 98.2, sensorCount: 68, cameras: 32, drones: 2, beidou: 6,
    forecastHours: 9, accuracy: 93.8, twinLevel: 'standard', twinLabel: 'L2 级（数据底板+专业模型）',
    drills: 3, checkups: 4, facilityRate: 99, patrol: '每日 2 次',
    dutyGov: '长沙市人民政府（分管副市长）',
    dutyDept: '长沙市水利局（分管副局长）',
    dutyUnit: '株树桥水库管理局（局长）',
    dutyPatrol: '专职巡查员 4 名',
    whiteAnt: '诱杀装置 48 套，未见活动',
    generators: 5, satPhones: 4, drawdown: '96 小时放空至死水位',
    ecoTarget: 2.50, ecoGuarantee: 98.5, waterQuality: 'Ⅱ类', trophic: '贫-中营养',
    layering: '未建设', fishway: '规划中', ecoFacility: '已建（生态放水钢管）',
    retrofitNote: '2022 年增设生态放水钢管并加装在线流量计',
    cleanTimes: 12, cleanTons: 78, sihu: 0,
    ecoValue: '长沙市重要饮用水水源地，水源涵养与供水生态效益显著；正开展库区碳汇本底调查。',
    builtNote: '建设期采用 CAD 协同设计，已建立竣工数字档案与监测测点台账，正推进 BIM 轻量化建模。',
    healthIndex: 93, diagConclusion: '各监测物理量变化平稳，坝体及近坝岸坡安全状态良好',
    planVersion: 'V2026.1',
    aiEvents: 8, droneFreq: '每周 2 次', aiFindings: 3, aiFixRate: 100,
    disp: 3.4, seep: 1.2, seepLimit: 2.5, uplift: 0.19, slopeDisp: 2.4,
    satPatches: 0, underwaterFreq: '每季度 1 次', piezometers: 16, dispPoints: 10, crackMeters: 5,
    slopeFactor: 1.46, ecoMode: '生态基流保障调度'
  },
  RES003: {
    size: '大型', damType: '混凝土支墩坝', builtYear: 1962,
    manager: '湖南省柘溪水电厂', staff: 126,
    safetyClass: '一类坝', safetyValid: '2023-11 鉴定，有效期至 2028-11',
    reinforced: '2016—2020 年完成除险加固', hazards: 1, hazardsFixed: 1,
    maturity: 'advanced',
    onlineRate: 99.1, sensorCount: 126, cameras: 64, drones: 3, beidou: 9,
    forecastHours: 12, accuracy: 95.2, twinLevel: 'advanced', twinLabel: 'L3 级（数字孪生试点）',
    drills: 4, checkups: 6, facilityRate: 99.5, patrol: '每日 3 次',
    dutyGov: '益阳市人民政府（分管副市长）',
    dutyDept: '湖南省水利厅（分管负责人）',
    dutyUnit: '湖南省柘溪水电厂（厂长）',
    dutyPatrol: '专职巡查员 6 名',
    whiteAnt: '诱杀装置 72 套，未见活动',
    generators: 8, satPhones: 6, drawdown: '120 小时放空至死水位',
    ecoTarget: 25.0, ecoGuarantee: 99.0, waterQuality: 'Ⅱ类', trophic: '中营养',
    layering: '已建（分层取水）', fishway: '已建（集运鱼系统）', ecoFacility: '已建（机组生态基流+生态泄放闸）',
    retrofitNote: '除险加固期间同步建成分层取水与集运鱼系统',
    cleanTimes: 18, cleanTons: 210, sihu: 0,
    ecoValue: '库区为国家湿地公园试点，生态渔业与库区旅游年综合收益超 2000 万元；开展水库碳汇功能评估试点。',
    builtNote: '建设期采用传统设计与施工，已通过数字孪生试点完成全要素 BIM 建模与建设期档案数字化。',
    healthIndex: 94, diagConclusion: '坝体变形与渗流性态稳定，支墩结构工作状态正常',
    planVersion: 'V2026.1',
    aiEvents: 12, droneFreq: '每日 1 次自动巡检', aiFindings: 8, aiFixRate: 100,
    disp: 4.6, seep: 2.8, seepLimit: 4.0, uplift: 0.20, slopeDisp: 4.1,
    satPatches: 0, underwaterFreq: '每季度 1 次', piezometers: 28, dispPoints: 18, crackMeters: 9,
    slopeFactor: 1.51, ecoMode: '生态基流+脉冲生态泄放'
  },
  RES004: {
    size: '大型', damType: '混凝土重力坝', builtYear: 1996,
    manager: '五凌电力五强溪水电厂', staff: 142,
    safetyClass: '一类坝', safetyValid: '2024-03 鉴定，有效期至 2029-03',
    reinforced: '运行状况良好，未列入除险加固', hazards: 2, hazardsFixed: 2,
    maturity: 'advanced',
    onlineRate: 98.8, sensorCount: 142, cameras: 78, drones: 3, beidou: 12,
    forecastHours: 12, accuracy: 94.6, twinLevel: 'advanced', twinLabel: 'L3 级（数字孪生）',
    drills: 4, checkups: 6, facilityRate: 99.2, patrol: '每日 3 次',
    dutyGov: '怀化市人民政府（分管副市长）',
    dutyDept: '湖南省水利厅（分管负责人）',
    dutyUnit: '五凌电力五强溪水电厂（厂长）',
    dutyPatrol: '专职巡查员 6 名',
    whiteAnt: '诱杀装置 60 套，未见活动',
    generators: 10, satPhones: 8, drawdown: '144 小时放空至死水位',
    ecoTarget: 60.0, ecoGuarantee: 98.6, waterQuality: 'Ⅱ类', trophic: '中营养',
    layering: '已建（分层取水）', fishway: '已建（鱼类增殖站+过鱼设施）', ecoFacility: '已建（生态机组）',
    retrofitNote: '已建成生态机组并纳入年度生态调度计划',
    cleanTimes: 22, cleanTons: 320, sihu: 0,
    ecoValue: '库区生态渔业与旅游年收益约 3500 万元；已开展水库碳汇本底调查与生态产品价值核算。',
    builtNote: '建设期应用 BIM 进行枢纽布置比选，已移交竣工数字档案与全要素数智资产。',
    healthIndex: 95, diagConclusion: '坝体及坝基渗流控制良好，变形趋势平稳',
    planVersion: 'V2026.1',
    aiEvents: 14, droneFreq: '每日 1 次自动巡检', aiFindings: 6, aiFixRate: 100,
    disp: 5.2, seep: 2.1, seepLimit: 3.5, uplift: 0.18, slopeDisp: 3.8,
    satPatches: 0, underwaterFreq: '每季度 1 次', piezometers: 30, dispPoints: 20, crackMeters: 10,
    slopeFactor: 1.52, ecoMode: '多目标生态调度'
  },
  RES005: {
    size: '大型', damType: '碾压混凝土重力坝', builtYear: 1998,
    manager: '湖南江垭水利水电有限公司', staff: 88,
    safetyClass: '一类坝', safetyValid: '2025-01 鉴定，有效期至 2030-01',
    reinforced: '运行状况良好，未列入除险加固', hazards: 1, hazardsFixed: 1,
    maturity: 'standard',
    onlineRate: 97.6, sensorCount: 98, cameras: 44, drones: 2, beidou: 6,
    forecastHours: 9, accuracy: 93.2, twinLevel: 'standard', twinLabel: 'L2 级（数据底板+专业模型）',
    drills: 3, checkups: 4, facilityRate: 98.6, patrol: '每日 2 次',
    dutyGov: '张家界市人民政府（分管副市长）',
    dutyDept: '湖南省水利厅（分管负责人）',
    dutyUnit: '湖南江垭水利水电有限公司（总经理）',
    dutyPatrol: '专职巡查员 4 名',
    whiteAnt: '诱杀装置 40 套，未见活动',
    generators: 6, satPhones: 4, drawdown: '96 小时放空至死水位',
    ecoTarget: 8.5, ecoGuarantee: 97.8, waterQuality: 'Ⅰ类', trophic: '贫营养',
    layering: '已建（分层取水）', fishway: '已建（鱼类增殖放流站）', ecoFacility: '已建（生态放水洞）',
    retrofitNote: '2018 年生态放水洞投运，保障下游生态基流',
    cleanTimes: 14, cleanTons: 96, sihu: 0,
    ecoValue: '库区水质常年保持Ⅰ类，为下游供水与生态补水提供优质水源；碳汇评估处于前期研究阶段。',
    builtNote: '建设期采用碾压混凝土快速施工技术，已建立竣工数字档案并开展 BIM 轻量化建模。',
    healthIndex: 94, diagConclusion: '坝体工作性态正常，渗流与变形指标平稳',
    planVersion: 'V2026.1',
    aiEvents: 9, droneFreq: '每周 2 次', aiFindings: 4, aiFixRate: 100,
    disp: 3.0, seep: 1.6, seepLimit: 3.0, uplift: 0.17, slopeDisp: 2.9,
    satPatches: 0, underwaterFreq: '每半年 1 次', piezometers: 20, dispPoints: 12, crackMeters: 6,
    slopeFactor: 1.48, ecoMode: '生态基流保障调度'
  }
}

function getProfile(res) {
  return { ...DEFAULT_PROFILE, ...(PROFILES[res.reservoirCode] || {}) }
}

function avg(nums) {
  if (!nums.length) return 0
  return Math.round(nums.reduce((a, b) => a + b, 0) / nums.length)
}

/* ============================ 4×4 管理矩阵 ============================ */

function buildMatrix(res, p) {
  const over = res.waterLevel > res.floodLimitLevel
  const exceed = Number((res.waterLevel - res.floodLimitLevel).toFixed(2))
  const activeWarnings = mockData.warnings.filter(w => w.stationCode === res.reservoirCode).length
  const twinScore = p.twinLevel === 'advanced' ? 95 : p.twinLevel === 'standard' ? 84 : 68
  const twinStatus = p.twinLevel === 'advanced' ? 'done' : p.twinLevel === 'standard' ? 'progress' : 'todo'
  const allOnline = p.onlineRate >= 97.5
  const allWeather = p.onlineRate >= 97
  const mechanismOk = p.maturity !== 'basic'
  const hazardOk = p.safetyClass === '一类坝'

  return [
    {
      key: 'quan', name: '四全管理', short: '四全', color: '#1677FF',
      desc: '全覆盖、全要素、全天候、全周期',
      items: [
        {
          key: 'cover', name: '全覆盖', status: 'done', score: 96,
          summary: '本库已纳入省级现代化水库运行管理矩阵平台统一监管，管护主体与责任人落实到人。',
          facts: [
            { label: '矩阵平台接入', value: '已接入' },
            { label: '责任人公示', value: '已公示' },
            { label: '监管层级', value: '省—市—县—库' },
            { label: '巡查责任人', value: '已落实' }
          ],
          advice: '按月核对责任人变更信息，确保持续与省级矩阵平台同步。'
        },
        {
          key: 'element', name: '全要素', status: allOnline ? 'done' : 'progress', score: Math.round(p.onlineRate),
          summary: '雨水情、工情、安全监测、生态流量、视频监控、库容等运行管理要素全量汇集。',
          facts: [
            { label: '监测要素', value: `${p.sensorCount} 项（台/套）` },
            { label: '视频监控', value: `${p.cameras} 路` },
            { label: '数据完整率', value: `${p.onlineRate}%`, ok: allOnline },
            { label: '档案要素', value: '12 类' }
          ],
          advice: allOnline
            ? '持续开展多源数据质量校核与清洗，保持要素完整率稳定。'
            : '补传离线测点并排查低电压、信号弱测点，尽快提升要素完整率至 97.5% 以上。'
        },
        {
          key: 'allweather', name: '全天候', status: allWeather ? 'done' : 'progress', score: allWeather ? 95 : 90,
          summary: '7×24 小时自动监测与值班值守，主汛期逐日自动报汛，主备通信信道可自动切换。',
          facts: [
            { label: '自动测报', value: '5 分钟/次' },
            { label: '值班值守', value: '7×24 h' },
            { label: '备份信道', value: '北斗短报文' },
            { label: '报汛方式', value: '逐日自动报汛' }
          ],
          advice: '主汛期前开展通信双信道切换演练，确保断路断网条件下报文可达。'
        },
        {
          key: 'lifecycle', name: '全周期', status: 'done', score: 92,
          summary: `${p.builtYear} 年建成投运，已建立"规划—建设—运行—鉴定—除险"全生命周期档案。`,
          facts: [
            { label: '投运年份', value: `${p.builtYear} 年` },
            { label: '安全鉴定', value: p.safetyClass },
            { label: '除险加固', value: p.reinforced.replace(/，.*$/, '') },
            { label: '档案数字化', value: '已建档' }
          ],
          advice: '按期开展大坝安全鉴定，动态更新工程全生命周期数字档案与数智资产。'
        }
      ]
    },
    {
      key: 'zhi', name: '四制（治）体系', short: '四制', color: '#0D9488',
      desc: '体制、机制、法治、责任制',
      items: [
        {
          key: 'system', name: '体制', status: 'done', score: 93,
          summary: '落实水库管护主体、管护人员与管护经费，管理单位履职到位。',
          facts: [
            { label: '管护主体', value: p.manager },
            { label: '管护人员', value: `${p.staff} 人` },
            { label: '管护经费', value: '已落实' },
            { label: '管理范围', value: '已划定' }
          ],
          advice: '结合矩阵建设明确岗位职责清单，定期组织业务培训与考核。'
        },
        {
          key: 'mechanism', name: '机制', status: mechanismOk ? 'done' : 'progress', score: mechanismOk ? 90 : 84,
          summary: '推行专业化管护与"巡查—养护—维修"分离机制，维修养护实行年度计划管理。',
          facts: [
            { label: '管护模式', value: '专业化管护' },
            { label: '巡查频次', value: p.patrol },
            { label: '维修养护', value: '年度计划' },
            { label: '设施完好率', value: `${p.facilityRate}%` }
          ],
          advice: mechanismOk
            ? '完善管护绩效评价，将巡查发现率、隐患整改率纳入考核。'
            : '建议引入专业化管护队伍，建立巡查、养护、维修分离的常态化机制。'
        },
        {
          key: 'law', name: '法治', status: 'done', score: 90,
          summary: '完成工程管理与保护范围划定及确权登记，依法管控库容与岸线。',
          facts: [
            { label: '划界确权', value: '已完成' },
            { label: '库容管控', value: '无侵占' },
            { label: '岸线监管', value: '常态巡查' },
            { label: '涉河审批', value: '合规' }
          ],
          advice: '持续运用卫星遥感与视频手段复核管理范围内疑似违规图斑。'
        },
        {
          key: 'duty', name: '责任制', status: 'done', score: 97,
          summary: '全面落实以行政首长负责制为核心的大坝安全责任制，"三个责任人"及巡查责任人公示到位。',
          facts: [
            { label: '政府责任人', value: '已落实' },
            { label: '主管部门责任人', value: '已落实' },
            { label: '管理单位责任人', value: '已落实' },
            { label: '巡查责任人', value: p.dutyPatrol }
          ],
          advice: '汛前汛中动态更新公示牌与矩阵平台责任人信息，组织履职培训。'
        }
      ]
    },
    {
      key: 'yu', name: '四预措施', short: '四预', color: '#D97706',
      desc: '预报、预警、预演、预案',
      items: [
        {
          key: 'forecast', name: '预报', status: 'done', score: Math.round(p.accuracy),
          summary: `已批复水库洪水预报方案，预见期 ${p.forecastHours} h，预报精度 ${p.accuracy}%。`,
          facts: [
            { label: '预见期', value: `${p.forecastHours} h` },
            { label: '预报精度', value: `${p.accuracy}%` },
            { label: '预报方案', value: '已批复' },
            { label: '降雨预报', value: '三道防线' }
          ],
          advice: '滚动开展预报误差复盘，持续率定模型参数，延长有效预见期。'
        },
        {
          key: 'warn', name: '预警', status: 'done', score: 93,
          summary: '分级设置监控预警指标与阈值，预警信息通过短信、APP、广播多渠道发布并落实"叫应"闭环。',
          facts: [
            { label: '预警指标', value: '三级' },
            { label: '发布渠道', value: '短信/APP/广播' },
            { label: '叫应反馈', value: '闭环' },
            { label: '当前生效预警', value: `${activeWarnings} 条`, ok: activeWarnings === 0 }
          ],
          advice: '汛期动态校验预警阈值，确保预警提前量与叫应到达率。'
        },
        {
          key: 'rehearsal', name: '预演', status: twinStatus, score: twinScore,
          summary: p.twinLevel === 'advanced'
            ? '依托数字孪生场景开展洪水演进与调度预演，支持正向预演与逆向推演。'
            : p.twinLevel === 'standard'
              ? '已配置洪水演进预演场景与专业模型，数字孪生仿真引擎待接入。'
              : '已配置简化预演场景，尚未接入数字孪生仿真引擎。',
          facts: [
            { label: '预演场景', value: `${p.twinLevel === 'advanced' ? 3 : p.twinLevel === 'standard' ? 2 : 1} 套` },
            { label: '孪生底板', value: p.twinLabel },
            { label: '仿真引擎', value: p.twinLevel === 'advanced' ? '已接入' : '待接入', ok: p.twinLevel === 'advanced' },
            { label: '预演频次', value: p.twinLevel === 'advanced' ? '汛前+汛中' : '汛前 1 次' }
          ],
          advice: p.twinLevel === 'advanced'
            ? '持续丰富多目标调度预演场景，强化预演成果与实测数据对比验证。'
            : '建议按数字孪生水利建设要求接入仿真引擎，实现洪水演进与调度方案预演。'
        },
        {
          key: 'plan', name: '预案', status: 'done', score: 93,
          summary: '水库调度规程、大坝安全管理（防汛）应急预案现行有效，年度开展实战演练。',
          facts: [
            { label: '调度规程', value: '现行有效' },
            { label: '应急预案', value: p.planVersion },
            { label: '年度演练', value: `${p.drills} 次` },
            { label: '应急物资', value: '预置到位' }
          ],
          advice: '汛后及时复盘修订预案，将矩阵预演成果转化为可执行的调度预案。'
        }
      ]
    },
    {
      key: 'guan', name: '四管工作', short: '四管', color: '#7C3AED',
      desc: '除险、体检、维护、安全',
      items: [
        {
          key: 'danger', name: '除险', status: hazardOk ? 'done' : 'progress', score: hazardOk ? 94 : 86,
          summary: hazardOk
            ? '工程运行状况良好，无病险隐患，未列入除险加固计划。'
            : `已实施除险加固（${p.reinforced}），病险隐患已消除，需持续开展成效评估。`,
          facts: [
            { label: '安全类别', value: p.safetyClass, ok: hazardOk },
            { label: '除险加固', value: p.reinforced.replace(/，.*$/, '') },
            { label: '病险隐患', value: '无' },
            { label: '降等报废', value: '不适用' }
          ],
          advice: hazardOk
            ? '保持常态化隐患排查，发现隐患及时处置并动态更新台账。'
            : '建议汛后开展除险加固后评价与专项安全鉴定，持续跟踪病险指标。'
        },
        {
          key: 'checkup', name: '体检', status: 'done', score: 92,
          summary: `常态化开展安全体检，最近一次安全鉴定结论为${p.safetyClass}，在有效期内。`,
          facts: [
            { label: '安全鉴定', value: p.safetyClass },
            { label: '鉴定有效期', value: p.safetyValid.split('，')[0] },
            { label: '年度体检', value: `${p.checkups} 次` },
            { label: '健康指数', value: `${p.healthIndex} 分` }
          ],
          advice: '将智能诊断结果纳入安全体检报告，实现"人工体检+智能诊断"双校验。'
        },
        {
          key: 'maintain', name: '维护', status: 'done', score: 90,
          summary: '规范开展大坝、溢洪道、泄洪闸等建筑物及设施维修养护，落实白蚁等害堤动物防治。',
          facts: [
            { label: '维修养护', value: '年度计划执行' },
            { label: '白蚁防治', value: p.whiteAnt.replace(/，.*$/, '') },
            { label: '设施完好率', value: `${p.facilityRate}%` },
            { label: '闸门启闭', value: '定期试运行' }
          ],
          advice: '汛前完成闸门启闭机与备用电源试运行，做好维护记录归档。'
        },
        {
          key: 'safety', name: '安全', status: over ? 'progress' : 'done', score: over ? 82 : 95,
          summary: over
            ? `库水位 ${res.waterLevel.toFixed(2)} m，超汛限 ${exceed} m，正按调度指令控泄并加密巡查监测。`
            : '汛限水位管理严格，安全生产风险查找、研判、预警、防范、处置、责任"六项机制"落实到位。',
          facts: [
            { label: '汛限管理', value: over ? `超汛限 ${exceed} m` : '正常', ok: !over },
            { label: '风险管控', value: '六项机制' },
            { label: '隐患排查', value: '闭环整改' },
            { label: '安全生产', value: over ? '加密监测中' : '无事故', ok: !over }
          ],
          advice: over
            ? '严格执行调度指令，加快降低库水位至汛限以下，加密渗流、变形与消能工巡查监测，泄洪前落实下游预警。'
            : '保持汛限水位刚性约束，汛前开展风险辨识与隐患排查闭环管理。'
        }
      ]
    }
  ]
}

export function getReservoirMatrix(reservoir) {
  const res = reservoir || mockData.reservoirs[0]
  const p = getProfile(res)
  const matrix = buildMatrix(res, p)
  const all = matrix.flatMap(row => row.items)
  const rows = matrix.map(row => ({ ...row, avg: avg(row.items.map(i => i.score)) }))
  return {
    policy: POLICY.matrix,
    matrix: rows,
    summary: {
      score: avg(all.map(i => i.score)),
      done: all.filter(i => i.status === 'done').length,
      progress: all.filter(i => i.status === 'progress').length,
      todo: all.filter(i => i.status === 'todo').length,
      total: all.length
    }
  }
}

/* ============================ 三个大坝 ============================ */

function buildEcoSeries(res, p) {
  const target = p.ecoTarget
  let seed = res.reservoirCode.split('').reduce((a, c) => a + c.charCodeAt(0), 0)
  const rand = () => {
    seed = (seed * 9301 + 49297) % 233280
    return seed / 233280
  }
  const dipIndex = p.maturity === 'advanced' ? -1 : p.maturity === 'standard' ? 14 : 5
  const series = []
  for (let i = 0; i < 24; i++) {
    const hour = (i + 6) % 24
    const wave = 1.18 + 0.12 * Math.sin((i / 24) * Math.PI * 2) + (rand() - 0.5) * 0.06
    let val = Number((target * wave).toFixed(2))
    if (i === dipIndex) val = Number((target * 0.9).toFixed(2))
    series.push({ time: `${String(hour).padStart(2, '0')}:00`, value: val })
  }
  const okCount = series.filter(s => s.value >= target).length
  return { series, rate24h: Math.round((okCount / series.length) * 1000) / 10, ecoNow: series[series.length - 1].value }
}

function buildEcoAdvice(res, p, ecoNow) {
  const meet = ecoNow >= p.ecoTarget
  const lines = [
    `当前下泄 ${ecoNow} m³/s，${meet ? '满足' : '低于'}生态流量目标 ${p.ecoTarget} m³/s，年度生态流量保证率 ${p.ecoGuarantee}%。`,
    p.maturity === 'advanced'
      ? '维持生态基流并按下游生态需求于清晨实施脉冲式生态补水，统筹防洪、供水、发电与生态多目标调度。'
      : '维持生态基流下泄，建议结合下游灌溉与河道生态需求，在 08:00—10:00 实施小流量脉冲补水。',
    '利用生态流量在线监测设施校核下泄流量，逐日记录并纳入年度水量调度台账。',
    p.layering === '未建设'
      ? '建议将分层取水改造纳入下一轮除险加固或老旧水库改造计划，改善下泄水温。'
      : '发挥分层取水设施作用，结合库区水温监测结果优化取水层位。'
  ]
  return lines
}

export function getThreeDams(reservoir) {
  const res = reservoir || mockData.reservoirs[0]
  const p = getProfile(res)
  const over = res.waterLevel > res.floodLimitLevel
  const exceed = Number((res.waterLevel - res.floodLimitLevel).toFixed(2))
  const gap = Number((res.floodLimitLevel - res.waterLevel).toFixed(2))
  const activeWarnings = mockData.warnings.filter(w => w.stationCode === res.reservoirCode).length
  const eco = buildEcoSeries(res, p)

  /* ---------- 安全大坝 ---------- */
  const safetyTasks = [
    {
      key: 's-plan', title: '科学规划建设', status: 'done', progress: p.builtYear < 1990 ? 88 : 94,
      requirement: '强化规划、勘察设计、建设和运行全过程安全管控，水文监测设施与主体工程同步设计、同步建设、同步验收。',
      current: `${p.builtYear} 年建成投运，坝型为${p.damType}，工程等别与建筑物级别按现行标准复核；水文监测设施与主体工程同步设计、同步验收；${p.reinforced}。`,
      measure: '持续执行工程质量终身责任制，运行期重大改造同步完善安全监测设施。'
    },
    {
      key: 's-duty', title: '压实管理责任', status: 'done', progress: 98,
      requirement: '全面落实以地方政府行政首长负责制为核心的大坝安全责任制，落实管护主体、人员、经费，明确"三个责任人"。',
      current: `政府责任人：${p.dutyGov}；主管部门责任人：${p.dutyDept}；管理单位责任人：${p.dutyUnit}；巡查责任人：${p.dutyPatrol}，均已公示。管护主体为${p.manager}，落实管护人员 ${p.staff} 人。`,
      measure: '汛前更新责任人名单并公示，每年组织责任人履职培训不少于 1 次。'
    },
    {
      key: 's-daily', title: '强化日常管理', status: 'done', progress: Math.round(Math.min(99, p.onlineRate)),
      requirement: '强化巡视检查和安全监测，规范建筑物运行维护，加强白蚁等害堤动物防治，落实安全生产风险管控"六项机制"。',
      current: `开展${p.patrol}巡视检查；安全监测 ${p.sensorCount} 个测点在线率 ${p.onlineRate}%；${p.whiteAnt}；每年开展 ${p.checkups} 次安全体检，设施完好率 ${p.facilityRate}%。`,
      measure: '对低电压、信号弱测点建立台账限期整改，汛期加密渗流、变形人工比测。'
    },
    {
      key: 's-hazard', title: '整治病险隐患', status: p.safetyClass === '一类坝' ? 'done' : 'progress', progress: p.safetyClass === '一类坝' ? 96 : 88,
      requirement: '常态化开展安全隐患排查，严格大坝安全鉴定制度，综合运用除险加固、降等与报废等措施消除病险隐患。',
      current: `最近一次安全鉴定为${p.safetyClass}（${p.safetyValid}）；${p.reinforced}；本年度排查隐患 ${p.hazards} 项，整改完成 ${p.hazardsFixed} 项。`,
      measure: p.safetyClass === '一类坝'
        ? '保持常态化隐患排查，发现隐患及时处置并动态更新台账。'
        : '汛后开展除险加固后评价与专项安全鉴定，持续跟踪病险指标。'
    },
    {
      key: 's-flood', title: '保障度汛安全', status: over ? 'progress' : 'done', progress: over ? 78 : 96,
      requirement: '强化汛前检查、预案演练与汛期巡查值守，严格汛限水位管理，完善泄洪预警和险情通报机制，主汛期逐日自动报汛。',
      current: over
        ? `当前库水位 ${res.waterLevel.toFixed(2)} m，超汛限 ${exceed} m，已按调度指令控泄（下泄 ${res.outflow} m³/s），巡查加密至每日 4 次，泄洪预警已向下游发布。`
        : `当前库水位 ${res.waterLevel.toFixed(2)} m，低于汛限 ${gap} m；汛前检查完成，年度演练 ${p.drills} 次，主汛期逐日自动报汛。`,
      measure: over
        ? '严格执行调度指令，加快降低库水位至汛限以下，泄洪期间加密大坝渗流、变形及消能工巡查。'
        : '严格执行汛限水位管理与调度指令，泄洪前 2 小时发布下游预警。'
    },
    {
      key: 's-resilience', title: '提升安全韧性', status: 'progress', progress: p.maturity === 'advanced' ? 85 : 76,
      requirement: '提升应对超标准洪水、强烈地震等极端工况能力，复核设计标准与泄洪能力，落实超标准洪水防漫溃措施与"三断"应急保障。',
      current: `已复核设计洪水与泄洪能力，编制超标准洪水防漫溃及地震应急预案；配备柴油发电机 ${p.generators} 台、卫星电话 ${p.satPhones} 部；应急放空能力：${p.drawdown}。`,
      measure: '开展超标准洪水与"断路、断网、断电"情景桌面推演，补充移动电源与卫星通信装备。'
    }
  ]

  const indicators = [
    { name: '坝体水平位移', value: p.disp, unit: 'mm', limit: '报警值 5.0 mm', ok: p.disp < 4.5 },
    { name: '坝基渗流量', value: p.seep, unit: 'L/s', limit: `报警值 ${p.seepLimit} L/s`, ok: p.seep < p.seepLimit * 0.85 },
    { name: '扬压力系数', value: p.uplift, unit: '', limit: '设计限值 0.25', ok: p.uplift < 0.22 },
    { name: '近坝岸坡位移', value: p.slopeDisp, unit: 'mm', limit: '报警值 10.0 mm', ok: p.slopeDisp < 8 }
  ]

  const safetyCheckItems = [
    ...indicators.map(it => ({
      name: it.name,
      level: it.ok ? 'ok' : 'warn',
      note: it.ok ? `${it.value}${it.unit}，处于正常范围` : `${it.value}${it.unit}，接近或超过 ${it.limit}，需关注`
    })),
    {
      name: '汛限水位管理',
      level: over ? 'warn' : 'ok',
      note: over ? `库水位 ${res.waterLevel.toFixed(2)} m，超汛限 ${exceed} m，控泄中` : `库水位 ${res.waterLevel.toFixed(2)} m，低于汛限 ${gap} m`
    },
    {
      name: '安全鉴定与责任制',
      level: 'ok',
      note: `${p.safetyClass}，鉴定在有效期内；"三个责任人"已公示`
    }
  ]
  const safetyCheckScore = Math.max(60, p.healthIndex - (over ? 4 : 0) - (p.safetyClass === '一类坝' ? 0 : 3))
  const safetyCheckConclusion = over
    ? '大坝总体安全，但库水位超汛限运行，渗流与扬压力指标偏高，需按调度指令控泄并加密监测。'
    : p.safetyClass === '一类坝'
      ? '大坝安全状态良好，各项监测指标正常，继续保持常态化管护。'
      : '大坝基本安全，鉴定为二类坝，建议结合除险加固后评价持续跟踪病险指标。'

  /* ---------- 生态大坝 ---------- */
  const ecoRetrofitDone = p.layering !== '未建设' && !p.fishway.includes('规划')
  const ecoTasks = [
    {
      key: 'e-plan', title: '强化规划建设生态约束', status: 'done', progress: p.builtYear < 1990 ? 82 : 90,
      requirement: '将生态保护作为工程规划建设重要考量，开展生态环境要素本底调查，合理布设生态流量泄放、分层取水、过鱼、水生态监测设施。',
      current: `${p.builtYear} 年建成，已开展库区生态环境本底调查；生态流量泄放设施：${p.ecoFacility}；分层取水：${p.layering}；过鱼设施：${p.fishway}。`,
      measure: '新建及改扩建项目同步开展生态影响论证，落实生态保护措施与投资。'
    },
    {
      key: 'e-retrofit', title: '推进已建水库大坝生态化改造', status: ecoRetrofitDone ? 'done' : 'progress', progress: ecoRetrofitDone ? 95 : 80,
      requirement: '结合改扩建、老旧水库改造、除险加固等按需开展生态化改造，保障生态流量下泄，必要时增设生态流量泄放设施。',
      current: `生态流量泄放设施：${p.ecoFacility}；${p.retrofitNote}；分层取水：${p.layering}；过鱼设施：${p.fishway}。`,
      measure: ecoRetrofitDone
        ? '定期评估生态设施运行效果，将改造设施纳入年度维修养护计划。'
        : '将生态流量泄放设施完善、分层取水与过鱼设施改造纳入下一轮改造计划，分年度实施。'
    },
    {
      key: 'e-dispatch', title: '科学实施水库生态调度', status: 'done', progress: p.maturity === 'basic' ? 88 : 94,
      requirement: '将生态用水调度纳入调度规程和年度水量调度计划，保障下游生态用水，适度营造脉冲涨落过程。',
      current: `生态流量目标 ${p.ecoTarget} m³/s，当前下泄 ${eco.ecoNow} m³/s，年度生态流量保证率 ${p.ecoGuarantee}%，调度模式：${p.ecoMode}；生态用水条款已纳入调度规程。`,
      measure: '结合下游生态需求与来水预报滚动优化生态调度方案，做好生态补水记录。'
    },
    {
      key: 'e-protect', title: '加强水库水生态保护', status: 'done', progress: 92,
      requirement: '严格水域岸线空间管控，落实清漂管理责任，管控消落区利用，加强水质监测预警与富营养化风险防控。',
      current: `水质 ${p.waterQuality}（${p.trophic}）；本年度清漂 ${p.cleanTimes} 次、打捞漂浮物 ${p.cleanTons} t；水域岸线"四乱"问题 ${p.sihu} 处；消落区利用实行负面清单管理。`,
      measure: '汛期加密水质与富营养化监测，落实常态化清漂与岸线巡查责任。'
    },
    {
      key: 'e-value', title: '发挥水库生态效益', status: 'progress', progress: p.maturity === 'advanced' ? 85 : 76,
      requirement: '探索水生态产品价值实现与水库碳汇功能评估，加强水库生态效益科普宣传。',
      current: p.ecoValue,
      measure: '推进水生态产品价值核算与碳汇本底调查，拓展生态研学与科普宣传场景。'
    }
  ]

  /* ---------- 智能大坝 ---------- */
  const smartBuildProgress = p.maturity === 'advanced' ? 92 : p.maturity === 'standard' ? 84 : 72
  const smartDiagProgress = p.maturity === 'advanced' ? 92 : p.maturity === 'standard' ? 82 : 72
  const smartDecisionProgress = p.maturity === 'advanced' ? 92 : p.maturity === 'standard' ? 80 : 70
  const smartMaintainProgress = p.maturity === 'advanced' ? 90 : p.maturity === 'standard' ? 82 : 74

  const smartTasks = [
    {
      key: 'i-build', title: '推进智能设计与建造', status: 'done', progress: smartBuildProgress,
      requirement: '推进 BIM、GIS、CAE 融合应用与智能温控、智能浇筑、智能碾压等施工技术，工程数智资产与实体同步交付。',
      current: p.builtNote,
      measure: '持续完善 BIM 轻量化模型与竣工数字档案，推动数智资产在运行期动态更新。'
    },
    {
      key: 'i-perception', title: '完善透彻感知体系', status: p.onlineRate >= 98 ? 'done' : 'progress', progress: Math.round(p.onlineRate),
      requirement: '推进"三道防线"与安全监测提档升级，运用卫星遥感、北斗、无人机、机器人、机器视觉等构建"天空地水工"一体化监测感知系统。',
      current: `接入监测感知设备 ${p.sensorCount} 台（套），在线率 ${p.onlineRate}%；配备无人机 ${p.drones} 架、智能视频 ${p.cameras} 路、北斗终端 ${p.beidou} 台。`,
      measure: '对关键部位监测设施适当冗余设置，提升极端天气下感知设备在线率。'
    },
    {
      key: 'i-diagnosis', title: '完善智能诊断体系', status: p.maturity === 'advanced' ? 'done' : 'progress', progress: smartDiagProgress,
      requirement: '推进全要素信息自动汇集与多源数据融合，运用数据、机理双驱动模型开展安全智能诊断，建立自适应预测模型。',
      current: `已上线渗流、变形、岸坡稳定 3 类诊断模型，坝体健康指数 ${p.healthIndex} 分，诊断结论：${p.diagConclusion}。`,
      measure: '持续用实测数据校验并迭代优化专业模型，完善分级监控预警指标与阈值。'
    },
    {
      key: 'i-decision', title: '强化智能决策支持', status: p.maturity === 'advanced' ? 'done' : 'progress', progress: smartDecisionProgress,
      requirement: '统筹共建专业知识库，推进监测预警、洪水预演、调度优化等智能体协同应用，强化"四预"，构建多目标调度模型。',
      current: `洪水预报预见期 ${p.forecastHours} h、精度 ${p.accuracy}%；${p.twinLevel === 'advanced' ? '数字孪生平台支持正向预演与逆向推演' : '已具备预报预警与预案联动能力'}；预案 ${p.planVersion}。`,
      measure: '深化防洪、供水、灌溉、发电、生态多目标调度模型应用，提升决策前瞻性。'
    },
    {
      key: 'i-maintain', title: '推进智能运行维护', status: p.maturity === 'advanced' ? 'done' : 'progress', progress: smartMaintainProgress,
      requirement: '融合无人机、巡检机器人、视频监控、智能移动终端，实现隐患和违规行为自动识别、分级预警，探索无人化运维。',
      current: `AI 视频识别 ${p.aiEvents} 类场景；无人机自动巡检频次：${p.droneFreq}；本年度自动识别隐患 ${p.aiFindings} 处，整改率 ${p.aiFixRate}%。`,
      measure: '拓展 AI 识别场景至坝坡、溢洪道、库区岸线等重点部位，探索自主巡检与无人化运维。'
    }
  ]

  const perception = [
    { key: 'space', name: '卫星遥感', tag: '天', detail: `光学/SAR 影像 1 景/月 · 变化图斑 ${p.satPatches} 处`, rate: 100 },
    { key: 'air', name: '无人机', tag: '空', detail: `${p.drones} 架 · 自动机场 ${p.drones > 1 ? 1 : 0} 座 · ${p.droneFreq}`, rate: 98 },
    {
      key: 'ground', name: '地面传感', tag: '地',
      detail: `雨水情/视频/工情 ${p.sensorCount} 台（套） · 在线 ${Math.round(p.sensorCount * p.onlineRate / 100)} 台`,
      rate: p.onlineRate
    },
    { key: 'water', name: '水下探测', tag: '水', detail: `无人船 1 艘 · 水下地形/淤积探测 ${p.underwaterFreq}`, rate: 96 },
    {
      key: 'works', name: '工程监测', tag: '工',
      detail: `渗压计 ${p.piezometers} 支 · 位移测点 ${p.dispPoints} 个 · 测缝计 ${p.crackMeters} 支`,
      rate: Math.min(99.6, Number((p.onlineRate + 0.6).toFixed(1)))
    }
  ]

  const diagnosisModels = [
    {
      name: '渗流稳定诊断', model: '数据+机理双驱动 · 渗流场反演',
      level: p.seep < p.seepLimit * 0.85 ? 'ok' : 'warn',
      result: p.seep < p.seepLimit * 0.85 ? '正常' : '需关注',
      note: `渗流量 ${p.seep} L/s（限值 ${p.seepLimit} L/s），扬压力系数 ${p.uplift}`
    },
    {
      name: '变形趋势预测', model: 'LSTM 自适应预测模型',
      level: p.disp < 4.5 ? 'ok' : 'warn',
      result: p.disp < 4.5 ? '正常' : '需关注',
      note: `当前位移 ${p.disp} mm，未来 7 天预测 ${(p.disp + 0.3).toFixed(1)} mm（报警值 5.0 mm）`
    },
    {
      name: '近坝岸坡稳定', model: '极限平衡 + 降雨耦合',
      level: p.slopeDisp < 8 ? 'ok' : 'warn',
      result: p.slopeDisp < 8 ? '正常' : '需关注',
      note: `岸坡位移 ${p.slopeDisp} mm，稳定安全系数 ${p.slopeFactor}`
    }
  ]

  const decisionTiles = [
    { key: 'forecast', label: '预报', value: `${p.forecastHours} h`, desc: `预见期 · 精度 ${p.accuracy}%` },
    { key: 'warn', label: '预警', value: `${activeWarnings} 条`, desc: '生效预警 · 多渠道叫应' },
    {
      key: 'rehearsal', label: '预演', value: `${p.twinLevel === 'advanced' ? 3 : p.twinLevel === 'standard' ? 2 : 1} 套`,
      desc: `预演方案 · ${p.twinLabel.replace(/（.*$/, '')}`
    },
    { key: 'plan', label: '预案', value: p.planVersion, desc: `调度规程与应急预案 · 年度演练 ${p.drills} 次` }
  ]

  const patrolRecords = over
    ? [
      { time: '今日 08:40', type: '无人机巡检', content: '坝顶、上下游坝坡、溢洪道全景巡检 1 架次（14 分钟）', result: '关注' },
      { time: '今日 07:15', type: 'AI视频识别', content: '溢洪道泄洪及下游消能区 12 路视频识别，泄洪状态正常', result: '正常' }
    ]
    : [
      { time: '今日 08:40', type: '无人机巡检', content: '坝顶、上下游坝坡、溢洪道全景巡检 1 架次（14 分钟）', result: '正常' },
      { time: '今日 07:15', type: 'AI视频识别', content: '库区岸线及管理范围违规行为识别 24 路', result: '正常' }
    ]

  const safetyProgress = avg(safetyTasks.map(t => t.progress))
  const ecoProgress = avg(ecoTasks.map(t => t.progress))
  const smartProgress = avg(smartTasks.map(t => t.progress))

  return {
    policy: POLICY.dams,
    safety: {
      key: 'safety', label: '安全大坝', motto: '体系完善 · 本质安全 · 韧性可靠', color: '#DC2626',
      progress: safetyProgress, tasks: safetyTasks, indicators,
      check: { score: safetyCheckScore, items: safetyCheckItems, conclusion: safetyCheckConclusion },
      safetyClass: p.safetyClass,
      onlineRate: p.onlineRate,
      whiteAnt: p.whiteAnt,
      patrol: p.patrol,
      duties: [
        { role: '政府责任人', name: p.dutyGov },
        { role: '主管部门责任人', name: p.dutyDept },
        { role: '管理单位责任人', name: p.dutyUnit },
        { role: '巡查责任人', name: p.dutyPatrol }
      ]
    },
    eco: {
      key: 'eco', label: '生态大坝', motto: '环境友好 · 生态健康 · 和谐共生', color: '#10B981',
      progress: ecoProgress, tasks: ecoTasks,
      target: p.ecoTarget, ecoNow: eco.ecoNow, rate24h: eco.rate24h,
      guarantee: p.ecoGuarantee, mode: p.ecoMode, series: eco.series,
      waterQuality: p.waterQuality, trophic: p.trophic,
      cleanTimes: p.cleanTimes, cleanTons: p.cleanTons, sihu: p.sihu,
      layering: p.layering, fishway: p.fishway, ecoFacility: p.ecoFacility,
      advice: buildEcoAdvice(res, p, eco.ecoNow)
    },
    smart: {
      key: 'smart', label: '智能大坝', motto: '透彻感知 · 前瞻决策 · 高效运管', color: '#2563EB',
      progress: smartProgress, tasks: smartTasks,
      perception, diagnosisModels, healthIndex: p.healthIndex,
      diagConclusion: p.diagConclusion, decisionTiles,
      aiEvents: p.aiEvents, droneFreq: p.droneFreq, aiFindings: p.aiFindings, aiFixRate: p.aiFixRate,
      records: patrolRecords
    }
  }
}
