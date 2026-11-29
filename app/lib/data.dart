import 'dart:math' as math;

class Rain {
  final String code;
  final String name;
  final String area;
  final String county;
  final String basin;
  final double lon;
  final double lat;
  double r1;
  double r3;
  double r6;
  double r24;
  double r72;
  String time;
  String status;

  Rain(this.code, this.name, this.area, this.county, this.basin, this.lon, this.lat,
      this.r1, this.r3, this.r6, this.r24, this.r72, this.time, this.status);
}

class Water {
  final String code;
  final String name;
  final String river;
  final String area;
  final String basin;
  final double lon;
  final double lat;
  final double level;
  final double warn;
  final double guarantee;
  final int flow;
  final String rate;
  final String trend;
  final double exceed;
  final String exceedHours;
  final String time;
  final String status;

  Water(this.code, this.name, this.river, this.area, this.basin, this.lon, this.lat,
      this.level, this.warn, this.guarantee, this.flow, this.rate, this.trend,
      this.exceed, this.exceedHours, this.time, this.status);
}

class Res {
  final String code;
  final String name;
  final String area;
  final String basin;
  final double lon;
  final double lat;
  final double level;
  final double floodLimit;
  final double normal;
  final double storage;
  final int inflow;
  final int outflow;
  final String time;
  final String status;

  Res(this.code, this.name, this.area, this.basin, this.lon, this.lat, this.level,
      this.floodLimit, this.normal, this.storage, this.inflow, this.outflow, this.time, this.status);
}

class Gate {
  final String code;
  final String name;
  final String area;
  final String basin;
  final double lon;
  final double lat;
  final String holes;
  final String opening;
  final double up;
  final double down;
  final int discharge;
  final String time;
  final String status;

  Gate(this.code, this.name, this.area, this.basin, this.lon, this.lat, this.holes,
      this.opening, this.up, this.down, this.discharge, this.time, this.status);
}

class HistPoint {
  final String time;
  final double? value;
  final bool missing;
  HistPoint(this.time, this.value, {this.missing = false});
}

class HistResult {
  final List<HistPoint> series;
  final double? warnVal;
  final double? guaranteeVal;
  HistResult(this.series, this.warnVal, this.guaranteeVal);
}

class MapEntity {
  final String id;
  final String kind;
  final String name;
  final String basin;
  final String area;
  final double lon;
  final double lat;
  final String valText;
  final String status;
  final String time;
  final bool isAbnormal;
  MapEntity(this.id, this.kind, this.name, this.basin, this.area, this.lon, this.lat,
      this.valText, this.status, this.time, this.isAbnormal);
}

class DataCenter {
  static final DataCenter i = DataCenter._();
  DataCenter._();

  final List<Rain> rains = [
    Rain('60104820', '平江长寿雨量站', '岳阳市', '平江县', '湘江流域', 113.88, 28.72, 46.5, 98.0, 148.5, 214.0, 268.5, '18:25', '暴雨红色'),
    Rain('60105110', '浏阳大围山站', '长沙市', '浏阳市', '湘江流域', 114.12, 28.42, 34.0, 76.5, 112.0, 165.5, 198.0, '18:25', '暴雨橙色'),
    Rain('60201940', '安化柘溪库区站', '益阳市', '安化县', '资水流域', 111.22, 28.36, 28.5, 62.0, 89.5, 128.0, 156.0, '18:20', '暴雨黄色'),
    Rain('60302810', '溆浦北斗溪站', '怀化市', '溆浦县', '沅江流域', 110.68, 27.85, 19.5, 44.0, 68.0, 94.5, 121.0, '18:25', '雨量蓝色'),
    Rain('60401190', '桑植八大公山站', '张家界市', '桑植县', '澧水流域', 110.08, 29.68, 22.0, 51.5, 74.0, 108.5, 142.0, '18:20', '暴雨黄色'),
    Rain('60103320', '湘潭涓水射埠站', '湘潭市', '湘潭县', '湘江流域', 112.76, 27.68, 14.0, 32.5, 49.0, 72.5, 88.0, '18:25', '正常'),
    Rain('60102180', '衡山萱洲监测站', '衡阳市', '衡山县', '湘江流域', 112.88, 27.18, 8.5, 19.0, 28.5, 44.0, 59.5, '18:25', '正常'),
    Rain('60203150', '新化洋溪雨量站', '娄底市', '新化县', '资水流域', 111.35, 27.62, 11.0, 24.5, 36.0, 53.0, 68.0, '18:20', '正常'),
    Rain('60304410', '沅陵五强溪站', '怀化市', '沅陵县', '沅江流域', 110.92, 28.76, 16.5, 38.0, 55.5, 81.0, 103.5, '18:25', '正常'),
    Rain('60101090', '永州零陵双牌站', '永州市', '零陵区', '湘江流域', 111.65, 26.18, 4.5, 11.0, 18.5, 31.0, 42.0, '18:20', '正常'),
  ];

  final List<Water> waters = [
    Water('60104800', '平江水文站', '汨罗江', '岳阳市', '湘江流域', 113.58, 28.70, 71.86, 70.50, 73.00, 2480, '+0.38m/h', '上涨', 1.36, '4.5h', '18:25', '超警'),
    Water('60105100', '朗梨水文站', '浏阳河', '长沙市', '湘江流域', 113.08, 28.18, 36.42, 36.00, 38.50, 1960, '+0.24m/h', '上涨', 0.42, '2.0h', '18:25', '超警'),
    Water('60103200', '长沙水文站', '湘江干流', '长沙市', '湘江流域', 112.96, 28.21, 35.68, 36.00, 38.37, 14200, '+0.15m/h', '上涨', 0, '-', '18:25', '接近警戒'),
    Water('60202100', '桃江水文站', '资水干流', '益阳市', '资水流域', 112.14, 28.52, 38.75, 39.20, 41.50, 5640, '+0.09m/h', '上涨', 0, '-', '18:20', '接近警戒'),
    Water('60303100', '桃源水文站', '沅江干流', '常德市', '沅江流域', 111.48, 28.90, 40.12, 42.50, 45.00, 9850, '-0.04m/h', '回落', 0, '-', '18:20', '正常'),
    Water('60402100', '石门水文站', '澧水干流', '常德市', '澧水流域', 111.38, 29.58, 56.40, 58.50, 61.00, 3120, '0.00m/h', '平稳', 0, '-', '18:25', '正常'),
  ];

