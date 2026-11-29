import { reactive } from 'vue'

/**
 * 演示模拟数据中心：所有水雨情、水库、预警、视频及预案均为前端演示数据，
 * 严禁作为真实防汛指挥依据。正式部署时通过 waterApiService 切换真实接口。
 */
export const mockData = reactive({
  rainStations: [
    { stcd: '60104820', stationName: '平江长寿雨量站', area: '岳阳市', county: '平江县', basin: '湘江流域', longitude: 113.88, latitude: 28.72, rain1h: 46.5, rain3h: 98.0, rain6h: 148.5, rain24h: 214.0, rain72h: 268.5, updateTime: '18:25', status: '暴雨红色' },
    { stcd: '60105110', stationName: '浏阳大围山站', area: '长沙市', county: '浏阳市', basin: '湘江流域', longitude: 114.12, latitude: 28.42, rain1h: 34.0, rain3h: 76.5, rain6h: 112.0, rain24h: 165.5, rain72h: 198.0, updateTime: '18:25', status: '暴雨橙色' },
    { stcd: '60201940', stationName: '安化柘溪库区站', area: '益阳市', county: '安化县', basin: '资水流域', longitude: 111.22, latitude: 28.36, rain1h: 28.5, rain3h: 62.0, rain6h: 89.5, rain24h: 128.0, rain72h: 156.0, updateTime: '18:20', status: '暴雨黄色' },
    { stcd: '60302810', stationName: '溆浦北斗溪站', area: '怀化市', county: '溆浦县', basin: '沅江流域', longitude: 110.68, latitude: 27.85, rain1h: 19.5, rain3h: 44.0, rain6h: 68.0, rain24h: 94.5, rain72h: 121.0, updateTime: '18:25', status: '雨量蓝色' },
    { stcd: '60401190', stationName: '桑植八大公山站', area: '张家界市', county: '桑植县', basin: '澧水流域', longitude: 110.08, latitude: 29.68, rain1h: 22.0, rain3h: 51.5, rain6h: 74.0, rain24h: 108.5, rain72h: 142.0, updateTime: '18:20', status: '暴雨黄色' },
    { stcd: '60103320', stationName: '湘潭涓水射埠站', area: '湘潭市', county: '湘潭县', basin: '湘江流域', longitude: 112.76, latitude: 27.68, rain1h: 14.0, rain3h: 32.5, rain6h: 49.0, rain24h: 72.5, rain72h: 88.0, updateTime: '18:25', status: '正常' },
    { stcd: '60102180', stationName: '衡山萱洲监测站', area: '衡阳市', county: '衡山县', basin: '湘江流域', longitude: 112.88, latitude: 27.18, rain1h: 8.5, rain3h: 19.0, rain6h: 28.5, rain24h: 44.0, rain72h: 59.5, updateTime: '18:25', status: '正常' },
    { stcd: '60203150', stationName: '新化洋溪雨量站', area: '娄底市', county: '新化县', basin: '资水流域', longitude: 111.35, latitude: 27.62, rain1h: 11.0, rain3h: 24.5, rain6h: 36.0, rain24h: 53.0, rain72h: 68.0, updateTime: '18:20', status: '正常' },
    { stcd: '60304410', stationName: '沅陵五强溪站', area: '怀化市', county: '沅陵县', basin: '沅江流域', longitude: 110.92, latitude: 28.76, rain1h: 16.5, rain3h: 38.0, rain6h: 55.5, rain24h: 81.0, rain72h: 103.5, updateTime: '18:25', status: '正常' },
    { stcd: '60101090', stationName: '永州零陵双牌站', area: '永州市', county: '零陵区', basin: '湘江流域', longitude: 111.65, latitude: 26.18, rain1h: 4.5, rain3h: 11.0, rain6h: 18.5, rain24h: 31.0, rain72h: 42.0, updateTime: '18:20', status: '正常' }
  ],

  waterStations: [
    { stcd: '60104800', stationName: '平江水文站', riverName: '汨罗江', area: '岳阳市', basin: '湘江流域', longitude: 113.58, latitude: 28.70, waterLevel: 71.86, warningLevel: 70.50, guaranteeLevel: 73.00, flow: 2480, changeRate: '+0.38m/h', trend: '上涨', exceedVal: 1.36, exceedHours: '4.5h', updateTime: '18:25', status: '超警' },
    { stcd: '60105100', stationName: '朗梨水文站', riverName: '浏阳河', area: '长沙市', basin: '湘江流域', longitude: 113.08, latitude: 28.18, waterLevel: 36.42, warningLevel: 36.00, guaranteeLevel: 38.50, flow: 1960, changeRate: '+0.24m/h', trend: '上涨', exceedVal: 0.42, exceedHours: '2.0h', updateTime: '18:25', status: '超警' },
    { stcd: '60103200', stationName: '长沙水文站', riverName: '湘江干流', area: '长沙市', basin: '湘江流域', longitude: 112.96, latitude: 28.21, waterLevel: 35.68, warningLevel: 36.00, guaranteeLevel: 38.37, flow: 14200, changeRate: '+0.15m/h', trend: '上涨', exceedVal: 0, exceedHours: '-', updateTime: '18:25', status: '接近警戒' },
    { stcd: '60202100', stationName: '桃江水文站', riverName: '资水干流', area: '益阳市', basin: '资水流域', longitude: 112.14, latitude: 28.52, waterLevel: 38.75, warningLevel: 39.20, guaranteeLevel: 41.50, flow: 5640, changeRate: '+0.09m/h', trend: '上涨', exceedVal: 0, exceedHours: '-', updateTime: '18:20', status: '接近警戒' },
    { stcd: '60303100', stationName: '桃源水文站', riverName: '沅江干流', area: '常德市', basin: '沅江流域', longitude: 111.48, latitude: 28.90, waterLevel: 40.12, warningLevel: 42.50, guaranteeLevel: 45.00, flow: 9850, changeRate: '-0.04m/h', trend: '回落', exceedVal: 0, exceedHours: '-', updateTime: '18:20', status: '正常' },
    { stcd: '60402100', stationName: '石门水文站', riverName: '澧水干流', area: '常德市', basin: '澧水流域', longitude: 111.38, latitude: 29.58, waterLevel: 56.40, warningLevel: 58.50, guaranteeLevel: 61.00, flow: 3120, changeRate: '0.00m/h', trend: '平稳', exceedVal: 0, exceedHours: '-', updateTime: '18:25', status: '正常' }
  ],

  reservoirs: [
    { reservoirCode: 'RES001', reservoirName: '黄金洞水库', area: '岳阳市', basin: '湘江流域', longitude: 113.95, latitude: 28.65, waterLevel: 162.85, floodLimitLevel: 162.00, normalLevel: 165.00, storage: 1.48, inflow: 685, outflow: 420, updateTime: '18:25', status: '超汛限' },
    { reservoirCode: 'RES002', reservoirName: '株树桥水库', area: '长沙市', basin: '湘江流域', longitude: 113.82, latitude: 28.32, waterLevel: 162.45, floodLimitLevel: 162.80, normalLevel: 166.00, storage: 2.34, inflow: 410, outflow: 280, updateTime: '18:25', status: '接近汛限' },
    { reservoirCode: 'RES003', reservoirName: '柘溪水库', area: '益阳市', basin: '资水流域', longitude: 111.12, latitude: 28.32, waterLevel: 164.20, floodLimitLevel: 165.00, normalLevel: 169.50, storage: 26.80, inflow: 2890, outflow: 2150, updateTime: '18:20', status: '正常蓄水' },
    { reservoirCode: 'RES004', reservoirName: '五强溪水库', area: '怀化市', basin: '沅江流域', longitude: 110.94, latitude: 28.78, waterLevel: 103.60, floodLimitLevel: 104.50, normalLevel: 108.00, storage: 31.20, inflow: 5420, outflow: 4980, updateTime: '18:25', status: '正常蓄水' },
    { reservoirCode: 'RES005', reservoirName: '江垭水库', area: '张家界市', basin: '澧水流域', longitude: 110.42, latitude: 29.52, waterLevel: 226.80, floodLimitLevel: 228.00, normalLevel: 236.00, storage: 11.45, inflow: 1180, outflow: 920, updateTime: '18:20', status: '正常蓄水' }
  ],

  gates: [
    { gateCode: 'GT001', gateName: '湘江长沙综合枢纽泄水闸', area: '长沙市', basin: '湘江流域', longitude: 112.91, latitude: 28.35, openHoles: '28 / 36 孔全开', gateOpening: '6.50 m', upstreamLevel: 35.82, downstreamLevel: 35.45, discharge: 14500, updateTime: '18:25', status: '大流量泄洪' },
    { gateCode: 'GT002', gateName: '汨罗江新市拦河闸', area: '岳阳市', basin: '湘江流域', longitude: 113.25, latitude: 28.78, openHoles: '12 / 12 孔全开', gateOpening: '5.20 m', upstreamLevel: 32.15, downstreamLevel: 31.90, discharge: 2610, updateTime: '18:20', status: '全开敞泄' }
  ],

  warnings: [
    {
      warningId: 'WRN-20261128-01',
      warningType: '河道水位预警',
      warningLevel: '红色',
      area: '岳阳市平江县',
      basin: '湘江流域',
      title: '汨罗江平江站洪水红色预警',
      stationCode: '60104800',
      stationName: '平江水文站',
      targetObj: '汨罗江干流（平江县城段）',
      currentValue: '71.86 m',
      threshold: '70.50 m (警戒) / 73.00 m (保证)',
      warningTime: '2026-11-28 17:40',
      publisher: '省水文水资源勘测中心',
      warningStatus: '生效中 · 待值班签收',
      ackStatus: false,
      reason: '受上游长寿、加义镇持续强降雨影响，汨罗江干流平江站水位快速上涨，已超警戒水位 1.36m，预计未来 3 小时仍将上涨 0.6~0.9m。',
      videoId: 'VID001',
      planId: 'PLN003'
    },
    {
      warningId: 'WRN-20261128-02',
      warningType: '暴雨预警',
      warningLevel: '红色',
      area: '岳阳市平江县',
      basin: '湘江流域',
      title: '平江县长寿镇暴雨红色预警',
      stationCode: '60104820',
      stationName: '平江长寿雨量站',
      targetObj: '长寿镇及周边中小流域',
      currentValue: '148.5 mm (6h)',
      threshold: '100.0 mm (6h红色阈值)',
      warningTime: '2026-11-28 17:15',
      publisher: '市防汛抗旱指挥部',
      warningStatus: '生效中 · 已签收',
      ackStatus: true,
      reason: '近 6 小时累计降雨达 148.5mm，且强降水回波持续滞留，极易引发山洪与城镇内涝。',
      videoId: 'VID001',
      planId: 'PLN005'
    },
    {
      warningId: 'WRN-20261128-03',
      warningType: '水库超汛限预警',
      warningLevel: '橙色',
      area: '岳阳市平江县',
      basin: '湘江流域',
      title: '黄金洞水库超汛限水位橙色预警',
      stationCode: 'RES001',
      stationName: '黄金洞水库',
      targetObj: '黄金洞水库大坝及下游河道',
      currentValue: '162.85 m',
      threshold: '162.00 m (汛限水位)',
      warningTime: '2026-11-28 16:50',
      publisher: '水库管理处 / 省水文中心',
      warningStatus: '生效中 · 调度泄洪中',
      ackStatus: true,
      reason: '入库洪峰流量达 685 m³/s，库水位超汛限 0.85m，已按调度指令开启溢洪道泄洪。',
      videoId: 'VID002',
      planId: 'PLN002'
    },
    {
      warningId: 'WRN-20261128-04',
      warningType: '洪水预报预警',
      warningLevel: '橙色',
      area: '长沙市浏阳市',
      basin: '湘江流域',
      title: '浏阳河朗梨站超警洪水预报',
      stationCode: '60105100',
      stationName: '朗梨水文站',
      targetObj: '浏阳河下游沿岸堤防',
      currentValue: '36.42 m',
      threshold: '36.00 m (警戒水位)',
      warningTime: '2026-11-28 16:30',
      publisher: '省水文水资源勘测中心',
      warningStatus: '生效中 · 待值班签收',
      ackStatus: false,
      reason: '上游大围山区域暴雨径流汇入，朗梨站已超警戒 0.42m，预计洪峰将于今晚 22:00 前后出现。',
      videoId: 'VID003',
      planId: 'PLN006'
    },
    {
      warningId: 'WRN-20261128-05',
      warningType: '山洪风险预警',
      warningLevel: '黄色',
      area: '益阳市安化县',
      basin: '资水流域',
      title: '安化县南部山区山洪灾害黄色预警',
      stationCode: '60201940',
      stationName: '安化柘溪库区站',
      targetObj: '柘溪镇、东坪镇山洪沟道',
      currentValue: '62.0 mm (3h)',
      threshold: '50.0 mm (3h黄色阈值)',
      warningTime: '2026-11-28 15:45',
      publisher: '县水利局山洪防御平台',
      warningStatus: '密切监视中',
      ackStatus: true,
      reason: '土壤含水量趋于饱和，短时强降雨可能诱发溪沟山洪及切坡建房滑坡风险。',
      videoId: 'VID004',
      planId: 'PLN004'
    },
    {
      warningId: 'WRN-20261128-06',
      warningType: '设备异常预警',
      warningLevel: '蓝色',
      area: '怀化市溆浦县',
      basin: '沅江流域',
      title: '北斗溪遥测终端通信延迟提醒',
      stationCode: '60302810',
      stationName: '溆浦北斗溪站',
      targetObj: 'RTU遥测终端 (主信道)',
      currentValue: '延迟 12 min',
      threshold: '10 min 超时阈值',
      warningTime: '2026-11-28 15:10',
      publisher: '水文自动测报运维中心',
      warningStatus: '已切换北斗短报文备份',
      ackStatus: true,
      reason: '4G 信号受暴雨衰减出现短暂丢包，系统已自动切换至北斗卫星备份信道传输。',
      videoId: 'VID004',
      planId: 'PLN001'
    }
  ],

  videos: [
    { videoId: 'VID001', videoName: '平江水文站水尺及河道断面监控', area: '岳阳市平江县', stationCode: '60104800', targetName: '汨罗江 · 平江水文站', videoStatus: '在线', protocol: 'GB/T 28181 / WebRTC', updateTime: '18:25', sceneType: 'river_flood' },
    { videoId: 'VID002', videoName: '黄金洞水库溢洪道泄洪全景', area: '岳阳市平江县', stationCode: 'RES001', targetName: '黄金洞水库大坝', videoStatus: '在线', protocol: 'GB/T 28181 / RTSP转码', updateTime: '18:25', sceneType: 'reservoir_spill' },
    { videoId: 'VID003', videoName: '浏阳河朗梨水文站水位观测井', area: '长沙市浏阳市', stationCode: '60105100', targetName: '浏阳河 · 朗梨水文站', videoStatus: '在线', protocol: 'WebRTC 低延迟流', updateTime: '18:24', sceneType: 'river_normal' },
    { videoId: 'VID004', videoName: '柘溪水库大坝上游库区监控', area: '益阳市安化县', stationCode: 'RES003', targetName: '柘溪水库枢纽', videoStatus: '在线', protocol: 'GB/T 28181', updateTime: '18:20', sceneType: 'reservoir_spill' },
    { videoId: 'VID005', videoName: '桑植八大公山溪沟山洪监控点', area: '张家界市桑植县', stationCode: '60401190', targetName: '澧水上游溪沟', videoStatus: '离线维护', protocol: 'RTSP (链路重连中)', updateTime: '16:05', sceneType: 'offline' }
  ],

  plans: [
    {
      planId: 'PLN001',
      planName: '省级水文监测与防汛抗旱总体应急预案',
      planType: '防汛总体预案',
      area: '全省四水流域',
      targetProject: '全网水文站网与防汛指挥体系',
      version: 'V2026.1 修订版',
      updateTime: '2026-04-15',
      condition: '当流域出现大范围强降雨，或两处以上主要控制站发生超警洪水时启动。',
      riskLevel: 'I级 / II级响应',
      orgDuty: '省防指统一指挥；水文中心负责滚动预报与加密测报；水库管理单位执行联合调度。',
      steps: ['监测预警触发与汛情会商', '启动对应等级应急响应与加密测报（15分钟/次）', '发布洪水预警与危险区人员转移指令', '工程巡查抢险与水库拦洪削峰调度', '汛情平稳后评估与响应解除'],
      measures: '1. 加密水文测验频次，派出应急监测队赴超警断面驻守；2. 对超汛限水库下达错峰调度令；3. 联动基层防汛责任人落实“叫应”机制。',
      contacts: '省防汛值班室：0731-85483110 | 水文预报科：0731-85483205',
      materials: '冲锋舟 24 艘、编织袋 50 万条、移动排涝泵车 18 台、卫星电话 60 部'
    },
    {
      planId: 'PLN002',
      planName: '黄金洞水库超汛限水位应急调度预案',
      planType: '水库超汛限处置预案',
      area: '岳阳市平江县',
      targetProject: '黄金洞水库（大型水库）',
      version: 'V2026.2',
      updateTime: '2026-05-02',
      condition: '库水位超过汛期限制水位 162.00m 且入库流量大于 500 m³/s 时启动。',
      riskLevel: '橙色 / 红色响应',
      orgDuty: '水库管理处执行泄洪操作；市防指协调下游沿河乡镇人员避险。',
      steps: ['库水位突破 162.00m 触发自动报警', '提前 2 小时向下游沿河村镇发布泄洪预警', '按调度规程逐步开启溢洪道闸门控泄', '加强大坝渗压、位移与消能工巡查', '库水位回落至汛限以下转为常态监视'],
      measures: '严格控制下泄流量不超过下游河道安全泄量（850 m³/s），防止人造洪峰叠加。',
      contacts: '黄金洞水库调度室：0730-6228119 | 平江县防办：0730-6223412',
      materials: '柴油发电机 4 台、防汛块石 3000m³、无人机巡坝组 2 支'
    },
    {
      planId: 'PLN003',
      planName: '汨罗江干流超警洪水应急处置预案',
      planType: '超警应急处置预案',
      area: '岳阳市平江县-汨罗市',
      targetProject: '汨罗江干流堤防及沿河城镇',
      version: 'V2026.1',
      updateTime: '2026-04-20',
      condition: '平江水文站水位达到或超过警戒水位 70.50m 时启动。',
      riskLevel: '红色响应',
      orgDuty: '沿河乡镇落实堤段责任制，每公里安排不少于 10 人拉网式巡堤查险。',
      steps: ['平江站超警 70.50m 立即启动堤防巡查', '封闭沿河低洼亲水平台与涉水桥梁', '低洼区群众按预定路线转移至安置点', '抢险队伍前置备勤，严防管涌散浸险情'],
      measures: '重点盯防穿堤建筑物、险工险段及历史决口段，发现散浸、管涌立即上报并抢护。',
      contacts: '平江县防汛指挥部：0730-6223412',
      materials: '砂石料 5000 吨、彩条布 2 万㎡、救生衣 1200 件'
    },
    {
      planId: 'PLN004',
      planName: '山丘区中小河流与山洪灾害防御预案',
      planType: '山洪灾害预案',
      area: '安化县 / 溆浦县 / 桑植县',
      targetProject: '山洪灾害重点防治区村落',
      version: 'V2026.1',
      updateTime: '2026-04-10',
      condition: '3小时降雨量超 50mm 或收到山洪黄色及以上预警时启动。',
      riskLevel: '黄色 / 橙色响应',
      orgDuty: '县乡村三级包保责任人入户排查，严格执行“四个一律”转移原则。',
      steps: ['监测站触发准备转移/立即转移阈值', '村级铜锣、手摇报警器与广播同步预警', '老弱病残孕等特殊群体一对一协助转移', '安置点清点人数并实行封闭管理严防擅自返回'],
      measures: '一旦出现泥石流前兆或溪水骤浑骤减，无需等待指令立即组织全员避险。',
      contacts: '山洪防御值班专线：0731-85483300',
      materials: '手摇报警器 320 台、应急照明灯、卫星便携站'
    },
    {
      planId: 'PLN005',
      planName: '强降雨与城市内涝应急联动预案',
      planType: '暴雨应急预案',
      area: '长沙市 / 岳阳市城区',
      targetProject: '城区易涝点、下穿立交及排涝泵站',
      version: 'V2026.1',
      updateTime: '2026-05-10',
      condition: '1小时降雨量超 30mm 或发布暴雨橙色/红色预警。',
      riskLevel: '红色响应',
      orgDuty: '水利排涝泵站满负荷抽排，交警对深水下穿通道实施交通管制。',
      steps: ['暴雨预警发布后排涝泵站预降内河水位', '移动泵车提前布防立交桥低洼点', '积水超 25cm 立即封控路段', '雨停后持续抽排并清淤消杀'],
      measures: '河湖联排联调，确保外河高水位顶托条件下排涝泵站安全运行。',
      contacts: '城区防涝联动中心：0731-88661110',
      materials: '大流量移动排涝车 12 台、防汛挡水板 800 块'
    },
    {
      planId: 'PLN006',
      planName: '浏阳河流域防洪联合调度预案',
      planType: '河道防洪预案',
      area: '长沙市浏阳市-长沙县',
      targetProject: '浏阳河干流及株树桥水库群',
      version: 'V2026.1',
      updateTime: '2026-04-28',
      condition: '朗梨水文站水位超 36.00m 或预报洪峰超警。',
      riskLevel: '橙色响应',
      orgDuty: '上游水库群拦蓄洪峰，下游堤防加强防守。',
      steps: ['株树桥水库减少下泄流量拦蓄上游来水', '朗梨站加密水文测验报汛', '沿河各街道巡查堤防与穿堤涵闸'],
      measures: '科学计算区间洪水演进时间，实现水库削峰与河道错峰精准衔接。',
      contacts: '浏阳河防汛指挥所：0731-83612110',
      materials: '防汛沙袋 8 万条、抢险照明车 6 辆'
    }
  ],

  // 全域细粒度报警状态统计模型（雨情、流域、涨幅、四色等级、电站、枯水、报汛数据质量、终端闸门共 30 项）
  alarmStatusCatalog: [
    {
      groupId: 'GRP_RAIN_BASIN',
      groupName: '一、雨情与流域报警',
      items: [
        { code: 'RAIN_1H', name: '1小时雨量报警', count: 3, level: 'red', delta: '+1', thresholdDesc: '1h降雨量 ≥ 30.0 mm', stations: [
          { stcd: '60104820', name: '平江长寿雨量站', area: '岳阳市', basin: '湘江流域', val: '46.5 mm', limit: '30.0 mm', time: '18:25' },
          { stcd: '60105110', name: '浏阳大围山站', area: '长沙市', basin: '湘江流域', val: '34.0 mm', limit: '30.0 mm', time: '18:25' },
          { stcd: '60201940', name: '安化柘溪库区站', area: '益阳市', basin: '资水流域', val: '31.2 mm', limit: '30.0 mm', time: '18:20' }
        ] },
        { code: 'RAIN_3H', name: '3小时雨量报警', count: 4, level: 'orange', delta: '+2', thresholdDesc: '3h降雨量 ≥ 50.0 mm', stations: [
          { stcd: '60104820', name: '平江长寿雨量站', area: '岳阳市', basin: '湘江流域', val: '98.0 mm', limit: '50.0 mm', time: '18:25' },
          { stcd: '60105110', name: '浏阳大围山站', area: '长沙市', basin: '湘江流域', val: '76.5 mm', limit: '50.0 mm', time: '18:25' },
          { stcd: '60201940', name: '安化柘溪库区站', area: '益阳市', basin: '资水流域', val: '62.0 mm', limit: '50.0 mm', time: '18:20' },
          { stcd: '60401190', name: '桑植八大公山站', area: '张家界市', basin: '澧水流域', val: '51.5 mm', limit: '50.0 mm', time: '18:20' }
        ] },
        { code: 'RAIN_6H', name: '6小时雨量报警', count: 4, level: 'red', delta: '+1', thresholdDesc: '6h降雨量 ≥ 70.0 mm', stations: [
          { stcd: '60104820', name: '平江长寿雨量站', area: '岳阳市', basin: '湘江流域', val: '148.5 mm', limit: '70.0 mm', time: '18:25' },
          { stcd: '60105110', name: '浏阳大围山站', area: '长沙市', basin: '湘江流域', val: '112.0 mm', limit: '70.0 mm', time: '18:25' },
          { stcd: '60201940', name: '安化柘溪库区站', area: '益阳市', basin: '资水流域', val: '89.5 mm', limit: '70.0 mm', time: '18:20' },
          { stcd: '60401190', name: '桑植八大公山站', area: '张家界市', basin: '澧水流域', val: '74.0 mm', limit: '70.0 mm', time: '18:20' }
        ] },
        { code: 'BASIN_ALARM', name: '流域报警', count: 2, level: 'orange', delta: '持平', thresholdDesc: '中小流域面雨量超临界致灾雨量', stations: [
          { stcd: '60104800', name: '汨罗江上游流域单元', area: '岳阳市', basin: '湘江流域', val: '面雨量 118.4 mm', limit: '85.0 mm', time: '18:20' },
          { stcd: '60105100', name: '浏阳河上游流域单元', area: '长沙市', basin: '湘江流域', val: '面雨量 92.6 mm', limit: '80.0 mm', time: '18:15' }
        ] }
      ]
    },
    {
      groupId: 'GRP_WATER_RATE_LEVEL',
      groupName: '二、河道水情涨幅与四色等级报警',
      items: [
        { code: 'WL_Q_RISE_1H', name: '水位/流量1小时涨幅报警', count: 3, level: 'red', delta: '+1', thresholdDesc: '1h水位涨幅 ≥ 0.30m 或流量增幅 ≥ 25%', stations: [
          { stcd: '60104800', name: '平江水文站', area: '岳阳市', basin: '湘江流域', val: '+0.38 m/1h (流量+31%)', limit: '+0.30 m/1h', time: '18:25' },
          { stcd: '60105100', name: '朗梨水文站', area: '长沙市', basin: '湘江流域', val: '+0.32 m/1h', limit: '+0.30 m/1h', time: '18:20' },
          { stcd: 'RES001', name: '黄金洞水库入库断面', area: '岳阳市', basin: '湘江流域', val: '入库流量 +215 m³/s/1h', limit: '+150 m³/s/1h', time: '18:25' }
        ] },
        { code: 'WL_Q_RISE_2H', name: '水位/流量2小时涨幅报警', count: 2, level: 'orange', delta: '持平', thresholdDesc: '2h水位累计涨幅 ≥ 0.55m', stations: [
          { stcd: '60104800', name: '平江水文站', area: '岳阳市', basin: '湘江流域', val: '+0.74 m/2h', limit: '+0.55 m/2h', time: '18:25' },
          { stcd: '60105100', name: '朗梨水文站', area: '长沙市', basin: '湘江流域', val: '+0.58 m/2h', limit: '+0.55 m/2h', time: '18:20' }
        ] },
        { code: 'WL_Q_RISE_3H', name: '水位/流量3小时涨幅报警', count: 2, level: 'orange', delta: '持平', thresholdDesc: '3h水位累计涨幅 ≥ 0.80m', stations: [
          { stcd: '60104800', name: '平江水文站', area: '岳阳市', basin: '湘江流域', val: '+1.08 m/3h', limit: '+0.80 m/3h', time: '18:25' },
          { stcd: '60105100', name: '朗梨水文站', area: '长沙市', basin: '湘江流域', val: '+0.83 m/3h', limit: '+0.80 m/3h', time: '18:20' }
        ] },
        { code: 'OVER_THRESHOLD', name: '超阈值报警', count: 5, level: 'red', delta: '+2', thresholdDesc: '水雨情实测值突破站点设定警戒/汛限阈值', stations: [
          { stcd: '60104800', name: '平江水文站', area: '岳阳市', basin: '湘江流域', val: '71.86 m', limit: '警戒 70.50 m', time: '18:25' },
          { stcd: '60105100', name: '朗梨水文站', area: '长沙市', basin: '湘江流域', val: '36.42 m', limit: '警戒 36.00 m', time: '18:25' },
          { stcd: 'RES001', name: '黄金洞水库', area: '岳阳市', basin: '湘江流域', val: '162.85 m', limit: '汛限 162.00 m', time: '18:25' },
          { stcd: '60104820', name: '平江长寿雨量站', area: '岳阳市', basin: '湘江流域', val: '148.5 mm(6h)', limit: '100.0 mm', time: '18:25' },
          { stcd: '60105110', name: '浏阳大围山站', area: '长沙市', basin: '湘江流域', val: '112.0 mm(6h)', limit: '100.0 mm', time: '18:25' }
        ] },
        { code: 'COLOR_RED', name: '红色报警', count: 2, level: 'red', delta: '+1', thresholdDesc: 'I级红色最高等级预警触发站次', stations: [
          { stcd: '60104800', name: '平江水文站', area: '岳阳市', basin: '湘江流域', val: '洪水红色预警 (71.86m)', limit: '红色标准', time: '17:40' },
          { stcd: '60104820', name: '平江长寿雨量站', area: '岳阳市', basin: '湘江流域', val: '暴雨红色预警 (148.5mm)', limit: '红色标准', time: '17:15' }
        ] },
        { code: 'COLOR_ORANGE', name: '橙色报警', count: 2, level: 'orange', delta: '持平', thresholdDesc: 'II级橙色预警触发站次', stations: [
          { stcd: 'RES001', name: '黄金洞水库', area: '岳阳市', basin: '湘江流域', val: '超汛限橙色预警 (162.85m)', limit: '橙色标准', time: '16:50' },
          { stcd: '60105100', name: '朗梨水文站', area: '长沙市', basin: '湘江流域', val: '洪水橙色预报 (36.42m)', limit: '橙色标准', time: '16:30' }
        ] },
        { code: 'COLOR_YELLOW', name: '黄色报警', count: 1, level: 'yellow', delta: '持平', thresholdDesc: 'III级黄色预警触发站次', stations: [
          { stcd: '60201940', name: '安化柘溪库区站', area: '益阳市', basin: '资水流域', val: '山洪风险黄色预警 (62.0mm)', limit: '黄色标准', time: '15:45' }
        ] },
        { code: 'COLOR_BLUE', name: '蓝色报警', count: 1, level: 'blue', delta: '持平', thresholdDesc: 'IV级蓝色预警提醒站次', stations: [
          { stcd: '60302810', name: '溆浦北斗溪站', area: '怀化市', basin: '沅江流域', val: '通信延迟蓝色提醒 (12min)', limit: '蓝色标准', time: '15:10' }
        ] }
      ]
    },
    {
      groupId: 'GRP_HYDROPOWER',
      groupName: '三、水电站运行报警',
      items: [
        { code: 'PLANT_Q_RISE', name: '电站流量涨幅', count: 2, level: 'orange', delta: '+1', thresholdDesc: '电站下泄/发电流量1h增幅超 200 m³/s', stations: [
          { stcd: 'RES001', name: '黄金洞水库电站', area: '岳阳市', basin: '湘江流域', val: '下泄流量 +240 m³/s/h', limit: '+200 m³/s/h', time: '18:10' },
          { stcd: 'RES003', name: '柘溪水力发电厂', area: '益阳市', basin: '资水流域', val: '出库流量 +310 m³/s/h', limit: '+280 m³/s/h', time: '18:00' }
        ] },
        { code: 'PLANT_Q_DROP', name: '电站流量降幅', count: 1, level: 'yellow', delta: '持平', thresholdDesc: '机组甩负荷或关机导致下泄骤降超 25%', stations: [
          { stcd: 'RES004', name: '五强溪水电厂', area: '怀化市', basin: '沅江流域', val: '下泄骤降 -480 m³/s (-26%)', limit: '-25%', time: '16:40' }
        ] },
        { code: 'PLANT_WL_OVER', name: '电站水位超限', count: 1, level: 'red', delta: '持平', thresholdDesc: '电站前池/坝上水位超防洪限制水位', stations: [
          { stcd: 'RES001', name: '黄金洞水库电站', area: '岳阳市', basin: '湘江流域', val: '坝上水位 162.85 m', limit: '汛限 162.00 m', time: '18:25' }
        ] },
        { code: 'PLANT_Q_OVER', name: '电站流量超限报警', count: 1, level: 'orange', delta: '+1', thresholdDesc: '电站总下泄流量超下游河道安全泄量指标', stations: [
          { stcd: 'RES003', name: '柘溪水力发电厂', area: '益阳市', basin: '资水流域', val: '总下泄 2150 m³/s', limit: '控制泄量 2000 m³/s', time: '18:20' }
        ] }
      ]
    },
    {
      groupId: 'GRP_LOW_WATER',
      groupName: '四、枯水与旱情预警',
      items: [
        { code: 'DROUGHT_SLIGHT', name: '枯水偏枯', count: 1, level: 'blue', delta: '持平', thresholdDesc: '河道水位低于多年同期均值 15%~25%', stations: [
          { stcd: '60101090', name: '永州零陵双牌站', area: '永州市', basin: '湘江流域', val: '水位偏低 18.2%', limit: '偏枯线 15%', time: '08:00' }
        ] },
        { code: 'DROUGHT_YELLOW', name: '枯水黄色预警', count: 0, level: 'zero', delta: '0', thresholdDesc: '河道流量低于最小生态下泄流量黄色指标', stations: [] },
        { code: 'DROUGHT_ORANGE', name: '枯水橙色预警', count: 0, level: 'zero', delta: '0', thresholdDesc: '严重枯水影响城乡供水保障橙色指标', stations: [] },
        { code: 'DROUGHT_RED', name: '枯水红色预警', count: 0, level: 'zero', delta: '0', thresholdDesc: '特大枯水红色应急供水指标', stations: [] }
      ]
    },
    {
      groupId: 'GRP_REPORT_QUALITY',
      groupName: '五、报汛传输与数据质量报警',
      items: [
        { code: 'MISS_4SEG', name: '四段制缺报', count: 2, level: 'yellow', delta: '+1', thresholdDesc: '08/14/20/02时四段制常规报汛逾期未到', stations: [
          { stcd: '60302810', name: '溆浦北斗溪站', area: '怀化市', basin: '沅江流域', val: '18:00 段次逾期 25min', limit: '逾期 ≤ 15min', time: '18:25' },
          { stcd: '60401190', name: '桑植八大公山站', area: '张家界市', basin: '澧水流域', val: '18:00 段次缺报', limit: '按时报汛', time: '18:20' }
        ] },
        { code: 'MISS_CONT', name: '连续缺报', count: 1, level: 'orange', delta: '持平', thresholdDesc: '连续 3 个监测时段未收到遥测报文', stations: [
          { stcd: '60401190', name: '桑植八大公山站', area: '张家界市', basin: '澧水流域', val: '连续缺报 4 帧 (2小时)', limit: '连续 ≤ 2 帧', time: '18:20' }
        ] },
        { code: 'MISS_PINGAN', name: '缺平安报', count: 1, level: 'blue', delta: '持平', thresholdDesc: '每日定时自检心跳（平安报）缺失', stations: [
          { stcd: '60101090', name: '永州零陵双牌站', area: '永州市', basin: '湘江流域', val: '今日 12:00 心跳包缺失', limit: '每日2次心跳', time: '12:30' }
        ] },
        { code: 'DATA_JUMP', name: '跳变报警', count: 1, level: 'orange', delta: '+1', thresholdDesc: '相邻5分钟水位突变 ≥ 0.40m 疑似气泡/漂浮物干扰', stations: [
          { stcd: '60103200', name: '长沙水文站(副井)', area: '长沙市', basin: '湘江流域', val: '瞬时跳变 +0.52m 后回落', limit: '单步 ≤ 0.40m', time: '17:55' }
        ] },
        { code: 'RAIN_ABNORMAL', name: '雨量异常报警', count: 1, level: 'yellow', delta: '持平', thresholdDesc: '翻斗雨量计单分钟脉冲异常或与邻站偏差超 80%', stations: [
          { stcd: '60203150', name: '新化洋溪雨量站', area: '娄底市', basin: '资水流域', val: '1分钟脉冲 8.5mm (疑似树叶堵塞突发倾倒)', limit: '单分钟 ≤ 4.0mm', time: '17:30' }
        ] },
        { code: 'HYD_FLOW_CALC', name: '水工推流报警', count: 1, level: 'yellow', delta: '持平', thresholdDesc: '闸门泄流公式推算流量与下游实测断面偏差超 15%', stations: [
          { stcd: 'GT001', name: '湘江长沙综合枢纽泄水闸', area: '长沙市', basin: '湘江流域', val: '推流 14500 vs 断面 12100 m³/s (偏差16.5%)', limit: '偏差 ≤ 15%', time: '18:15' }
        ] }
      ]
    },
    {
      groupId: 'GRP_DEVICE_GATE',
      groupName: '六、遥测终端与闸门工情报警',
      items: [
        { code: 'LOW_VOLTAGE', name: '低电压', count: 2, level: 'yellow', delta: '+1', thresholdDesc: 'RTU 蓄电池直流供电电压低于 11.5V', stations: [
          { stcd: '60401190', name: '桑植八大公山站', area: '张家界市', basin: '澧水流域', val: '蓄电池电压 10.8V (阴雨光伏充电不足)', limit: '≥ 11.5V', time: '18:10' },
          { stcd: '60302810', name: '溆浦北斗溪站', area: '怀化市', basin: '沅江流域', val: '蓄电池电压 11.2V', limit: '≥ 11.5V', time: '18:05' }
        ] },
        { code: 'OVER_VOLTAGE', name: '电压超阈值', count: 0, level: 'zero', delta: '0', thresholdDesc: '太阳能控制器输出直流电压高于 15.2V', stations: [] },
        { code: 'OVER_CURRENT', name: '电流越阈值', count: 1, level: 'orange', delta: '+1', thresholdDesc: '闸门启闭机或遥测负载电流超额定保护值', stations: [
          { stcd: 'GT002', name: '汨罗江新市拦河闸(#4孔)', area: '岳阳市', basin: '湘江流域', val: '启闭电机电流 44.2A', limit: '额定上限 40.0A', time: '17:50' }
        ] },
        { code: 'OPENING_OVER', name: '开度超阈值', count: 1, level: 'red', delta: '持平', thresholdDesc: '闸门实际开度超出调度指令允许最大开度上限', stations: [
          { stcd: 'GT001', name: '湘江长沙综合枢纽(#12泄水闸)', area: '长沙市', basin: '湘江流域', val: '实测开度 6.50 m', limit: '调度上限 6.00 m', time: '18:20' }
        ] }
      ]
    }
  ]
})
