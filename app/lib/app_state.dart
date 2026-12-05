import 'dart:async';
import 'package:flutter/foundation.dart';
import 'data.dart';
import 'theme.dart';

class AppState extends ChangeNotifier {
  AppState._() {
    _restartTimer();
  }
  static final AppState i = AppState._();

  Pal get c => dark ? Pal.darkPal : Pal.light;

  int tab = 0;
  bool dark = false;
  String regionFilter = 'ALL';
  String regionLabel = '全省 · 湘资沅澧四水流域';
  final List<String> favorites = ['60104820', '60104800', 'RES001', '60105100'];
  int autoRefresh = 60;
  bool refreshing = false;
  int unread = 3;
  String homeSort = 'rain1h';
  String lastUpdate = '刚刚';
  Timer? _refreshTimer;

  // overlays
  bool alarmBoard = false;
  final List<Map<String, dynamic>> alarmNotifications = [
    {'id': 'N001', 'title': '汨罗江平江站超警 1.36m', 'content': '短信已通知：带班领导、主班、副班', 'time': '17:40', 'status': '已发送'},
    {'id': 'N002', 'title': '黄金洞水库超汛限 0.85m', 'content': '短信已通知：主班、水库值守组', 'time': '16:50', 'status': '已发送'},
    {'id': 'N003', 'title': '溆浦北斗溪站切北斗备份', 'content': '短信已通知：运维值班组', 'time': '15:10', 'status': '已发送'},
  ];
  bool showMonitor = false;
  String monitorType = 'rain';
  String monitorSearch = '';
  String monitorStatus = 'ALL';
  String monitorSort = 'default';

  bool showStation = false;
  String stationCode = '';
  bool showWarningDetail = false;
  String warningId = '';
  bool showVideo = false;
  String? videoId;
  bool showPlan = false;
  String? planId;

  bool showModal = false;
  String modalType = 'region';

  String warnSubView = 'overview';
  String warnLevel = 'ALL';
  String warnType = 'ALL';
  String alarmSearch = '';
  String alarmMode = 'ALL';
  String? alarmCode;

  // stats
  int statsSubtab = 0;
  String periodDomain = 'rain';
  int periodHours = 24;
  String histType = 'rain';
  String histStation = '60104820';
  int histDays = 1;
  bool histTable = false;
  String? pendingHistCode;
  String? pendingHistKind;

  // map
  double zoom = 1;
  double offX = 0;
  double offY = 0;
  String? selectedId;
  String isolinePeriod = 'rain1h';
  double alpha = 0.55;
  bool showIsoline = true;
  bool showContour = true;
  bool showLegend = true;
  bool showList = false;
  bool mapFullscreen = false;
  String mapSearch = '';
  String mapBasin = 'ALL';
  final Map<String, bool> layers = {
    'rain': true,
    'water': true,
    'reservoir': true,
    'gate': true,
    'video': true,
    'river': true,
    'floodZone': true,
    'warningOnly': false,
  };
  String? pendingFocusId;

  String toastMsg = '';
  bool toastVisible = false;
  Timer? _toastTimer;

  DataCenter get data => DataCenter.i;

  void notify() => notifyListeners();