  final List<Res> reservoirs = [
    Res('RES001', '黄金洞水库', '岳阳市', '湘江流域', 113.95, 28.65, 162.85, 162.00, 165.00, 1.48, 685, 420, '18:25', '超汛限'),
    Res('RES002', '株树桥水库', '长沙市', '湘江流域', 113.82, 28.32, 162.45, 162.80, 166.00, 2.34, 410, 280, '18:25', '接近汛限'),
    Res('RES003', '柘溪水库', '益阳市', '资水流域', 111.12, 28.32, 164.20, 165.00, 169.50, 26.80, 2890, 2150, '18:20', '正常蓄水'),
    Res('RES004', '五强溪水库', '怀化市', '沅江流域', 110.94, 28.78, 103.60, 104.50, 108.00, 31.20, 5420, 4980, '18:25', '正常蓄水'),
    Res('RES005', '江垭水库', '张家界市', '澧水流域', 110.42, 29.52, 226.80, 228.00, 236.00, 11.45, 1180, 920, '18:20', '正常蓄水'),
  ];

  final List<Gate> gates = [
    Gate('GT001', '湘江长沙综合枢纽泄水闸', '长沙市', '湘江流域', 112.91, 28.35, '28 / 36 孔全开', '6.50 m', 35.82, 35.45, 14500, '18:25', '大流量泄洪'),
    Gate('GT002', '汨罗江新市拦河闸', '岳阳市', '湘江流域', 113.25, 28.78, '12 / 12 孔全开', '5.20 m', 32.15, 31.90, 2610, '18:20', '全开敞泄'),
  ];

  final List<Map<String, dynamic>> warnings = [
    {
      'id': 'WRN-20261128-01',
      'type': '河道水位预警',
      'level': '红色',
      'area': '岳阳市平江县',
      'basin': '湘江流域',
      'title': '汨罗江平江站洪水红色预警',
      'stationCode': '60104800',
      'stationName': '平江水文站',
      'target': '汨罗江干流（平江县城段）',
      'current': '71.86 m',
      'threshold': '70.50 m (警戒) / 73.00 m (保证)',
      'time': '2026-11-28 17:40',
      'publisher': '省水文水资源勘测中心',
      'status': '生效中 · 待值班签收',
      'ack': false,
      'reason': '受上游长寿、加义镇持续强降雨影响，汨罗江干流平江站水位快速上涨，已超警戒水位 1.36m，预计未来 3 小时仍将上涨 0.6~0.9m。',
      'videoId': 'VID001',
      'planId': 'PLN003',
    },
    {
      'id': 'WRN-20261128-02',
      'type': '暴雨预警',
      'level': '红色',
      'area': '岳阳市平江县',
      'basin': '湘江流域',
      'title': '平江县长寿镇暴雨红色预警',
      'stationCode': '60104820',
      'stationName': '平江长寿雨量站',
      'target': '长寿镇及周边中小流域',
      'current': '148.5 mm (6h)',
      'threshold': '100.0 mm (6h红色阈值)',
      'time': '2026-11-28 17:15',
      'publisher': '市防汛抗旱指挥部',
      'status': '生效中 · 已签收',
      'ack': true,
      'reason': '近 6 小时累计降雨达 148.5mm，且强降水回波持续滞留，极易引发山洪与城镇内涝。',
      'videoId': 'VID001',
      'planId': 'PLN005',
    },
    {
      'id': 'WRN-20261128-03',
      'type': '水库超汛限预警',
      'level': '橙色',
      'area': '岳阳市平江县',
      'basin': '湘江流域',
      'title': '黄金洞水库超汛限水位橙色预警',
      'stationCode': 'RES001',
      'stationName': '黄金洞水库',
      'target': '黄金洞水库大坝及下游河道',
      'current': '162.85 m',
      'threshold': '162.00 m (汛限水位)',
      'time': '2026-11-28 16:50',
      'publisher': '水库管理处 / 省水文中心',
      'status': '生效中 · 调度泄洪中',
      'ack': true,
      'reason': '入库洪峰流量达 685 m³/s，库水位超汛限 0.85m，已按调度指令开启溢洪道泄洪。',
      'videoId': 'VID002',
      'planId': 'PLN002',
    },
    {
      'id': 'WRN-20261128-04',
      'type': '洪水预报预警',
      'level': '橙色',
      'area': '长沙市浏阳市',
      'basin': '湘江流域',
      'title': '浏阳河朗梨站超警洪水预报',
      'stationCode': '60105100',
      'stationName': '朗梨水文站',
      'target': '浏阳河下游沿岸堤防',
      'current': '36.42 m',
      'threshold': '36.00 m (警戒水位)',
      'time': '2026-11-28 16:30',
      'publisher': '省水文水资源勘测中心',
      'status': '生效中 · 待值班签收',
      'ack': false,
      'reason': '上游大围山区域暴雨径流汇入，朗梨站已超警戒 0.42m，预计洪峰将于今晚 22:00 前后出现。',
      'videoId': 'VID003',
      'planId': 'PLN006',
    },
    {
      'id': 'WRN-20261128-05',
      'type': '山洪风险预警',
      'level': '黄色',
      'area': '益阳市安化县',
      'basin': '资水流域',
      'title': '安化县南部山区山洪灾害黄色预警',
      'stationCode': '60201940',
      'stationName': '安化柘溪库区站',
      'target': '柘溪镇、东坪镇山洪沟道',
      'current': '62.0 mm (3h)',
      'threshold': '50.0 mm (3h黄色阈值)',
      'time': '2026-11-28 15:45',
      'publisher': '县水利局山洪防御平台',
      'status': '密切监视中',
      'ack': true,
      'reason': '土壤含水量趋于饱和，短时强降雨可能诱发溪沟山洪及切坡建房滑坡风险。',
      'videoId': 'VID004',
      'planId': 'PLN004',
    },
    {
      'id': 'WRN-20261128-06',
      'type': '设备异常预警',
      'level': '蓝色',
      'area': '怀化市溆浦县',
      'basin': '沅江流域',
      'title': '北斗溪遥测终端通信延迟提醒',
      'stationCode': '60302810',
      'stationName': '溆浦北斗溪站',
      'target': 'RTU遥测终端 (主信道)',
      'current': '延迟 12 min',
      'threshold': '10 min 超时阈值',
      'time': '2026-11-28 15:10',
      'publisher': '水文自动测报运维中心',
      'status': '已切换北斗短报文备份',
      'ack': true,
      'reason': '4G 信号受暴雨衰减出现短暂丢包，系统已自动切换至北斗卫星备份信道传输。',
      'videoId': 'VID004',
      'planId': 'PLN001',
    },
  ];

  final List<Map<String, dynamic>> videos = [
    {'id': 'VID001', 'name': '平江水文站水尺及河道断面监控', 'area': '岳阳市平江县', 'stationCode': '60104800', 'target': '汨罗江 · 平江水文站', 'status': '在线', 'protocol': 'GB/T 28181 / WebRTC', 'time': '18:25'},
    {'id': 'VID002', 'name': '黄金洞水库溢洪道泄洪全景', 'area': '岳阳市平江县', 'stationCode': 'RES001', 'target': '黄金洞水库大坝', 'status': '在线', 'protocol': 'GB/T 28181 / RTSP转码', 'time': '18:25'},
    {'id': 'VID003', 'name': '浏阳河朗梨水文站水位观测井', 'area': '长沙市浏阳市', 'stationCode': '60105100', 'target': '浏阳河 · 朗梨水文站', 'status': '在线', 'protocol': 'WebRTC 低延迟流', 'time': '18:24'},
    {'id': 'VID004', 'name': '柘溪水库大坝上游库区监控', 'area': '益阳市安化县', 'stationCode': 'RES003', 'target': '柘溪水库枢纽', 'status': '在线', 'protocol': 'GB/T 28181', 'time': '18:20'},
    {'id': 'VID005', 'name': '桑植八大公山溪沟山洪监控点', 'area': '张家界市桑植县', 'stationCode': '60401190', 'target': '澧水上游溪沟', 'status': '离线维护', 'protocol': 'RTSP (链路重连中)', 'time': '16:05'},
  ];

  final List<Map<String, dynamic>> plans = [
    {
      'id': 'PLN001',
      'name': '省级水文监测与防汛抗旱总体应急预案',
      'type': '防汛总体预案',
      'area': '全省四水流域',
      'target': '全网水文站网与防汛指挥体系',
      'version': 'V2026.1 修订版',
      'time': '2026-04-15',
      'condition': '当流域出现大范围强降雨，或两处以上主要控制站发生超警洪水时启动。',
      'risk': 'I级 / II级响应',
      'org': '省防指统一指挥；水文中心负责滚动预报与加密测报；水库管理单位执行联合调度。',
      'steps': ['监测预警触发与汛情会商', '启动对应等级应急响应与加密测报（15分钟/次）', '发布洪水预警与危险区人员转移指令', '工程巡查抢险与水库拦洪削峰调度', '汛情平稳后评估与响应解除'],
      'measures': '1. 加密水文测验频次，派出应急监测队赴超警断面驻守；2. 对超汛限水库下达错峰调度令；3. 联动基层防汛责任人落实“叫应”机制。',
      'contacts': '省防汛值班室：0731-85483110 | 水文预报科：0731-85483205',
      'materials': '冲锋舟 24 艘、编织袋 50 万条、移动排涝泵车 18 台、卫星电话 60 部',
    },
    {
      'id': 'PLN002',
      'name': '黄金洞水库超汛限水位应急调度预案',
      'type': '水库超汛限处置预案',
      'area': '岳阳市平江县',
      'target': '黄金洞水库（大型水库）',
      'version': 'V2026.2',
      'time': '2026-05-02',
      'condition': '库水位超过汛期限制水位 162.00m 且入库流量大于 500 m³/s 时启动。',
      'risk': '橙色 / 红色响应',
      'org': '水库管理处执行泄洪操作；市防指协调下游沿河乡镇人员避险。',
      'steps': ['库水位突破 162.00m 触发自动报警', '提前 2 小时向下游沿河村镇发布泄洪预警', '按调度规程逐步开启溢洪道闸门控泄', '加强大坝渗压、位移与消能工巡查', '库水位回落至汛限以下转为常态监视'],
      'measures': '严格控制下泄流量不超过下游河道安全泄量（850 m³/s），防止人造洪峰叠加。',
      'contacts': '黄金洞水库调度室：0730-6228119 | 平江县防办：0730-6223412',
      'materials': '柴油发电机 4 台、防汛块石 3000m³、无人机巡坝组 2 支',
    },
    {
      'id': 'PLN003',
      'name': '汨罗江干流超警洪水应急处置预案',
      'type': '超警应急处置预案',
      'area': '岳阳市平江县-汨罗市',
      'target': '汨罗江干流堤防及沿河城镇',
      'version': 'V2026.1',
      'time': '2026-04-20',
      'condition': '平江水文站水位达到或超过警戒水位 70.50m 时启动。',
      'risk': '红色响应',
      'org': '沿河乡镇落实堤段责任制，每公里安排不少于 10 人拉网式巡堤查险。',
      'steps': ['平江站超警 70.50m 立即启动堤防巡查', '封闭沿河低洼亲水平台与涉水桥梁', '低洼区群众按预定路线转移至安置点', '抢险队伍前置备勤，严防管涌散浸险情'],
      'measures': '重点盯防穿堤建筑物、险工险段及历史决口段，发现散浸、管涌立即上报并抢护。',
      'contacts': '平江县防汛指挥部：0730-6223412',
      'materials': '砂石料 5000 吨、彩条布 2 万㎡、救生衣 1200 件',
    },
    {
      'id': 'PLN004',
      'name': '山丘区中小河流与山洪灾害防御预案',
      'type': '山洪灾害预案',
      'area': '安化县 / 溆浦县 / 桑植县',
      'target': '山洪灾害重点防治区村落',
      'version': 'V2026.1',
      'time': '2026-04-10',
      'condition': '3小时降雨量超 50mm 或收到山洪黄色及以上预警时启动。',
      'risk': '黄色 / 橙色响应',
      'org': '县乡村三级包保责任人入户排查，严格执行“四个一律”转移原则。',
      'steps': ['监测站触发准备转移/立即转移阈值', '村级铜锣、手摇报警器与广播同步预警', '老弱病残孕等特殊群体一对一协助转移', '安置点清点人数并实行封闭管理严防擅自返回'],
      'measures': '一旦出现泥石流前兆或溪水骤浑骤减，无需等待指令立即组织全员避险。',
      'contacts': '山洪防御值班专线：0731-85483300',
      'materials': '手摇报警器 320 台、应急照明灯、卫星便携站',
    },
    {
      'id': 'PLN005',
      'name': '强降雨与城市内涝应急联动预案',
      'type': '暴雨应急预案',
      'area': '长沙市 / 岳阳市城区',
      'target': '城区易涝点、下穿立交及排涝泵站',
      'version': 'V2026.1',
      'time': '2026-05-10',
      'condition': '1小时降雨量超 30mm 或发布暴雨橙色/红色预警。',
      'risk': '红色响应',
      'org': '水利排涝泵站满负荷抽排，交警对深水下穿通道实施交通管制。',
      'steps': ['暴雨预警发布后排涝泵站预降内河水位', '移动泵车提前布防立交桥低洼点', '积水超 25cm 立即封控路段', '雨停后持续抽排并清淤消杀'],
      'measures': '河湖联排联调，确保外河高水位顶托条件下排涝泵站安全运行。',
      'contacts': '城区防涝联动中心：0731-88661110',
      'materials': '大流量移动排涝车 12 台、防汛挡水板 800 块',
    },
    {
      'id': 'PLN006',
      'name': '浏阳河流域防洪联合调度预案',
      'type': '河道防洪预案',
      'area': '长沙市浏阳市-长沙县',
      'target': '浏阳河干流及株树桥水库群',
      'version': 'V2026.1',
      'time': '2026-04-28',
      'condition': '朗梨水文站水位超 36.00m 或预报洪峰超警。',
      'risk': '橙色响应',
      'org': '上游水库群拦蓄洪峰，下游堤防加强防守。',
      'steps': ['株树桥水库减少下泄流量拦蓄上游来水', '朗梨站加密水文测验报汛', '沿河各街道巡查堤防与穿堤涵闸'],
      'measures': '科学计算区间洪水演进时间，实现水库削峰与河道错峰精准衔接。',
      'contacts': '浏阳河防汛指挥所：0731-83612110',
      'materials': '防汛沙袋 8 万条、抢险照明车 6 辆',
    },
  ];