  void toast(String msg) {
    toastMsg = msg;
    toastVisible = true;
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      toastVisible = false;
      notifyListeners();
    });
    notifyListeners();
  }

  void switchTab(int index) {
    tab = index;
    mapFullscreen = false;
    notifyListeners();
  }

  void toggleAlarmBoard() {
    alarmBoard = !alarmBoard;
    notifyListeners();
  }

  void handleAlarmNotification(String id) {
    for (final n in alarmNotifications) {
      if (n['id'] == id && n['status'] == '待处理') {
        n['status'] = '已处理';
        break;
      }
    }
    notifyListeners();
  }

  void sendAlarmNotification({required String title, required String content}) {
    final now = DateTime.now();
    alarmNotifications.insert(0, {
      'id': 'N-${now.microsecondsSinceEpoch}',
      'title': title.isEmpty ? '值班通知' : title,
      'content': content,
      'time': '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      'status': '已发送',
    });
    toast('通知已发送并记入记录');
    notifyListeners();
  }

  void openMonitor([String type = 'rain']) {
    monitorType = type;
    monitorSearch = '';
    monitorStatus = 'ALL';
    monitorSort = 'default';
    showMonitor = true;
    notifyListeners();
  }

  void closeMonitor() {
    showMonitor = false;
    notifyListeners();
  }

  void openStation(String code) {
    stationCode = code;
    showStation = true;
    notifyListeners();
  }

  void closeStation() {
    showStation = false;
    notifyListeners();
  }

  void openWarning(String id) {
    warningId = id;
    showWarningDetail = true;
    notifyListeners();
  }

  void closeWarningDetail() {
    showWarningDetail = false;
    notifyListeners();
  }

  void openVideo([String? id]) {
    videoId = id;
    showVideo = true;
    notifyListeners();
  }

  void closeVideo() {
    showVideo = false;
    notifyListeners();
  }

  void openPlan([String? id]) {
    planId = id;
    showPlan = true;
    notifyListeners();
  }

  void closePlan() {
    showPlan = false;
    notifyListeners();
  }

  void openModal(String type) {
    modalType = type;
    showModal = true;
    notifyListeners();
  }

  void openAlarm(String code) {
    alarmCode = code;
    modalType = 'alarm';
    showModal = true;
    notifyListeners();
  }

  void closeModal() {
    showModal = false;
    notifyListeners();
  }

  void selectRegion(String val, String label) {
    regionFilter = val;
    regionLabel = label;
    showModal = false;
    toast('已切换监测范围：$label');
  }

  void toggleFavorite(String code) {
    if (favorites.contains(code)) {
      favorites.remove(code);
      toast('已取消关注该测站');
    } else {
      favorites.add(code);
      toast('已加入首页重点关注站点');
    }
  }

  void focusStationOnMap(String code) {
    pendingFocusId = code;
    selectedId = code;
    tab = 1;
    mapFullscreen = false;
    notifyListeners();
  }

  void jumpHistory(String code, String kind) {
    statsSubtab = 1;
    histType = kind == 'reservoir' ? 'resLevel' : kind == 'water' ? 'waterLevel' : 'rain';
    histStation = code;
    pendantHistory(code, kind);
    tab = 3;
    mapFullscreen = false;
    notifyListeners();
  }

  void pendantHistory(String code, String kind) {
    pendingHistCode = code;
    pendingHistKind = kind;
  }

  void setAutoRefresh(int sec) {
    autoRefresh = sec;
    _restartTimer();
    if (sec == 0) {
      toast('已切换为手动刷新');
    } else {
      final label = sec == 30 ? '每 30 秒' : sec == 60 ? '每 1 分钟' : '每 5 分钟';
      toast('自动刷新周期已设为 $label');
    }
    notifyListeners();
  }

  void _restartTimer() {
    _refreshTimer?.cancel();
    if (autoRefresh <= 0) return;
    _refreshTimer = Timer.periodic(Duration(seconds: autoRefresh), (_) => simulateTick());
  }

  void simulateTick() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    for (final st in data.rains) {
      if (st.r1 > 10) {
        st.r1 = double.parse((st.r1 + 0.5).toStringAsFixed(1));
        st.r3 = double.parse((st.r3 + 0.5).toStringAsFixed(1));
        st.r24 = double.parse((st.r24 + 0.5).toStringAsFixed(1));
      }
      st.time = '$hh:$mm';
    }
    lastUpdate = '$hh:$mm';
    notifyListeners();
  }

  void refreshAll() {
    if (refreshing) return;
    refreshing = true;
    simulateTick();
    toast('水雨情监测数据已同步刷新');
    Timer(const Duration(milliseconds: 900), () {
      refreshing = false;
      notifyListeners();
    });
  }

  void toggleDark() {
    dark = !dark;
    notifyListeners();
  }

  List<Map<String, dynamic>> get activeWarnings => data.warningFor(regionFilter);

  Map<String, dynamic>? get alarmItem => data.alarmItemFor(alarmCode, regionFilter);

  List<String> get favoriteItems {
    final items = <String>[];
    for (final code in favorites) {
      if (data.rains.any((r) => r.code == code) ||
          data.waters.any((w) => w.code == code) ||
          data.reservoirs.any((r) => r.code == code)) {
        items.add(code);
      }
    }
    return items;
  }
}