  final List<Map<String, dynamic>> alarmCatalog = [
    {
      'groupId': 'GRP_RAIN_BASIN',
      'groupName': '一、雨情与流域报警',
      'items': <Map<String, dynamic>>[
        {
          'code': 'RAIN_1H',
          'name': '1小时雨量报警',
          'count': 3,
          'level': 'red',
          'delta': '+1',
          'thresholdDesc': '1h降雨量 ≥ 30.0 mm',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60104820', 'name': '平江长寿雨量站', 'area': '岳阳市', 'basin': '湘江流域', 'val': '46.5 mm', 'limit': '30.0 mm', 'time': '18:25'},
            {'stcd': '60105110', 'name': '浏阳大围山站', 'area': '长沙市', 'basin': '湘江流域', 'val': '34.0 mm', 'limit': '30.0 mm', 'time': '18:25'},
            {'stcd': '60201940', 'name': '安化柘溪库区站', 'area': '益阳市', 'basin': '资水流域', 'val': '31.2 mm', 'limit': '30.0 mm', 'time': '18:20'},
          ],
        },
        {
          'code': 'RAIN_3H',
          'name': '3小时雨量报警',
          'count': 4,
          'level': 'orange',
          'delta': '+2',
          'thresholdDesc': '3h降雨量 ≥ 50.0 mm',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60104820', 'name': '平江长寿雨量站', 'area': '岳阳市', 'basin': '湘江流域', 'val': '98.0 mm', 'limit': '50.0 mm', 'time': '18:25'},
            {'stcd': '60105110', 'name': '浏阳大围山站', 'area': '长沙市', 'basin': '湘江流域', 'val': '76.5 mm', 'limit': '50.0 mm', 'time': '18:25'},
            {'stcd': '60201940', 'name': '安化柘溪库区站', 'area': '益阳市', 'basin': '资水流域', 'val': '62.0 mm', 'limit': '50.0 mm', 'time': '18:20'},
            {'stcd': '60401190', 'name': '桑植八大公山站', 'area': '张家界市', 'basin': '澧水流域', 'val': '51.5 mm', 'limit': '50.0 mm', 'time': '18:20'},
          ],
        },
        {
          'code': 'RAIN_6H',
          'name': '6小时雨量报警',
          'count': 4,
          'level': 'red',
          'delta': '+1',
          'thresholdDesc': '6h降雨量 ≥ 70.0 mm',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60104820', 'name': '平江长寿雨量站', 'area': '岳阳市', 'basin': '湘江流域', 'val': '148.5 mm', 'limit': '70.0 mm', 'time': '18:25'},
            {'stcd': '60105110', 'name': '浏阳大围山站', 'area': '长沙市', 'basin': '湘江流域', 'val': '112.0 mm', 'limit': '70.0 mm', 'time': '18:25'},
            {'stcd': '60201940', 'name': '安化柘溪库区站', 'area': '益阳市', 'basin': '资水流域', 'val': '89.5 mm', 'limit': '70.0 mm', 'time': '18:20'},
            {'stcd': '60401190', 'name': '桑植八大公山站', 'area': '张家界市', 'basin': '澧水流域', 'val': '74.0 mm', 'limit': '70.0 mm', 'time': '18:20'},
          ],
        },
        {
          'code': 'BASIN_ALARM',
          'name': '流域报警',
          'count': 2,
          'level': 'orange',
          'delta': '持平',
          'thresholdDesc': '中小流域面雨量超临界致灾雨量',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60104800', 'name': '汨罗江上游流域单元', 'area': '岳阳市', 'basin': '湘江流域', 'val': '面雨量 118.4 mm', 'limit': '85.0 mm', 'time': '18:20'},
            {'stcd': '60105100', 'name': '浏阳河上游流域单元', 'area': '长沙市', 'basin': '湘江流域', 'val': '面雨量 92.6 mm', 'limit': '80.0 mm', 'time': '18:15'},
          ],
        },
      ],
    },
    {
      'groupId': 'GRP_WATER_RATE_LEVEL',
      'groupName': '二、河道水情涨幅与四色等级报警',
      'items': <Map<String, dynamic>>[
        {
          'code': 'WL_Q_RISE_1H',
          'name': '水位/流量1小时涨幅报警',
          'count': 3,
          'level': 'red',
          'delta': '+1',
          'thresholdDesc': '1h水位涨幅 ≥ 0.30m 或流量增幅 ≥ 25%',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60104800', 'name': '平江水文站', 'area': '岳阳市', 'basin': '湘江流域', 'val': '+0.38 m/1h (流量+31%)', 'limit': '+0.30 m/1h', 'time': '18:25'},
            {'stcd': '60105100', 'name': '朗梨水文站', 'area': '长沙市', 'basin': '湘江流域', 'val': '+0.32 m/1h', 'limit': '+0.30 m/1h', 'time': '18:20'},
            {'stcd': 'RES001', 'name': '黄金洞水库入库断面', 'area': '岳阳市', 'basin': '湘江流域', 'val': '入库流量 +215 m³/s/1h', 'limit': '+150 m³/s/1h', 'time': '18:25'},
          ],
        },
        {
          'code': 'WL_Q_RISE_2H',
          'name': '水位/流量2小时涨幅报警',
          'count': 2,
          'level': 'orange',
          'delta': '持平',
          'thresholdDesc': '2h水位累计涨幅 ≥ 0.55m',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60104800', 'name': '平江水文站', 'area': '岳阳市', 'basin': '湘江流域', 'val': '+0.74 m/2h', 'limit': '+0.55 m/2h', 'time': '18:25'},
            {'stcd': '60105100', 'name': '朗梨水文站', 'area': '长沙市', 'basin': '湘江流域', 'val': '+0.58 m/2h', 'limit': '+0.55 m/2h', 'time': '18:20'},
          ],
        },
        {
          'code': 'WL_Q_RISE_3H',
          'name': '水位/流量3小时涨幅报警',
          'count': 2,
          'level': 'orange',
          'delta': '持平',
          'thresholdDesc': '3h水位累计涨幅 ≥ 0.80m',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60104800', 'name': '平江水文站', 'area': '岳阳市', 'basin': '湘江流域', 'val': '+1.08 m/3h', 'limit': '+0.80 m/3h', 'time': '18:25'},
            {'stcd': '60105100', 'name': '朗梨水文站', 'area': '长沙市', 'basin': '湘江流域', 'val': '+0.83 m/3h', 'limit': '+0.80 m/3h', 'time': '18:20'},
          ],
        },
        {
          'code': 'OVER_THRESHOLD',
          'name': '超阈值报警',
          'count': 5,
          'level': 'red',
          'delta': '+2',
          'thresholdDesc': '水雨情实测值突破站点设定警戒/汛限阈值',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60104800', 'name': '平江水文站', 'area': '岳阳市', 'basin': '湘江流域', 'val': '71.86 m', 'limit': '警戒 70.50 m', 'time': '18:25'},
            {'stcd': '60105100', 'name': '朗梨水文站', 'area': '长沙市', 'basin': '湘江流域', 'val': '36.42 m', 'limit': '警戒 36.00 m', 'time': '18:25'},
            {'stcd': 'RES001', 'name': '黄金洞水库', 'area': '岳阳市', 'basin': '湘江流域', 'val': '162.85 m', 'limit': '汛限 162.00 m', 'time': '18:25'},
            {'stcd': '60104820', 'name': '平江长寿雨量站', 'area': '岳阳市', 'basin': '湘江流域', 'val': '148.5 mm(6h)', 'limit': '100.0 mm', 'time': '18:25'},
            {'stcd': '60105110', 'name': '浏阳大围山站', 'area': '长沙市', 'basin': '湘江流域', 'val': '112.0 mm(6h)', 'limit': '100.0 mm', 'time': '18:25'},
          ],
        },
        {
          'code': 'COLOR_RED',
          'name': '红色报警',
          'count': 2,
          'level': 'red',
          'delta': '+1',
          'thresholdDesc': 'I级红色最高等级预警触发站次',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60104800', 'name': '平江水文站', 'area': '岳阳市', 'basin': '湘江流域', 'val': '洪水红色预警 (71.86m)', 'limit': '红色标准', 'time': '17:40'},
            {'stcd': '60104820', 'name': '平江长寿雨量站', 'area': '岳阳市', 'basin': '湘江流域', 'val': '暴雨红色预警 (148.5mm)', 'limit': '红色标准', 'time': '17:15'},
          ],
        },
        {
          'code': 'COLOR_ORANGE',
          'name': '橙色报警',
          'count': 2,
          'level': 'orange',
          'delta': '持平',
          'thresholdDesc': 'II级橙色预警触发站次',
          'stations': <Map<String, dynamic>>[
            {'stcd': 'RES001', 'name': '黄金洞水库', 'area': '岳阳市', 'basin': '湘江流域', 'val': '超汛限橙色预警 (162.85m)', 'limit': '橙色标准', 'time': '16:50'},
            {'stcd': '60105100', 'name': '朗梨水文站', 'area': '长沙市', 'basin': '湘江流域', 'val': '洪水橙色预报 (36.42m)', 'limit': '橙色标准', 'time': '16:30'},
          ],
        },
        {
          'code': 'COLOR_YELLOW',
          'name': '黄色报警',
          'count': 1,
          'level': 'yellow',
          'delta': '持平',
          'thresholdDesc': 'III级黄色预警触发站次',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60201940', 'name': '安化柘溪库区站', 'area': '益阳市', 'basin': '资水流域', 'val': '山洪风险黄色预警 (62.0mm)', 'limit': '黄色标准', 'time': '15:45'},
          ],
        },
        {
          'code': 'COLOR_BLUE',
          'name': '蓝色报警',
          'count': 1,
          'level': 'blue',
          'delta': '持平',
          'thresholdDesc': 'IV级蓝色预警提醒站次',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60302810', 'name': '溆浦北斗溪站', 'area': '怀化市', 'basin': '沅江流域', 'val': '通信延迟蓝色提醒 (12min)', 'limit': '蓝色标准', 'time': '15:10'},
          ],
        },
      ],
    },
    {
      'groupId': 'GRP_HYDROPOWER',
      'groupName': '三、水电站运行报警',
      'items': <Map<String, dynamic>>[
        {
          'code': 'PLANT_Q_RISE',
          'name': '电站流量涨幅',
          'count': 2,
          'level': 'orange',
          'delta': '+1',
          'thresholdDesc': '电站下泄/发电流量1h增幅超 200 m³/s',
          'stations': <Map<String, dynamic>>[
            {'stcd': 'RES001', 'name': '黄金洞水库电站', 'area': '岳阳市', 'basin': '湘江流域', 'val': '下泄流量 +240 m³/s/h', 'limit': '+200 m³/s/h', 'time': '18:10'},
            {'stcd': 'RES003', 'name': '柘溪水力发电厂', 'area': '益阳市', 'basin': '资水流域', 'val': '出库流量 +310 m³/s/h', 'limit': '+280 m³/s/h', 'time': '18:00'},
          ],
        },
        {
          'code': 'PLANT_Q_DROP',
          'name': '电站流量降幅',
          'count': 1,
          'level': 'yellow',
          'delta': '持平',
          'thresholdDesc': '机组甩负荷或关机导致下泄骤降超 25%',
          'stations': <Map<String, dynamic>>[
            {'stcd': 'RES004', 'name': '五强溪水电厂', 'area': '怀化市', 'basin': '沅江流域', 'val': '下泄骤降 -480 m³/s (-26%)', 'limit': '-25%', 'time': '16:40'},
          ],
        },
        {
          'code': 'PLANT_WL_OVER',
          'name': '电站水位超限',
          'count': 1,
          'level': 'red',
          'delta': '持平',
          'thresholdDesc': '电站前池/坝上水位超防洪限制水位',
          'stations': <Map<String, dynamic>>[
            {'stcd': 'RES001', 'name': '黄金洞水库电站', 'area': '岳阳市', 'basin': '湘江流域', 'val': '坝上水位 162.85 m', 'limit': '汛限 162.00 m', 'time': '18:25'},
          ],
        },
        {
          'code': 'PLANT_Q_OVER',
          'name': '电站流量超限报警',
          'count': 1,
          'level': 'orange',
          'delta': '+1',
          'thresholdDesc': '电站总下泄流量超下游河道安全泄量指标',
          'stations': <Map<String, dynamic>>[
            {'stcd': 'RES003', 'name': '柘溪水力发电厂', 'area': '益阳市', 'basin': '资水流域', 'val': '总下泄 2150 m³/s', 'limit': '控制泄量 2000 m³/s', 'time': '18:20'},
          ],
        },
      ],
    },
    {
      'groupId': 'GRP_LOW_WATER',
      'groupName': '四、枯水与旱情预警',
      'items': <Map<String, dynamic>>[
        {
          'code': 'DROUGHT_SLIGHT',
          'name': '枯水偏枯',
          'count': 1,
          'level': 'blue',
          'delta': '持平',
          'thresholdDesc': '河道水位低于多年同期均值 15%~25%',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60101090', 'name': '永州零陵双牌站', 'area': '永州市', 'basin': '湘江流域', 'val': '水位偏低 18.2%', 'limit': '偏枯线 15%', 'time': '08:00'},
          ],
        },
        {
          'code': 'DROUGHT_YELLOW',
          'name': '枯水黄色预警',
          'count': 0,
          'level': 'zero',
          'delta': '0',
          'thresholdDesc': '河道流量低于最小生态下泄流量黄色指标',
          'stations': <Map<String, dynamic>>[],
        },
        {
          'code': 'DROUGHT_ORANGE',
          'name': '枯水橙色预警',
          'count': 0,
          'level': 'zero',
          'delta': '0',
          'thresholdDesc': '严重枯水影响城乡供水保障橙色指标',
          'stations': <Map<String, dynamic>>[],
        },
        {
          'code': 'DROUGHT_RED',
          'name': '枯水红色预警',
          'count': 0,
          'level': 'zero',
          'delta': '0',
          'thresholdDesc': '特大枯水红色应急供水指标',
          'stations': <Map<String, dynamic>>[],
        },
      ],
    },
    {
      'groupId': 'GRP_REPORT_QUALITY',
      'groupName': '五、报汛传输与数据质量报警',
      'items': <Map<String, dynamic>>[
        {
          'code': 'MISS_4SEG',
          'name': '四段制缺报',
          'count': 2,
          'level': 'yellow',
          'delta': '+1',
          'thresholdDesc': '08/14/20/02时四段制常规报汛逾期未到',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60302810', 'name': '溆浦北斗溪站', 'area': '怀化市', 'basin': '沅江流域', 'val': '18:00 段次逾期 25min', 'limit': '逾期 ≤ 15min', 'time': '18:25'},
            {'stcd': '60401190', 'name': '桑植八大公山站', 'area': '张家界市', 'basin': '澧水流域', 'val': '18:00 段次缺报', 'limit': '按时报汛', 'time': '18:20'},
          ],
        },
        {
          'code': 'MISS_CONT',
          'name': '连续缺报',
          'count': 1,
          'level': 'orange',
          'delta': '持平',
          'thresholdDesc': '连续 3 个监测时段未收到遥测报文',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60401190', 'name': '桑植八大公山站', 'area': '张家界市', 'basin': '澧水流域', 'val': '连续缺报 4 帧 (2小时)', 'limit': '连续 ≤ 2 帧', 'time': '18:20'},
          ],
        },
        {
          'code': 'MISS_PINGAN',
          'name': '缺平安报',
          'count': 1,
          'level': 'blue',
          'delta': '持平',
          'thresholdDesc': '每日定时自检心跳（平安报）缺失',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60101090', 'name': '永州零陵双牌站', 'area': '永州市', 'basin': '湘江流域', 'val': '今日 12:00 心跳包缺失', 'limit': '每日2次心跳', 'time': '12:30'},
          ],
        },
        {
          'code': 'DATA_JUMP',
          'name': '跳变报警',
          'count': 1,
          'level': 'orange',
          'delta': '+1',
          'thresholdDesc': '相邻5分钟水位突变 ≥ 0.40m 疑似气泡/漂浮物干扰',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60103200', 'name': '长沙水文站(副井)', 'area': '长沙市', 'basin': '湘江流域', 'val': '瞬时跳变 +0.52m 后回落', 'limit': '单步 ≤ 0.40m', 'time': '17:55'},
          ],
        },
        {
          'code': 'RAIN_ABNORMAL',
          'name': '雨量异常报警',
          'count': 1,
          'level': 'yellow',
          'delta': '持平',
          'thresholdDesc': '翻斗雨量计单分钟脉冲异常或与邻站偏差超 80%',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60203150', 'name': '新化洋溪雨量站', 'area': '娄底市', 'basin': '资水流域', 'val': '1分钟脉冲 8.5mm (疑似树叶堵塞突发倾倒)', 'limit': '单分钟 ≤ 4.0mm', 'time': '17:30'},
          ],
        },
        {
          'code': 'HYD_FLOW_CALC',
          'name': '水工推流报警',
          'count': 1,
          'level': 'yellow',
          'delta': '持平',
          'thresholdDesc': '闸门泄流公式推算流量与下游实测断面偏差超 15%',
          'stations': <Map<String, dynamic>>[
            {'stcd': 'GT001', 'name': '湘江长沙综合枢纽泄水闸', 'area': '长沙市', 'basin': '湘江流域', 'val': '推流 14500 vs 断面 12100 m³/s (偏差16.5%)', 'limit': '偏差 ≤ 15%', 'time': '18:15'},
          ],
        },
      ],
    },
    {
      'groupId': 'GRP_DEVICE_GATE',
      'groupName': '六、遥测终端与闸门工情报警',
      'items': <Map<String, dynamic>>[
        {
          'code': 'LOW_VOLTAGE',
          'name': '低电压',
          'count': 2,
          'level': 'yellow',
          'delta': '+1',
          'thresholdDesc': 'RTU 蓄电池直流供电电压低于 11.5V',
          'stations': <Map<String, dynamic>>[
            {'stcd': '60401190', 'name': '桑植八大公山站', 'area': '张家界市', 'basin': '澧水流域', 'val': '蓄电池电压 10.8V (阴雨光伏充电不足)', 'limit': '≥ 11.5V', 'time': '18:10'},
            {'stcd': '60302810', 'name': '溆浦北斗溪站', 'area': '怀化市', 'basin': '沅江流域', 'val': '蓄电池电压 11.2V', 'limit': '≥ 11.5V', 'time': '18:05'},
          ],
        },
        {
          'code': 'OVER_VOLTAGE',
          'name': '电压超阈值',
          'count': 0,
          'level': 'zero',
          'delta': '0',
          'thresholdDesc': '太阳能控制器输出直流电压高于 15.2V',
          'stations': <Map<String, dynamic>>[],
        },
        {
          'code': 'OVER_CURRENT',
          'name': '电流越阈值',
          'count': 1,
          'level': 'orange',
          'delta': '+1',
          'thresholdDesc': '闸门启闭机或遥测负载电流超额定保护值',
          'stations': <Map<String, dynamic>>[
            {'stcd': 'GT002', 'name': '汨罗江新市拦河闸(#4孔)', 'area': '岳阳市', 'basin': '湘江流域', 'val': '启闭电机电流 44.2A', 'limit': '额定上限 40.0A', 'time': '17:50'},
          ],
        },
        {
          'code': 'OPENING_OVER',
          'name': '开度超阈值',
          'count': 1,
          'level': 'red',
          'delta': '持平',
          'thresholdDesc': '闸门实际开度超出调度指令允许最大开度上限',
          'stations': <Map<String, dynamic>>[
            {'stcd': 'GT001', 'name': '湘江长沙综合枢纽(#12泄水闸)', 'area': '长沙市', 'basin': '湘江流域', 'val': '实测开度 6.50 m', 'limit': '调度上限 6.00 m', 'time': '18:20'},
          ],
        },
      ],
    },
  ];

  static const minLon = 109.2, maxLon = 114.6, minLat = 25.5, maxLat = 30.2;
  static const riverLines = <String, List<List<double>>>{
    '湘江': [[111.65, 26.18], [112.6, 26.9], [112.88, 27.18], [112.96, 28.21], [113.1, 29.3]],
    '汨罗江': [[113.95, 28.65], [113.58, 28.70], [113.25, 28.78], [112.95, 28.88]],
    '资水': [[111.12, 27.2], [111.22, 28.36], [112.14, 28.52], [112.45, 28.85]],
    '沅江': [[110.2, 27.4], [110.92, 28.76], [111.48, 28.90], [112.1, 29.0]],
    '澧水': [[110.08, 29.68], [110.8, 29.45], [111.38, 29.58], [112.0, 29.4]],
  };

  static bool matchRegion(String region, String area, String basin, [String county = '']) {
    if (region == 'ALL') return true;
    return area.contains(region) || county.contains(region) || basin.contains(region);
  }

  List<Rain> rainFor(String region) =>
      rains.where((r) => matchRegion(region, r.area, r.basin, r.county)).toList();

  List<Water> waterFor(String region) =>
      waters.where((w) => matchRegion(region, w.area, w.basin)).toList();

  List<Res> resFor(String region) =>
      reservoirs.where((r) => matchRegion(region, r.area, r.basin)).toList();

  List<Gate> gateFor(String region) =>
      gates.where((g) => matchRegion(region, g.area, g.basin)).toList();

  List<Map<String, dynamic>> warningFor(String region) {
    if (region == 'ALL') return warnings;
    return warnings.where((w) => (w['area'] as String).contains(region) || (w['basin'] as String).contains(region)).toList();
  }

  List<Map<String, dynamic>> videoFor(String region) {
    if (region == 'ALL') return videos;
    return videos.where((v) => (v['area'] as String).contains(region)).toList();
  }

  List<Map<String, dynamic>> alarmGroupsFor(String region) {
    return alarmCatalog.map((grp) {
      final items = (grp['items'] as List).cast<Map<String, dynamic>>();
      return {
        'groupId': grp['groupId'],
        'groupName': grp['groupName'],
        'items': items.map((it) {
          final sts = (it['stations'] as List).cast<Map<String, dynamic>>();
          final filtered = region == 'ALL'
              ? sts
              : sts
                  .where((s) => (s['area'] as String).contains(region) || (s['basin'] as String).contains(region))
                  .toList();
          final count = region == 'ALL' ? it['count'] as int : filtered.length;
          return <String, dynamic>{
            ...it,
            'count': count,
            'level': count == 0 ? 'zero' : it['level'],
            'stations': filtered,
          };
        }).toList(),
      };
    }).toList();
  }

  Map<String, dynamic>? alarmItemFor(String? code, String region) {
    if (code == null) return null;
    for (final grp in alarmGroupsFor(region)) {
      for (final it in (grp['items'] as List).cast<Map<String, dynamic>>()) {
        if (it['code'] == code) return it;
      }
    }
    return null;
  }

  Map<String, dynamic>? stationDetail(String code) {
    for (final r in rains) {
      if (r.code == code) return {'kind': 'rain', 'data': r};
    }
    for (final w in waters) {
      if (w.code == code) return {'kind': 'water', 'data': w};
    }
    for (final r in reservoirs) {
      if (r.code == code) return {'kind': 'reservoir', 'data': r};
    }
    return null;
  }

  Map<String, dynamic>? warningById(String id) {
    for (final w in warnings) {
      if (w['id'] == id) return w;
    }
    return null;
  }

  Map<String, dynamic>? videoById(String id) {
    for (final v in videos) {
      if (v['id'] == id) return v;
    }
    return null;
  }

  Map<String, dynamic>? planById(String id) {
    for (final p in plans) {
      if (p['id'] == id) return p;
    }
    return null;
  }

  HistResult history(String type, String code, int days) {
    final pointsCount = days <= 1 ? 24 : days <= 3 ? 36 : days <= 7 ? 28 : 30;
    final now = DateTime(2026, 11, 28, 18, 0);
    final stepMs = days * 24 * 3600 * 1000 / pointsCount;
    var base = 10.0;
    double? warnVal;
    double? guaranteeVal;

    if (type == 'rain') {
      final st = rains.firstWhere((s) => s.code == code, orElse: () => rains.first);
      base = st.r1;
    } else if (type == 'waterLevel' || type == 'waterFlow') {
      final st = waters.firstWhere((s) => s.code == code, orElse: () => waters.first);
      base = type == 'waterLevel' ? st.level : st.flow.toDouble();
      warnVal = type == 'waterLevel' ? st.warn : null;
      guaranteeVal = type == 'waterLevel' ? st.guarantee : null;
    } else {
      final st = reservoirs.firstWhere((s) => s.code == code, orElse: () => reservoirs.first);
      base = type == 'resLevel' ? st.level : type == 'resInflow' ? st.inflow.toDouble() : st.outflow.toDouble();
      warnVal = type == 'resLevel' ? st.floodLimit : null;
      guaranteeVal = type == 'resLevel' ? st.normal : null;
    }

    var seed = code.codeUnits.fold<int>(0, (a, b) => a + b);
    double rand() {
      seed = (seed * 9301 + 49297) % 233280;
      return seed / 233280;
    }

    final series = <HistPoint>[];
    for (var i = 0; i < pointsCount; i++) {
      final t = now.subtract(Duration(milliseconds: ((pointsCount - 1 - i) * stepMs).round()));
      final label = days <= 1
          ? '${t.hour.toString().padLeft(2, '0')}:00'
          : '${t.month}/${t.day} ${t.hour.toString().padLeft(2, '0')}h';
      final progress = i / (pointsCount - 1);
      double val;
      if (type == 'rain') {
        final wave = math.sin(progress * math.pi) * base * (0.4 + rand() * 0.7);
        val = double.parse(math.max(0, wave).toStringAsFixed(1));
      } else if (type == 'waterLevel' || type == 'resLevel') {
        val = double.parse((base - 1.8 * (1 - progress) + (rand() - 0.45) * 0.22).toStringAsFixed(2));
      } else {
        val = (base * (0.45 + 0.58 * math.sin(progress * math.pi * 0.85) + (rand() - 0.5) * 0.1)).roundToDouble();
      }
      final missing = i == 7 && days >= 3;
      series.add(HistPoint(label, missing ? null : val, missing: missing));
    }
    return HistResult(series, warnVal, guaranteeVal);
  }

  List<MapEntity> mapEntities(String region, Map<String, bool> layers, String basin, String kw) {
    final list = <MapEntity>[];
    if (layers['rain'] ?? true) {
      for (final s in rains) {
        list.add(MapEntity(s.code, 'rain', s.name, s.basin, s.area, s.lon, s.lat,
            '1h: ${s.r1}mm | 24h: ${s.r24}mm', s.status, s.time, s.status != '正常'));
      }
    }
    if (layers['water'] ?? true) {
      for (final s in waters) {
        list.add(MapEntity(s.code, 'water', '${s.river}·${s.name}', s.basin, s.area, s.lon, s.lat,
            '水位 ${s.level.toStringAsFixed(2)}m (警${s.warn.toStringAsFixed(2)}m)', s.status, s.time, s.status != '正常'));
      }
    }
    if (layers['reservoir'] ?? true) {
      for (final s in reservoirs) {
        list.add(MapEntity(s.code, 'reservoir', s.name, s.basin, s.area, s.lon, s.lat,
            '库水位 ${s.level.toStringAsFixed(2)}m (汛限${s.floodLimit.toStringAsFixed(2)}m)', s.status, s.time, s.status != '正常蓄水'));
      }
    }
    if (layers['gate'] ?? true) {
      for (final s in gates) {
        list.add(MapEntity(s.code, 'gate', s.name, s.basin, s.area, s.lon, s.lat,
            '${s.holes} · 下泄${s.discharge}m³/s', s.status, s.time, false));
      }
    }
    if (layers['video'] ?? true) {
      for (var i = 0; i < videos.length; i++) {
        final v = videos[i];
        final refW = waters.where((w) => w.code == v['stationCode']).firstOrNull;
        final refR = reservoirs.where((r) => r.code == v['stationCode']).firstOrNull;
        final refRain = rains[i % rains.length];
        final lon = (refW?.lon ?? refR?.lon ?? refRain.lon) + 0.06;
        final lat = (refW?.lat ?? refR?.lat ?? refRain.lat) - 0.05;
        final basinName = refW?.basin ?? refR?.basin ?? refRain.basin;
        list.add(MapEntity(v['id'], 'video', v['name'], basinName, v['area'], lon, lat,
            '视频状态：${v['status']}', v['status'], v['time'], v['status'] != '在线'));
      }
    }
    final k = kw.trim().toLowerCase();
    return list.where((item) {
      if (!matchRegion(region, item.area, item.basin)) return false;
      if (basin != 'ALL' && item.basin != basin) return false;
      if ((layers['warningOnly'] ?? false) && !item.isAbnormal) return false;
      if (k.isNotEmpty &&
          !item.name.toLowerCase().contains(k) &&
          !item.id.toLowerCase().contains(k) &&
          !item.area.contains(k)) return false;
      return true;
    }).toList();
  }

  static double idwRain(double lon, double lat, String periodKey) {
    var num = 0.0;
    var den = 0.0;
    for (final st in i.rains) {
      final dx = lon - st.lon;
      final dy = lat - st.lat;
      final distSq = dx * dx + dy * dy;
      if (distSq < 0.0001) return _rainVal(st, periodKey);
      final w = 1 / math.pow(distSq, 1.35);
      num += w * _rainVal(st, periodKey);
      den += w;
    }
    return den > 0 ? num / den : 0;
  }

  static double _rainVal(Rain st, String key) {
    switch (key) {
      case 'rain3h':
        return st.r3;
      case 'rain6h':
        return st.r6;
      case 'rain24h':
        return st.r24;
      case 'rain72h':
        return st.r72;
      default:
        return st.r1;
    }
  }

  static double rainByPeriod(Rain st, String key) {
    switch (key) {
      case 'rain3h':
        return st.r3;
      case 'rain6h':
        return st.r6;
      case 'rain24h':
        return st.r24;
      case 'rain72h':
        return st.r72;
      default:
        return st.r1;
    }
  }
}
