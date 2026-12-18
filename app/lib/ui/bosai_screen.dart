import '../data/warning_levels.dart';
export '../data/warning_levels.dart' show warningLevelColor, warningLevelRank;
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../app_state.dart';
import '../data/amedas_snow.dart';
import '../data/kawabou_snow.dart';
import '../data/snow_points.dart';
import '../data/analytics.dart';
import '../l10n/l10n.dart';
import '../data/heat_alert.dart';
import '../data/hotel_links.dart' show MunicipalityNames;
import '../data/wbgt.dart';
import '../data/jma_area.dart';
import '../data/jma_flood.dart';
import '../data/jma_tsunami.dart';
import '../data/jma_layers.dart';
import '../data/jma_typhoon.dart';
import '../data/muni_warnings.dart';
import '../data/viewer_area.dart';
import '../data/quake_intensity.dart';
import '../data/ward_names.dart';
import '../models/camera.dart';
import '../util/geo.dart';
import '../util/jst.dart';
import '../util/prefectures.dart';
import 'ad_banner.dart';
import 'detail_screen.dart';
import 'here_warning_card.dart';
import 'stockpile_screen.dart';
import 'tsunami_cameras_screen.dart';
import 'x_accounts_screen.dart';
import 'camera_thumb.dart';

/// 気象庁の公開JSONから直近の地震を表示し、震源周辺のカメラへ誘導する。
/// 無料・認証不要のエンドポイントのみ使用（SPEC C2）。取得はこの画面を
/// 開いたときだけ（ポーリングしない）。
class BosaiScreen extends StatefulWidget {
  const BosaiScreen({super.key, required this.app, this.visible});

  /// 親タブがこの画面を表示中かどうか（IndexedStackで常駐するため、
  /// タブ切替時と表示中の定期更新に使う）。null なら常に表示中とみなす
  final ValueListenable<bool>? visible;

  static const quakeListUrl =
      'https://www.jma.go.jp/bosai/quake/data/list.json';
  static const tsunamiListUrl =
      'https://www.jma.go.jp/bosai/tsunami/data/list.json';
  // 旧 /data/warning/map.json は2026-05で更新停止。r8系が現行
  static const warningMapUrl =
      'https://www.jma.go.jp/bosai/warning/data/r8/map.json';

  final AppState app;

  @override
  State<BosaiScreen> createState() => _BosaiScreenState();
}

class _Quake {
  const _Quake({
    required this.place,
    required this.magnitude,
    required this.maxIntensity,
    required this.at,
    required this.lat,
    required this.lng,
    this.isTsunami = false,
    this.munis = const [],
    this.eid = '',
    this.tsunamiEntry,
  });

  /// 津波の行だけ: 気象庁 list.json の 1 報（対象区域の海岸のカメラを出すのに使う）
  final Map<String, dynamic>? tsunamiEntry;

  /// 地震ID（地図の「各地の震度」へ渡す。津波は空）
  final String eid;
  final String place;
  final String magnitude;
  final String maxIntensity;
  final DateTime at;
  final double lat;
  final double lng;
  final bool isTsunami;

  /// 揺れた市区町村（震度の大きい順）。震度速報のみで `int` が無い報では空
  final List<MuniIntensity> munis;
}

/// 津波情報を _Quake の「震度」欄に流用するための内部マーカー。
/// 画面には出さない（表示は l10n の bosaiBadgeTsunami）
const _tsunamiIntensityMark = 'tsunami';

/// 淡い色付きの面（カード・注記帯の下地）をダークモードでも成立させる。
/// ライトは元の色のまま、ダークは colorScheme.surface に薄く混ぜて
/// 明るすぎる面にならないようにする
Color tintedSurface(BuildContext context, Color base) {
  final scheme = Theme.of(context).colorScheme;
  if (scheme.brightness != Brightness.dark) return base;
  return Color.alphaBlend(base.withValues(alpha: 0.18), scheme.surface);
}

class _BosaiScreenState extends State<BosaiScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final TabController _tabs = TabController(length: 3, vsync: this);

  /// この時間より古ければタブを開いたとき・復帰時に自動で更新する
  static const _staleAfter = Duration(minutes: 2);
  /// 表示中は定期的に更新する（気象庁の更新頻度に合わせ5分）
  static const _autoRefreshEvery = Duration(minutes: 5);
  Timer? _autoRefresh;

  bool get _isVisible => widget.visible?.value ?? true;

  void _refreshIfStale() {
    final t = _fetchedAt;
    if (t == null || DateTime.now().difference(t) >= _staleAfter) {
      _load();
      _loadWarnings();
      _loadHeat();
    }
  }

  void _onVisibilityChanged() {
    if (!mounted) return;
    if (_isVisible) {
      _refreshIfStale();
      _startAutoRefresh();
    } else {
      _autoRefresh?.cancel();
      _autoRefresh = null;
    }
  }

  void _startAutoRefresh() {
    _autoRefresh?.cancel();
    _autoRefresh = Timer.periodic(_autoRefreshEvery, (_) {
      if (mounted && _isVisible) {
        _load();
        _loadWarnings();
        _loadHeat();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // バックグラウンドから戻ったとき、表示中なら最新に更新する
    if (state == AppLifecycleState.resumed && _isVisible) _refreshIfStale();
  }

  /// 通知タップの要求（'bosai/quake'→地震・津波, 'bosai/warning'→気象警報）
  void _onNavigationRequest() {
    final r = widget.app.navigationRequest.value ?? '';
    if (!mounted || !r.startsWith('bosai')) return;
    if (r.endsWith('/warning')) {
      _tabs.animateTo(1);
    } else if (r.endsWith('/heat') || r.endsWith('/snow')) {
      _tabs.animateTo(2);
    } else if (r.endsWith('/quake')) {
      _tabs.animateTo(0);
    }
    // 通知経由で開いたときは最新情報に更新する
    _load();
    _loadWarnings();
    _loadHeat();
  }

  List<_Quake>? _quakes;
  String? _error;
  DateTime? _fetchedAt;
  // 都道府県コード → 発表中の警報コード（特別警報を先頭に。表示名は l10n で解決）
  Map<String, List<String>>? _warnings;

  /// 都道府県→警報を発表中の官署コード（市区町村単位の詳細取得に使う）
  Map<String, Set<String>> _warningOffices = {};
  /// 台風情報と指定河川洪水予報（気象警報タブの先頭に出す。取得失敗は空/未取得のまま）
  List<Typhoon> _typhoons = const [];
  List<FloodForecast>? _floods;

  /// 都道府県→注意報を発表中の官署コード
  Map<String, Set<String>> _advisoryOffices = {};

  // 都道府県コード → 発表中の注意報コード（警報がない県の参考表示）
  Map<String, List<String>>? _advisories;
  String? _warningError;
  /// 警報の最終取得時刻（成功時のみ更新）と、取得に失敗して前回値を表示中かどうか
  DateTime? _warningsAt;
  bool _warningStale = false;

  @override
  void initState() {
    super.initState();
    Analytics.screen('bosai');
    _load();
    _loadWarnings();
    _loadHeat();
    _tabs.addListener(_onTabChanged);
    widget.app.navigationRequest.addListener(_onNavigationRequest);
    widget.visible?.addListener(_onVisibilityChanged);
    WidgetsBinding.instance.addObserver(this);
    if (_isVisible) _startAutoRefresh();
    WidgetsBinding.instance.addPostFrameCallback((_) => _onNavigationRequest());
  }

  @override
  void dispose() {
    widget.app.navigationRequest.removeListener(_onNavigationRequest);
    widget.visible?.removeListener(_onVisibilityChanged);
    WidgetsBinding.instance.removeObserver(this);
    _autoRefresh?.cancel();
    _tabs.removeListener(_onTabChanged);
    _tabs.dispose();
    super.dispose();
  }

  /// class10区域コード → 親官署コード（市区町村詳細ファイル名の解決用）。
  /// 「先頭3桁+000」の推定は北海道(014010→014100)や鹿児島(460010→460100)で
  /// 外れて404になるため、気象庁のarea.jsonから正しい対応を引く
  static Future<Map<String, String>> _loadClass10Offices() async {
    await JmaAreaNames.load();
    return JmaAreaNames.class10Office;
  }

  Future<void> _loadWarnings() async {
    // 取得中に既存の表示を消さない（消すと、失敗・低速時に「警報が無い」ように
    // 見えてしまう。2026-08-31 富山の土砂災害危険警報で実発生）
    if (mounted && _warningError != null) setState(() => _warningError = null);
    // 区域名(area.json)の取得は警報本体と並行に行う。取れなくても
    // 従来の推定(先頭3桁+000)で続行できるため、待ってから始めない
    final officeFuture = _loadClass10Offices()
        .catchError((_) => const <String, String>{});
    _loadTyphoonAndFlood();
    _loadHereWarnings();
    try {
      final resp = await _getWarningMap();
      final class10Office = await officeFuture;
      // r8形式: 発表報のログ配列。官署は気象警報(VPWW55)と土砂災害(VPWW56)等を
      // 別々の報として同時刻に出すため、官署×報種別(dataTypeCode)ごとに
      // 最新報を採用して合算する（官署単位だと土砂災害の報が落ちる）
      final reports = jsonDecode(utf8.decode(resp.bodyBytes)) as List;
      final latestByProduct = <String, Map<String, dynamic>>{};
      for (final rep in reports.cast<Map<String, dynamic>>()) {
        final office = rep['publishingOffice'] as String? ?? '';
        final type = rep['dataTypeCode'] as String? ?? '';
        final dt = rep['reportDatetime'] as String? ?? '';
        final key = '$office/$type';
        final cur = latestByProduct[key];
        if (cur == null || dt.compareTo(cur['reportDatetime'] as String? ?? '') > 0) {
          latestByProduct[key] = rep;
        }
      }
      final byPref = <String, Set<String>>{};
      final advByPref = <String, Set<String>>{};
      final officesByPref = <String, Set<String>>{};
      final advOfficesByPref = <String, Set<String>>{};
      for (final rep in latestByProduct.values) {
        final warning = rep['warning'] as Map<String, dynamic>? ?? const {};
        for (final area in (warning['class10Items'] as List? ?? const [])
            .cast<Map<String, dynamic>>()) {
          final code = area['areaCode'] as String? ?? '';
          if (code.length < 6) continue;
          final pref = code.substring(0, 2);
          if (!prefectureNames.containsKey(pref)) continue;
          for (final w in (area['kinds'] as List? ?? const [])
              .cast<Map<String, dynamic>>()) {
            final status = w['status'] as String? ?? '';
            if (status == '解除' || status.contains('なし')) continue;
            final wc = w['code'] as String? ?? '';
            if (warningCodes.contains(wc)) {
              byPref.putIfAbsent(pref, () => {}).add(wc);
              // 市区町村単位の詳細ファイルは官署コード単位（class10の先頭3桁+000）
              officesByPref
                  .putIfAbsent(pref, () => {})
                  .add(class10Office[code] ?? '${code.substring(0, 3)}000');
            } else {
              if (advisoryCodes.contains(wc)) {
                advByPref.putIfAbsent(pref, () => {}).add(wc);
                advOfficesByPref
                    .putIfAbsent(pref, () => {})
                    .add(class10Office[code] ?? '${code.substring(0, 3)}000');
              }
            }
          }
        }
      }
      final result = <String, List<String>>{};
      for (final e in byPref.entries) {
        final list = e.value.toList()
          ..sort((a, b) {
            final ae = warningLevelRank(a);
            final be = warningLevelRank(b);
            return ae != be ? ae.compareTo(be) : a.compareTo(b);
          });
        result[e.key] = list;
      }
      final advResult = <String, List<String>>{};
      for (final e in advByPref.entries) {
        advResult[e.key] = e.value.toList()..sort();
      }
      if (mounted) {
        setState(() {
          _warnings = result;
          _advisories = advResult;
          _warningOffices = officesByPref;
          _advisoryOffices = advOfficesByPref;
          _warningsAt = DateTime.now();
          _warningStale = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      // 前回取得できていれば、その内容を残したまま「更新できず」を知らせる
      setState(() {
        if (_warnings == null) {
          _warningError = context.l10n.bosaiFetchFailedPull;
        } else {
          _warningStale = true;
        }
      });
    }
  }

  // ---- 現在地の警報・注意報（気象警報タブの先頭のカード）----

  HereWarningStatus _hereStatus = HereWarningStatus.loading;
  MuniWarnings? _hereWarnings;

  /// 現在地の市区町村（JIS 5桁）と、それを求めた位置。位置が 1km 以上動くまで逆ジオコーダを呼び直さない
  String? _hereMuni;
  (double, double)? _herePos;
  bool _hereLoading = false;

  /// 現在地の市区町村に発表中の警報・注意報を取る。位置情報の許可は新たに求めない。
  /// 失敗しても前回の内容があれば残す（取得中に「発表なし」に見せない）
  Future<void> _loadHereWarnings() async {
    if (_hereLoading) return;
    _hereLoading = true;
    try {
      final pos = await _lastKnownLocation();
      if (!mounted) return;
      if (pos == null) {
        setState(() {
          _hereStatus = HereWarningStatus.noLocation;
          _hereWarnings = null;
        });
        return;
      }
      final prev = _herePos;
      if (_hereMuni == null ||
          prev == null ||
          distanceMeters(prev.$1, prev.$2, pos.$1, pos.$2) > 1000) {
        final muni = await ViewerArea().municipalityOf(pos.$1, pos.$2);
        if (!mounted) return;
        if (muni == null) {
          if (_hereWarnings == null) {
            setState(() => _hereStatus = HereWarningStatus.unavailable);
          }
          return;
        }
        if (muni != _hereMuni) _hereWarnings = null;
        _hereMuni = muni;
        _herePos = pos;
      }
      await MunicipalityNames.load().catchError((_) {});
      final w = await MuniWarnings.fetchForMunicipality(_hereMuni!,
          maxAge: _staleAfter);
      if (!mounted) return;
      setState(() {
        if (w != null) {
          _hereWarnings = w;
          _hereStatus = HereWarningStatus.ready;
        } else if (_hereWarnings == null) {
          _hereStatus = HereWarningStatus.unavailable;
        }
      });
    } finally {
      _hereLoading = false;
    }
  }

  Widget _hereWarningCard() {
    final muni = _hereMuni;
    final pos = _herePos;
    final place = muni == null ? '' : municipalityNameOf(muni);
    return HereWarningCard(
      status: _hereStatus,
      warnings: _hereWarnings,
      placeName: place,
      onTap: pos == null
          ? null
          : () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => NearbyCamerasScreen(
                    app: widget.app,
                    title: context.l10n.bosaiNearbyCamerasTitle(place),
                    lat: pos.$1,
                    lng: pos.$2,
                  ))),
    );
  }

  /// 警報マップの取得（キャッシュ無効化つき。1回だけ再試行する）
  Future<http.Response> _getWarningMap() async {
    Object? lastError;
    for (var i = 0; i < 2; i++) {
      try {
        final resp = await http.get(
          Uri.parse('${BosaiScreen.warningMapUrl}'
              '?_=${DateTime.now().millisecondsSinceEpoch}'),
          headers: {'Cache-Control': 'no-cache'},
        ).timeout(const Duration(seconds: 20));
        if (resp.statusCode != 200) throw Exception('HTTP ${resp.statusCode}');
        return resp;
      } catch (e) {
        // 待たずに1回だけ即再試行する（タイムアウト時点で十分な時間が経っており、
        // ここで待つと画面破棄後にタイマーが残る）
        lastError = e;
      }
    }
    throw Exception(lastError);
  }

  /// 環境省の熱中症警戒アラート（最新の発表回）。運用期間外・取得失敗は null
  HeatAlertReport? _heat;

  /// 当日・翌日いずれかで発表中の都道府県（重い順）
  List<HeatAlertPref> _heatPrefs = const [];

  /// 熱中症タブを開いたとき、近くの地点の暑さ指数を取りに行く
  void _onTabChanged() {
    if (_tabs.index != 2 || _tabs.indexIsChanging) return;
    if (AmedasSnow.isSeason(HeatAlerts.nowJstNaive())) {
      _loadSnow();
    } else {
      _loadWbgt();
    }
  }

  // ---- 積雪（冬季。熱中症の運用期間外に3番目のタブを入れ替える）----

  /// アメダス積雪深の最新10分値。冬季外・取得失敗は null
  SnowReport? _snow;
  bool _snowFailed = false;
  bool _snowLoading = false;

  /// 現在地に近い観測点（距離順）。null は未取得、空は位置不明
  List<(SnowStation, double)>? _snowNearby;
  bool _snowNoLocation = false;

  /// 近くの観測点を選び直すための現在地（最終既知位置）
  (double, double)? _snowHere;

  /// 近くの観測点の候補（アメダス＋外部点）
  List<SnowStation> _snowStations = const [];

  /// 川の防災情報の観測所の積雪深（観測所コード→cm）。キーがあって値が null なら欠測・失敗。
  /// 近くの観測点に出る観測所の分だけ、タブを開いたとき端末が直接取る
  final Map<String, int?> _kawabouDepth = {};
  final Set<String> _kawabouLoading = {};

  /// 近くの観測点のうち川の防災情報の観測所の値を取る（最大3件。取得は KawabouSnow 側で30分控え）
  void _loadKawabouNearby() {
    for (final e in _snowNearby ?? const <(SnowStation, double)>[]) {
      final st = e.$1;
      if (st.sourceId != KawabouSnow.sourceId) continue;
      final code = KawabouSnow.obsFcdOf(st);
      if (!_kawabouLoading.add(code)) continue;
      KawabouSnow.fetchDepth(code).then((d) {
        _kawabouLoading.remove(code);
        if (!mounted) return;
        setState(() => _kawabouDepth[code] = d);
      });
    }
  }

  /// 積雪を取得する（冬季のみ）。同じ観測時刻のあいだは AmedasSnow 側で
  /// 再取得しない。失敗は前回の内容を残して静かに諦める
  Future<void> _loadSnow() async {
    final now = HeatAlerts.nowJstNaive();
    if (!AmedasSnow.isSeason(now)) {
      if (mounted && _snow != null) setState(() => _snow = null);
      return;
    }
    if (_snowLoading) return;
    _snowLoading = true;
    try {
      // 市区町村名の表（じゃらん導線と共用のアセット）を先に読んでおく
      await MunicipalityNames.load();
      // アメダスと道路管理者の観測点を並列に取る。片方が失敗してももう片方で表示する
      final results = await Future.wait<Object?>(
          [AmedasSnow.fetch(), SnowPoints.fetch()]);
      if (!mounted) return;
      final amedas = results[0] as SnowReport?;
      final ext = results[1] as SnowPointsDoc?;
      final report = SnowPoints.merge(amedas, ext);
      final amedasStations = await AmedasSnow.loadStations();
      final kawabouStations = await KawabouSnow.loadStations();
      if (!mounted) return;
      setState(() {
        if (report != null) _snow = report;
        _snowFailed = report == null && _snow == null;
      });
      _snowStations = [
        ...SnowPoints.allStations(amedasStations, ext),
        ...kawabouStations,
      ];
      if (_snowHere == null && !_snowNoLocation) {
        final here = await _lastKnownLocation();
        if (!mounted) return;
        if (here == null) {
          setState(() => _snowNoLocation = true);
        } else {
          _snowHere = (here.$1, here.$2);
        }
      }
      final here = _snowHere;
      if (here != null) {
        setState(() => _snowNearby =
            AmedasSnow.nearest(_snowStations, here.$1, here.$2));
        _loadKawabouNearby();
      }
    } finally {
      _snowLoading = false;
    }
  }

  /// 現在地に近い暑さ指数の地点（距離順）と取得結果。null は未取得
  List<(WbgtPoint, double, WbgtPointData)>? _wbgtNearby;

  /// 現在地が取れなかった（位置情報未許可・最終既知位置なし）
  bool _wbgtNoLocation = false;

  /// 地点マスタまたは全地点の取得に失敗した
  bool _wbgtFailed = false;
  bool _wbgtLoading = false;

  /// 位置情報の権限が既にあるときだけ、OSが保持する最終既知位置を返す。
  /// **ここでは新たに許可ダイアログを出さない**（地図画面の権限フローに任せる）
  static Future<(double, double)?> _lastKnownLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return null;
      }
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) return null;
      if (!last.latitude.isFinite || !last.longitude.isFinite) return null;
      return (last.latitude, last.longitude);
    } catch (_) {
      return null;
    }
  }

  /// 近くの地点の暑さ指数（環境省）。運用期間外は取得しない。
  /// 地点マスタは1セッション1回＋端末キャッシュ、実況・予測は同じ正時内は
  /// 再取得しない（Wbgt側）。失敗は静かにカード内の文言で示す
  Future<void> _loadWbgt() async {
    final now = HeatAlerts.nowJstNaive();
    if (!HeatAlerts.isInSeason(now) || _wbgtLoading) return;
    _wbgtLoading = true;
    try {
      final here = await _lastKnownLocation();
      if (!mounted) return;
      if (here == null) {
        setState(() {
          _wbgtNoLocation = true;
          _wbgtFailed = false;
        });
        return;
      }
      final master = await Wbgt.loadMaster(now: now);
      final near = Wbgt.nearest(master, here.$1, here.$2);
      if (near.isEmpty) {
        if (mounted) {
          setState(() {
            _wbgtNoLocation = false;
            _wbgtFailed = true;
          });
        }
        return;
      }
      final datas = await Future.wait(
          near.map((e) => Wbgt.fetchPoint(e.$1, now: now)));
      if (!mounted) return;
      setState(() {
        _wbgtNoLocation = false;
        _wbgtFailed = false;
        _wbgtNearby = [
          for (var i = 0; i < near.length; i++)
            (near[i].$1, near[i].$2, datas[i]),
        ];
      });
    } catch (_) {
      if (mounted && _wbgtNearby == null) {
        setState(() {
          _wbgtNoLocation = false;
          _wbgtFailed = true;
        });
      }
    } finally {
      _wbgtLoading = false;
    }
  }

  /// 熱中症警戒情報を取得する。運用期間（4/22〜10/21）外は取得もしない。
  /// 取得失敗は前回の内容を残して静かに諦める（気象警報の表示は妨げない）
  Future<void> _loadHeat() async {
    final now = HeatAlerts.nowJstNaive();
    if (!HeatAlerts.isInSeason(now)) {
      if (mounted && (_heat != null || _heatPrefs.isNotEmpty)) {
        setState(() {
          _heat = null;
          _heatPrefs = const [];
        });
      }
      // 冬季は同じ枠で積雪を出す
      unawaited(_loadSnow());
      return;
    }
    // 熱中症タブを表示中なら近くの暑さ指数も同じタイミングで更新する
    if (_tabs.index == 2) unawaited(_loadWbgt());
    final report = await HeatAlerts.fetch(now: now);
    if (!mounted || report == null) return;
    final list = HeatAlerts.byPrefecture(report,
        today: DateTime(now.year, now.month, now.day),
        prefNames: prefectureNames);
    setState(() {
      _heat = report;
      _heatPrefs = list;
    });
  }

  // "+37.5+137.2-10000/" 形式の震源座標をパースする
  static final _codRe = RegExp(r'^([+-][\d.]+)([+-][\d.]+)');

  Future<void> _load() async {
    setState(() {
      _quakes = null;
      _error = null;
    });
    try {
      final resp = await http.get(
        Uri.parse('${BosaiScreen.quakeListUrl}'
            '?_=${DateTime.now().millisecondsSinceEpoch}'),
        headers: {'Cache-Control': 'no-cache'},
      ).timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) {
        throw Exception('HTTP ${resp.statusCode}');
      }
      final entries = (jsonDecode(utf8.decode(resp.bodyBytes)) as List)
          .cast<Map<String, dynamic>>();
      // 表示文言の解決はここで1回だけ（initState から呼ばれるため、
      // 最初の await より後で context を触る）
      if (!mounted) return;
      final l10n = context.l10n;
      // 市区町村別震度（int配列）。同一eidの複数報は市区町村ごとに最大震度を採る。
      // 追加のネットワークアクセスは無し（この list.json の未使用フィールド）
      final muniByEid = buildQuakeMuniIntensities(entries);
      final since = DateTime.now().subtract(const Duration(hours: 72));
      final seen = <String>{};
      final quakes = <_Quake>[];
      // 津波予報・警報（直近72時間）を先に取り込む
      try {
        final tresp = await http
            .get(Uri.parse(BosaiScreen.tsunamiListUrl))
            .timeout(const Duration(seconds: 15));
        if (tresp.statusCode == 200) {
          // 地震ごとの最新報のうち、いま効力のあるものだけ（終わった津波予報を先頭に残さない）
          final latest = latestByEvent(
              (jsonDecode(utf8.decode(tresp.bodyBytes)) as List).cast<Map<String, dynamic>>());
          final now = DateTime.now();
          final active = <Map<String, dynamic>>[];
          for (final t in latest.values) {
            DateTime? until;
            if (t.forecastOnly && t.json.isNotEmpty) {
              try {
                final r = await http
                    .get(Uri.parse('https://www.jma.go.jp/bosai/tsunami/data/${t.json}'))
                    .timeout(const Duration(seconds: 10));
                if (r.statusCode == 200) {
                  until = validUntilOf(jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);
                }
              } catch (_) {}
            }
            if (isTsunamiActive(t, now, validUntil: until)) active.add(t.raw);
          }
          if (!mounted) return;
          for (final e in active) {
            final at = DateTime.tryParse(e['at'] as String? ?? '');
            final cod = _codRe.firstMatch(e['cod'] as String? ?? '');
            final eid = 'tsunami-${e['eid']}';
            if (at == null || cod == null || at.isBefore(since)) continue;
            if (!seen.add(eid)) continue;
            quakes.add(_Quake(
              place: '【${e['ttl'] ?? l10n.bosaiTsunamiInfo}】${e['anm'] ?? ''}',
              magnitude: e['mag'] as String? ?? '-',
              maxIntensity: _tsunamiIntensityMark,
              at: at,
              lat: double.parse(cod.group(1)!),
              lng: double.parse(cod.group(2)!),
              isTsunami: true,
              tsunamiEntry: e,
            ));
          }
        }
      } catch (_) {
        // 津波リストが取れなくても地震は表示する
      }
      for (final e in entries) {
        final at = DateTime.tryParse(e['at'] as String? ?? '');
        final cod = _codRe.firstMatch(e['cod'] as String? ?? '');
        final maxi = e['maxi'] as String? ?? '';
        final eid = e['eid'] as String? ?? '';
        if (at == null || cod == null || maxi.isEmpty) continue;
        if (at.isBefore(since)) continue;
        if (!seen.add(eid)) continue; // 同一地震の続報をまとめる
        quakes.add(_Quake(
          place: e['anm'] as String? ?? l10n.bosaiUnknownPlace,
          magnitude: e['mag'] as String? ?? '-',
          maxIntensity: maxi,
          at: at,
          lat: double.parse(cod.group(1)!),
          lng: double.parse(cod.group(2)!),
          munis: sortMuniIntensities(muniByEid[eid] ?? const {}),
          eid: eid,
        ));
      }
      // 震度の大きい順 → 新しい順
      // 新しい順（津波情報のみ最優先）。震度の大小はバッジ色で判別できる
      quakes.sort((a, b) {
        if (a.isTsunami != b.isTsunami) return a.isTsunami ? -1 : 1;
        return b.at.compareTo(a.at);
      });
      if (mounted) {
        setState(() {
          _quakes = quakes.take(30).toList();
          _fetchedAt = DateTime.now();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = context.l10n.bosaiFetchFailedDetail('$e'));
      }
    }
  }

  static int _intensityRank(String maxi) => switch (maxi) {
        '7' => 9,
        '6+' => 8,
        '6-' => 7,
        '5+' => 6,
        '5-' => 5,
        _ => int.tryParse(maxi) ?? 0,
      };

  static Color _intensityColor(String maxi) {
    if (maxi == _tsunamiIntensityMark) return const Color(0xFF1E6FD9);
    return switch (_intensityRank(maxi)) {
      >= 5 => const Color(0xFFD93025),
      >= 3 => const Color(0xFFF29900),
      _ => const Color(0xFF616E7C),
    };
  }

  String _when(DateTime at) => formatQuakeWhen(context.l10n, at);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.bosaiTitle),
          actions: [
            IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  _load();
                  _loadWarnings();
                  _loadHeat();
                }),
          ],
          bottom: TabBar(controller: _tabs, tabs: [
            Tab(text: context.l10n.bosaiTabQuake),
            Tab(text: context.l10n.bosaiTabWarning),
            Tab(
                text: AmedasSnow.isSeason(HeatAlerts.nowJstNaive())
                    ? context.l10n.bosaiTabSnow
                    : context.l10n.bosaiTabHeat),
          ]),
        ),
        body: TabBarView(controller: _tabs, children: [
          _buildQuakeTab(),
          _buildWarningTab(),
          _buildHeatTab(),
        ]),
    );
  }

  /// 地震をタップしたときの遷移。市区町村別震度があり、かつコードに
  /// 一致するカメラが1台でもあれば市区町村一覧へ。無ければ（震度速報のみ／
  /// 市町村合併等でコードがずれている）従来どおり震源周辺の距離検索へ。
  void _openQuake(BuildContext context, _Quake q) {
    final l10n = context.l10n;
    // 津波は震源（沖合）の周辺ではなく、対象区域の海岸に近いカメラを出す
    final entry = q.tsunamiEntry;
    if (entry != null) {
      Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => TsunamiCamerasScreen(app: widget.app, entry: entry)));
      return;
    }
    final route = canUseMuniNavigation(
            widget.app.repository.displayableCameras(), q.munis)
        ? MaterialPageRoute<void>(
            builder: (_) => QuakeMuniListScreen(
              app: widget.app,
              title: l10n.bosaiQuakeIntensityTitle(q.place),
              place: q.place,
              munis: q.munis,
              lat: q.lat,
              lng: q.lng,
            ),
          )
        : MaterialPageRoute<void>(
            builder: (_) => NearbyCamerasScreen(
              app: widget.app,
              title: l10n.bosaiNearbyCamerasTitle(q.place),
              lat: q.lat,
              lng: q.lng,
            ),
          );
    Navigator.of(context).push(route);
  }

  Widget _buildQuakeTab() {
    final l10n = context.l10n;
    // 再読み込みで _quakes が null に戻っても、表示中の一覧の遅延ビルドが落ちないよう
    // この build の時点の一覧を使う（Crashlytics: Null check operator、2026-11）
    final quakes = _quakes;
    return _error != null
          ? Center(child: Text(_error!))
          : quakes == null
              ? const Center(child: CircularProgressIndicator())
              : quakes.isEmpty
                  ? Center(child: Text(l10n.bosaiQuakeEmpty))
                  : ListView.separated(
                      itemCount: quakes.length + 1,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        // 出典・操作のヒントは一覧の最下部（2026-11-08 ユーザー要望）
                        if (i == quakes.length) {
                          final t = _fetchedAt;
                          final ts = t == null
                              ? ''
                              : l10n.bosaiQuakeAsOf(
                                  '${t.hour.toString().padLeft(2, '0')}'
                                  ':${t.minute.toString().padLeft(2, '0')}');
                          return Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              l10n.bosaiQuakeNote(ts),
                              style: TextStyle(
                                  fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
                            ),
                          );
                        }
                        final q = quakes[i];
                        return ListTile(
                          leading: Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _intensityColor(q.maxIntensity),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                                q.isTsunami
                                    ? l10n.bosaiBadgeTsunami
                                    : l10n.bosaiBadgeIntensity(
                                        intensityLabelOf(l10n, q.maxIntensity)),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    height: 1.2)),
                          ),
                          title: Text(q.place),
                          subtitle: Text(
                              [
                                'M${q.magnitude}',
                                _when(q.at),
                                if (q.munis.isNotEmpty)
                                  l10n.bosaiMuniObserved(q.munis.length),
                              ].join(' · '),
                              style: const TextStyle(fontSize: 12)),
                          trailing: q.eid.isEmpty
                              ? const Icon(Icons.chevron_right)
                              : IconButton(
                                  key: Key('bosai_quake_map_${q.eid}'),
                                  tooltip: l10n.bosaiQuakeShowMap,
                                  icon: const Icon(Icons.map_outlined),
                                  onPressed: () {
                                    widget.app.navigationRequest.value = null;
                                    widget.app.navigationRequest.value = 'map/quake/${q.eid}';
                                  },
                                ),
                          onTap: () => _openQuake(context, q),
                        );
                      },
                    );
  }

  /// 台風情報と指定河川洪水予報。警報の取得とは独立に走らせ、失敗しても
  /// 警報表示に影響させない（台風は無いのが普通、洪水予報は無ければ空）
  Future<void> _loadTyphoonAndFlood() async {
    final results = await Future.wait<Object?>([
      JmaTyphoon.fetchAll(),
      JmaFlood.fetch(),
    ]);
    if (!mounted) return;
    setState(() {
      _typhoons = (results[0] as List<Typhoon>?) ?? const [];
      final f = results[1] as List<FloodForecast>?;
      if (f != null) _floods = f; // 取得失敗時は前回値を保つ
    });
  }

  /// 気象警報タブの先頭に差し込む台風カードと洪水予報一覧
  List<Widget> _extraSections() => [
        for (final t in _typhoons) _typhoonCard(t),
        if (_floods != null && _floods!.isNotEmpty) _floodSection(_floods!),
      ];

  static String _hhmm(DateTime utc) {
    final j = toJstWallClock(utc.toUtc());
    return '${j.hour.toString().padLeft(2, '0')}:${j.minute.toString().padLeft(2, '0')}';
  }

  /// 「9/20 21:50」。洪水予報は前日の発表が翌日まで残るので月日を付ける（2026-09-21 要望）
  static String _mdHm(DateTime utc) {
    final j = toJstWallClock(utc.toUtc());
    return '${j.month}/${j.day} ${_hhmm(utc)}';
  }

  /// 台風が接近する地点（実況と各予報時刻）のうち、予報円＋暴風域の範囲に
  /// カメラが1台でもあるもの。多くても先頭2件
  List<(TyphoonPoint, double)> _approachPoints(Typhoon t) {
    final cams = widget.app.repository.displayableCameras();
    final out = <(TyphoonPoint, double)>[];
    for (final p in t.points) {
      final radius = (p.probabilityRadiusM ?? 0) +
          ((p.stormRadiusKm ?? p.galeRadiusKm ?? 100) * 1000);
      final r = radius.clamp(50000.0, 500000.0);
      final hit = cams.any((c) =>
          c.hasLocation &&
          distanceMeters(p.center.latitude, p.center.longitude, c.lat!, c.lng!) <= r);
      if (hit) out.add((p, r));
      if (out.length >= 2) break;
    }
    return out;
  }

  Widget _typhoonCard(Typhoon t) {
    final l10n = context.l10n;
    final a = t.analysis;
    final name = typhoonNameOf(l10n, t);
    final intensity = typhoonIntensityOf(l10n, a.intensity);
    final approach = _approachPoints(t);
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      color: tintedSurface(context, const Color(0xFFFFF3E0)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.cyclone, color: Color(0xFFD32F2F)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                intensity.isEmpty ? name : '$name（$intensity）',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ]),
          const SizedBox(height: 4),
          Text(
            l10n.bosaiTyphoonNow(
              a.location.isEmpty ? '-' : a.location,
              a.pressureHpa?.toString() ?? '-',
              a.maxWindMs?.round().toString() ?? '-',
            ),
            style: const TextStyle(fontSize: 12),
          ),
          Text(
            l10n.bosaiTyphoonMoving(
              a.course.isEmpty ? '-' : a.course,
              a.speedKmh?.round().toString() ?? '-',
              _hhmm(a.validAt),
            ),
            style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          Wrap(spacing: 4, children: [
            TextButton.icon(
              onPressed: () {
                widget.app.navigationRequest.value = null;
                widget.app.navigationRequest.value = 'map/typhoon/${t.id}';
              },
              icon: const Icon(Icons.map_outlined, size: 18),
              label: Text(l10n.bosaiTyphoonShowMap),
            ),
            for (final (p, r) in approach)
              TextButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => NearbyCamerasScreen(
                          app: widget.app,
                          title: p.isAnalysis
                              ? l10n.bosaiTyphoonCamerasNow
                              : l10n.bosaiTyphoonCamerasTitle(name, p.hours),
                          lat: p.center.latitude,
                          lng: p.center.longitude,
                          radiusMeters: r,
                          limit: 150,
                        ))),
                icon: const Icon(Icons.videocam_outlined, size: 18),
                label: Text(p.isAnalysis
                    ? l10n.bosaiTyphoonCamerasNow
                    : l10n.bosaiTyphoonCamerasAt(p.hours)),
              ),
          ]),
          Text(JmaTyphoon.attribution,
              style: TextStyle(fontSize: 9, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ]),
      ),
    );
  }

  Widget _floodSection(List<FloodForecast> floods) {
    final l10n = context.l10n;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
        child: Text(l10n.bosaiFloodSectionTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ),
      for (final f in floods)
        ListTile(
          dense: true,
          leading: Container(
            width: 44,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: f.level.color,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(l10n.bosaiFloodLevel(f.level.level),
                style: TextStyle(
                    color: f.level == FloodLevel.caution
                        ? Colors.black87
                        : Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold)),
          ),
          title: Text(f.riverName),
          subtitle: Text(
            [
              floodKindNameOf(l10n, f.level),
              l10n.bosaiFloodIssuedAt(_mdHm(f.reportAt)),
              for (final pref in f.prefectures.take(3))
                if (prefectureNames.containsKey(pref)) prefectureNameOf(l10n, pref),
            ].join(' · '),
            style: const TextStyle(fontSize: 11),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => RiverCamerasScreen(app: widget.app, forecast: f))),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
        child: Text(JmaFlood.attribution,
            style: TextStyle(fontSize: 9, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ),
      const Divider(height: 1),
    ]);
  }

  /// 最終取得時刻と、更新できなかったときの注記（前回値を表示中の目印）
  Widget? _warningFreshnessBar() {
    final t = _warningsAt;
    if (t == null) return null;
    String two(int v) => v.toString().padLeft(2, '0');
    final at = t.toLocal();
    final l10n = context.l10n;
    final hhmm = '${two(at.hour)}:${two(at.minute)}';
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      color: _warningStale
          ? tintedSurface(context, const Color(0xFFFFF3CD))
          : Colors.transparent,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Text(
        _warningStale
            ? l10n.bosaiWarningStaleAt(hhmm)
            : l10n.bosaiWarningAsOf(hhmm),
        style: TextStyle(
            fontSize: 11,
            color: _warningStale
                ? (dark ? const Color(0xFFE0C070) : const Color(0xFF8A6D3B))
                : Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }

  Widget _buildWarningTab() {
    if (_warningError != null) return Center(child: Text(_warningError!));
    if (_warnings == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_warnings!.isEmpty && (_advisories?.isEmpty ?? true)) {
      return ListView(children: [
        _hereWarningCard(),
        ..._extraSections(),
        const SizedBox(height: 72),
        Center(child: Text(context.l10n.bosaiNoWarnings)),
        const SizedBox(height: 24),
        _stockpileLink(),
        _xAccountsLink(),
        _warningNote(),
      ]);
    }
    final prefs = _warnings!.keys.toList()
      ..sort((a, b) {
        final ae =
            _warnings![a]!.map(warningLevelRank).reduce((x, y) => x < y ? x : y);
        final be =
            _warnings![b]!.map(warningLevelRank).reduce((x, y) => x < y ? x : y);
        return ae != be ? ae.compareTo(be) : a.compareTo(b);
      });
    final advPrefs = (_advisories ?? const {}).keys.toList()..sort();
    return ListView.separated(
      // 末尾は 備蓄チェックリスト → X アカウント → 出典の注記
      // （出典は最下部に置く。2026-11-08 ユーザー要望）
      itemCount: prefs.length + 5,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        if (i == prefs.length + 4) return _warningNote();
        if (i == prefs.length + 3) return _xAccountsLink();
        if (i == prefs.length + 2) return _stockpileLink();
        if (i == 0) {
          final bar = _warningFreshnessBar();
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ?bar,
            _hereWarningCard(),
            ..._extraSections(),
          ]);
        }
        if (i == prefs.length + 1) {
          if (advPrefs.isEmpty) return const SizedBox.shrink();
          return ExpansionTile(
            leading: const Icon(Icons.info_outline, color: Color(0xFF616E7C)),
            title: Text(context.l10n.bosaiAdvisoryRegions(advPrefs.length)),
            children: [
              for (final pref in advPrefs)
                ListTile(
                  dense: true,
                  title: Text(prefectureNameOf(context.l10n, pref)),
                  subtitle: Text(
                      _advisories![pref]!
                          .map((c) => advisoryNameOf(context.l10n, c) ?? c)
                          .join('・'),
                      style: const TextStyle(fontSize: 12)),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => WarningMuniListScreen(
                          app: widget.app,
                          pref: pref,
                          title: context.l10n.bosaiAdvisoryAreasTitle(
                              prefectureNameOf(context.l10n, pref)),
                          offices: _advisoryOffices[pref] ?? const {},
                          isAdvisory: true))),
                ),
            ],
          );
        }
        final pref = prefs[i - 1];
        final codes = _warnings![pref]!;
        final topColor = codes
            .map(warningLevelColor)
            .firstWhere((_) => true, orElse: () => const Color(0xFFF29900));
        final emergency = codes.any(emergencyCodes.contains);
        final prefName = prefectureNameOf(context.l10n, pref);
        return ListTile(
          leading: Icon(
            emergency ? Icons.warning : Icons.warning_amber_outlined,
            color: topColor,
          ),
          title: Text(prefName),
          subtitle: Wrap(spacing: 4, runSpacing: 2, children: [
            for (final c in codes)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: warningLevelColor(c),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(warningNameOf(context.l10n, c) ?? c,
                    style:
                        const TextStyle(color: Colors.white, fontSize: 11)),
              ),
          ]),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => WarningMuniListScreen(
                  app: widget.app,
                  pref: pref,
                  title: context.l10n.bosaiWarningAreasTitle(prefName),
                  offices: _warningOffices[pref] ?? const {}))),
        );
      },
    );
  }

  /// 気象警報タブ最下部の出典の注記（警報が無いときは注意報の案内を兼ねる）
  Widget _warningNote() => Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
        child: Text(
          (_warnings?.isEmpty ?? true)
              ? context.l10n.bosaiWarningNoteNone
              : context.l10n.bosaiWarningNote,
          style: TextStyle(
              fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      );

  /// 気象警報タブ最下部の控えめな導線（防災の備え＝備蓄チェックリスト）
  Widget _stockpileLink() => Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
        child: TextButton.icon(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => StockpileScreen(app: widget.app))),
          icon: const Icon(Icons.inventory_2_outlined, size: 18),
          label: Text(context.l10n.stockpileBosaiLink,
              style: const TextStyle(fontSize: 12)),
        ),
      );

  /// 自治体・国の機関の災害情報 X アカウント一覧への導線（外部リンクのみ）
  Widget _xAccountsLink() => Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
        child: TextButton.icon(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const XAccountsScreen())),
          icon: const Icon(Icons.campaign_outlined, size: 18),
          label: Text(context.l10n.xAccountsBosaiLink,
              style: const TextStyle(fontSize: 12)),
        ),
      );

  /// 熱中症警戒情報（環境省）の都道府県一覧。運用期間外・発表無しは何も出さない。
  /// 規約により「出典：環境省熱中症予防情報サイト」と参考情報である旨を必ず併記する
  /// 熱中症タブ（環境省 熱中症警戒情報）。運用期間（4/22〜10/21）外はその旨を表示
  Widget _buildHeatTab() {
    final l10n = context.l10n;
    final now = HeatAlerts.nowJstNaive();
    // 熱中症警戒情報の運用期間外（10/22〜4/21）は積雪に入れ替える
    if (!HeatAlerts.isInSeason(now)) return _buildSnowTab();
    final list = _heatPrefs;
    final at = _heat?.reportAt;
    final when = at == null
        ? ''
        : l10n.bosaiHeatReportAt(
            at.month, at.day, at.hour.toString().padLeft(2, '0'));
    final header = Padding(
      padding: const EdgeInsets.all(12),
      // 出典表記（HeatAlerts.attribution）は規約により日本語のまま併記する
      child: Text(
        '${HeatAlerts.attribution}$when\n${l10n.heatAlertDisclaimer}'
        '${list.isEmpty ? '' : '\n${l10n.bosaiHeatTapHint}'}',
        style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
    // 「近くの地点の暑さ指数」カードを先頭に、出典は最下部（2026-11-08 ユーザー要望）
    final top = _buildWbgtCard(now);
    if (list.isEmpty) {
      return ListView(children: [
        top,
        Padding(
          padding: const EdgeInsets.all(24),
          child: Center(child: Text(l10n.bosaiHeatNone)),
        ),
        header,
      ]);
    }
    return ListView.separated(
      itemCount: list.length + 2,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        if (i == 0) return top;
        if (i == list.length + 1) return header;
        final p = list[i - 1];
        final prefName = prefectureNameOf(l10n, p.prefCode);
        return ListTile(
          leading: Icon(Icons.thermostat, color: heatLevelColor(p.top)),
          title: Text(prefName),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(spacing: 4, runSpacing: 2, children: [
                if (p.today.isAlert)
                  _heatBadge(l10n, l10n.bosaiHeatToday, p.today),
                if (p.tomorrow.isAlert)
                  _heatBadge(l10n, l10n.bosaiHeatTomorrow, p.tomorrow),
              ]),
              if (p.areas.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(p.areas.join('・'),
                      style: const TextStyle(fontSize: 11)),
                ),
            ],
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => PrefCamerasScreen(
                  app: widget.app,
                  pref: p.prefCode,
                  title: l10n.bosaiHeatPrefCamerasTitle(prefName)))),
        );
      },
    );
  }

  /// 積雪タブ（冬季）。近くの観測点カード → 積雪のある都道府県（最深の深い順）
  /// → 出典・観測時刻の注記（最下部。2026-11-08 ユーザー要望）。都道府県を開くと市区町村＞観測点
  Widget _buildSnowTab() {
    final l10n = context.l10n;
    final report = _snow;
    final at = report?.observedAt;
    final when = at == null
        ? ''
        : l10n.bosaiSnowObservedAt(at.month, at.day,
            at.hour.toString().padLeft(2, '0'),
            at.minute.toString().padLeft(2, '0'));
    final prefs = report?.byPrefecture() ?? const <SnowPrefecture>[];
    // 近くのカードに川の防災情報の観測所が出ているときだけ出典に加える
    final kawabouShown = (_snowNearby ?? const <(SnowStation, double)>[])
        .any((e) => e.$1.sourceId == KawabouSnow.sourceId);
    final attribution =
        SnowPoints.attributionText(report?.externalSources ?? const []);
    final header = Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        '${kawabouShown ? '$attribution、${KawabouSnow.attributionName}' : attribution}$when\n${l10n.bosaiSnowDisclaimer}'
        '${prefs.isEmpty ? '' : '\n${l10n.bosaiSnowTapHint}'}',
        style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
    final top = _buildSnowNearbyCard();
    if (prefs.isEmpty) {
      final Widget body;
      if (report == null && !_snowFailed) {
        body = const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        );
      } else {
        body = Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
              child: Text(
                  report == null ? l10n.bosaiSnowUnavailable : l10n.bosaiSnowNone,
                  textAlign: TextAlign.center)),
        );
      }
      return ListView(children: [top, body, header]);
    }
    return ListView.separated(
      itemCount: prefs.length + 2,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        if (i == 0) return top;
        if (i == prefs.length + 1) return header;
        final p = prefs[i - 1];
        final prefName = prefectureNameOf(l10n, p.prefCode);
        return ListTile(
          leading: Icon(Icons.ac_unit, color: snowDepthColor(p.maxDepth)),
          title: Text(prefName),
          subtitle: Text(l10n.bosaiSnowPrefSummary(
              p.maxDepth, p.deepest.station.name, p.stationCount)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => SnowPrefectureScreen(
                  app: widget.app,
                  title: prefName,
                  data: p,
                  sources: report?.externalSources ?? const []))),
        );
      },
    );
  }

  /// 近くの観測点の積雪カード。現在地が取れる場合は最寄り3地点
  Widget _buildSnowNearbyCard() {
    final l10n = context.l10n;
    final grey = TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant);
    final near = _snowNearby;
    Widget body;
    if (_snowNoLocation) {
      body = Text(l10n.mapLocationFailed, style: grey);
    } else if (near == null) {
      body = const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    } else {
      final byId = {
        for (final o in _snow?.observations ?? const <SnowObs>[])
          o.station.id: o
      };
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, e) in near.indexed) ...[
            if (i > 0) const Divider(height: 12),
            _snowPointRow(e.$1, e.$2, byId[e.$1.id]),
          ],
        ],
      );
    }
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.ac_unit, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
              const SizedBox(width: 4),
              Expanded(
                child: Text(l10n.bosaiSnowNearbyTitle,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.bold)),
              ),
            ]),
            const SizedBox(height: 6),
            body,
          ],
        ),
      ),
    );
  }

  /// 1観測点分（観測所名・距離／積雪深・24時間降雪）。積雪が無ければその旨
  Widget _snowPointRow(SnowStation s, double distance, SnowObs? o) {
    final grey = TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant);
    return InkWell(
      key: ValueKey('snow_point_${s.sourceId ?? 'amedas'}_${s.id}'),
      onTap: () => openSnowStationCameras(context, widget.app, s),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: _snowPointRowBody(s, distance, o, grey),
      ),
    );
  }

  Widget _snowPointRowBody(
      SnowStation s, double distance, SnowObs? o, TextStyle grey) {
    final l10n = context.l10n;
    return Row(children: [
      Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(s.name,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.bold)),
            if (s.source != null) ...[
              const SizedBox(width: 4),
              Text(s.source!, style: grey),
            ],
            const SizedBox(width: 6),
            Text(l10n.bosaiApproxDistance(Wbgt.formatDistance(distance)),
                style: grey),
            const SizedBox(width: 6),
            Expanded(
                child: Text(municipalityNameOf(s.municipality),
                    style: grey, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
      const SizedBox(width: 8),
      if (s.sourceId == KawabouSnow.sourceId)
        _kawabouValue(s, grey)
      else if (o == null)
        Text(l10n.bosaiSnowNoSnowAtPoint, style: grey)
      else
        snowDepthChip(context, l10n, o),
      const SizedBox(width: 6),
      Icon(Icons.videocam_outlined, size: 18, color: grey.color),
    ]);
  }

  /// 川の防災情報の観測所の値（取得中はインジケータ、欠測・失敗は「欠測」）
  Widget _kawabouValue(SnowStation s, TextStyle grey) {
    final l10n = context.l10n;
    final code = KawabouSnow.obsFcdOf(s);
    if (!_kawabouDepth.containsKey(code)) {
      return const SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(strokeWidth: 2));
    }
    final d = _kawabouDepth[code];
    if (d == null) return Text(l10n.bosaiSnowNoData, style: grey);
    if (d < 1) return Text(l10n.bosaiSnowNoSnowAtPoint, style: grey);
    return snowDepthChip(context, l10n, SnowObs(station: s, depth: d));
  }

  /// 近くの地点の暑さ指数（WBGT）カード。現在地が取れる場合は最寄り3地点
  Widget _buildWbgtCard(DateTime now) {
    final l10n = context.l10n;
    final grey = TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant);
    Widget body;
    if (_wbgtNoLocation) {
      body = Text(l10n.mapLocationFailed, style: grey);
    } else if (_wbgtNearby == null) {
      body = _wbgtFailed
          ? Text(l10n.bosaiWbgtUnavailable, style: grey)
          : const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, e) in _wbgtNearby!.indexed) ...[
            if (i > 0) const Divider(height: 12),
            _wbgtPointTile(e.$1, e.$2, e.$3, now),
          ],
        ],
      );
    }
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.device_thermostat,
                  size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
              const SizedBox(width: 4),
              Expanded(
                child: Text(l10n.bosaiWbgtCardTitle,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.bold)),
              ),
            ]),
            const SizedBox(height: 6),
            body,
            const SizedBox(height: 6),
            Text(Wbgt.attribution, style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  /// 1地点分（観測所名・所在地・距離／現在の実況値／今後の予測チップ）
  Widget _wbgtPointTile(
      WbgtPoint p, double distance, WbgtPointData d, DateTime now) {
    final l10n = context.l10n;
    final cur = d.current;
    final upcoming = Wbgt.upcoming(d.forecast, now);
    final grey = TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(p.name,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(width: 6),
            Text(l10n.bosaiApproxDistance(Wbgt.formatDistance(distance)),
                style: grey),
            const SizedBox(width: 6),
            Expanded(
                child: Text(p.address,
                    style: grey, overflow: TextOverflow.ellipsis)),
          ],
        ),
        const SizedBox(height: 4),
        if (d.failed)
          Text(l10n.bosaiWbgtUnavailable, style: grey)
        else ...[
          Row(children: [
            Text(l10n.bosaiWbgtNow, style: grey),
            const SizedBox(width: 6),
            if (cur == null)
              Text(l10n.bosaiWbgtNoCurrent, style: grey)
            else ...[
              _wbgtChip(cur, big: true),
              const SizedBox(width: 6),
              Text(
                  l10n.bosaiWbgtLevelAt(wbgtLevelLabelOf(l10n, cur.level),
                      _wbgtTimeLabel(l10n, cur.at, now)),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ],
          ]),
          if (upcoming.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(l10n.bosaiWbgtForecast, style: grey),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final (i, v) in upcoming.indexed) ...[
                      if (i > 0) const SizedBox(width: 3),
                      _wbgtChip(v, label: _wbgtTimeLabel(l10n, v.at, now)),
                    ],
                  ]),
                ),
              ),
            ]),
          ],
        ],
      ],
    );
  }

  /// 値を段階色で塗ったチップ。[label] があれば上段に時刻を出す
  Widget _wbgtChip(WbgtValue v, {String? label, bool big = false}) {
    final lv = v.level;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: big ? 8 : 5, vertical: 2),
      decoration: BoxDecoration(
        color: lv.color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (label != null)
          Text(label, style: TextStyle(fontSize: 9, color: lv.textColor)),
        Text(v.value.toStringAsFixed(1),
            style: TextStyle(
                fontSize: big ? 16 : 12,
                fontWeight: FontWeight.bold,
                color: lv.textColor)),
      ]),
    );
  }

  static String _wbgtTimeLabel(
          AppLocalizations l10n, DateTime t, DateTime now) =>
      wbgtTimeLabel(l10n, t, now);

  /// 「今日 熱中症警戒」等のバッジ（警報一覧のチップと同じ様式）
  Widget _heatBadge(
          AppLocalizations l10n, String day, HeatAlertLevel level) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          color: heatLevelColor(level),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text('$day ${heatAlertLabelOf(l10n, level)}',
            style: const TextStyle(color: Colors.white, fontSize: 11)),
      );
}

/// 「横浜市北部」→「横浜市」のように気象庁の分割区域名を市名に丸める
String jmaCityName(String name) =>
    name.replaceFirst(RegExp(r'(北東|北西|南東|南西|中央|北|南|東|西)部$'), '');

/// 震度バッジの文字色。震度4・5-の配色は明るいため黒文字にする
Color intensityTextColor(String intensity) =>
    (intensity == '4' || intensity == '5-')
        ? const Color(0xFF202124)
        : Colors.white;

/// 揺れた市区町村の一覧（地震タップ後の中間画面）。
///
/// 気象庁 list.json の `int` 配列（市区町村別の観測震度）を震度の大きい順に
/// 並べ、タップするとその市区町村のカメラ一覧を開く。市区町村コードに一致する
/// カメラが無い場合（市町村合併等でコードがずれる）は、従来どおり震源からの
/// 距離検索にフォールバックする。追加のネットワーク取得は行わない
/// （市区町村名は警報タブと共有の area.json キャッシュから引く）。
class QuakeMuniListScreen extends StatefulWidget {
  const QuakeMuniListScreen({
    super.key,
    required this.app,
    required this.title,
    required this.place,
    required this.munis,
    required this.lat,
    required this.lng,
  });

  final AppState app;
  final String title;

  /// 震源地名（フォールバック時の画面名に使う）
  final String place;

  /// 震度の大きい順に並んだ市区町村
  final List<MuniIntensity> munis;
  final double lat;
  final double lng;

  @override
  State<QuakeMuniListScreen> createState() => _QuakeMuniListScreenState();
}

class _QuakeMuniListScreenState extends State<QuakeMuniListScreen> {
  /// 5桁市区町村コード → 表示名
  Map<String, String> _names = const {};

  @override
  void initState() {
    super.initState();
    _applyNames();
    if (!JmaAreaNames.isLoaded) {
      // 警報タブが既に取得済みならネットワークアクセスは発生しない
      JmaAreaNames.load().then((_) {
        if (mounted) setState(_applyNames);
      }).catchError((_) {
        // 名前が引けなくてもコード表記で一覧は出す
      });
    }
  }

  void _applyNames() {
    // 気象庁 area.json は政令指定都市を「横浜市北部」等の単位でしか持たず、
    // 地震情報の区コード（1410200=横浜市神奈川区）の名前が引けないため、
    // 同梱の区名テーブル（data/ward_names.dart）を下敷きにする
    _names = {
      ...wardNames,
      for (final e in JmaAreaNames.class20Name.entries)
        if (e.key.length >= 5) e.key.substring(0, 5): jmaCityName(e.value)
    };
  }

  void _openNearby(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => NearbyCamerasScreen(
          app: widget.app,
          title: context.l10n.bosaiNearbyCamerasTitle(widget.place),
          lat: widget.lat,
          lng: widget.lng,
        ),
      ));

  @override
  Widget build(BuildContext context) {
    // 行ごとに台帳を走査しないよう、市区町村コードの索引を1回だけ作る
    final index = MuniCameraIndex(widget.app.repository.displayableCameras());
    final l10n = context.l10n;
    return Scaffold(
      appBar:
          AppBar(title: Text(widget.title, overflow: TextOverflow.ellipsis)),
      bottomNavigationBar: AdFooter(app: widget.app),
      body: ListView.separated(
        itemCount: widget.munis.length + 2,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                l10n.bosaiQuakeMuniNote,
                style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            );
          }
          if (i == 1) {
            return ListTile(
              leading: const Icon(Icons.my_location, color: Color(0xFF616E7C)),
              title: Text(l10n.bosaiEpicenterNearby),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openNearby(context),
            );
          }
          final m = widget.munis[i - 2];
          final name = _names[m.code] ?? l10n.bosaiMuniCodeFallback(m.code);
          final count = index.count(m.code);
          return ListTile(
            leading: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: JmaLayers.intensityColor(m.intensity),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                  l10n.bosaiBadgeIntensity(intensityLabelOf(l10n, m.intensity)),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: intensityTextColor(m.intensity),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      height: 1.2)),
            ),
            title: Row(children: [
              Flexible(child: Text(name, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 6),
              Text(
                count > 0 ? l10n.bosaiCameraCount(count) : l10n.bosaiNoCamera,
                style: TextStyle(
                    fontSize: 12,
                    color: count > 0 ? Theme.of(context).colorScheme.onSurfaceVariant : Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ]),
            subtitle: Text(
              count > 0
                  ? prefectureNameOf(l10n, m.prefecture)
                  : l10n.bosaiPrefEpicenterFallback(
                      prefectureNameOf(l10n, m.prefecture)),
              style: const TextStyle(fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              if (count == 0) {
                _openNearby(context);
                return;
              }
              Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => PrefCamerasScreen(
                  app: widget.app,
                  pref: m.prefecture,
                  title: l10n.bosaiMuniIntensityCamerasTitle(
                      name, intensityLabelOf(l10n, m.intensity)),
                  municipality: m.code,
                ),
              ));
            },
          );
        },
      ),
    );
  }
}

/// 都道府県内のカメラ一覧（警報発表時の導線）。
/// [warningOffices] を渡すと気象庁の官署別詳細（class20=市区町村単位）を
/// 取得し、警報発表中の市区町村のカメラだけに絞り込む。
/// 警報発表中の市区町村一覧（都道府県タップ後の中間画面）。
/// 気象庁の官署別詳細(class20Items)とarea.jsonの市区町村名を突き合わせ、
/// 市区町村をタップするとそのエリアのカメラ一覧を開く。
class WarningMuniListScreen extends StatefulWidget {
  const WarningMuniListScreen(
      {super.key,
      required this.app,
      required this.pref,
      required this.title,
      required this.offices,
      this.isAdvisory = false});

  final AppState app;
  final String pref;
  final String title;
  final Set<String> offices;

  /// true=注意報の一覧、false(既定)=警報の一覧。表示名は l10n で解決する
  final bool isAdvisory;

  @override
  State<WarningMuniListScreen> createState() => _WarningMuniListScreenState();
}

class _WarningMuniListScreenState extends State<WarningMuniListScreen> {
  /// (市区町村コード5桁, 市区町村名, 警報/注意報コードのリスト)。null=読込中
  List<(String, String, List<String>)>? _munis;
  bool _failed = false;

  /// class20コード(7桁)→市区町村名（共有キャッシュ。取得は一度だけ）
  static Future<Map<String, String>> _loadClass20Names() async {
    await JmaAreaNames.load();
    return JmaAreaNames.class20Name;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // 市区町村コード5桁単位で統合する（政令市の「横浜市北部/南部」等は
    // カメラが市単位で共通のため1行にまとめ、警報名は区域横断で合算する）
    final byMuni = <String, (String, Set<String>)>{};
    var anyOk = false;
    Map<String, String> names = const {};
    try {
      names = await _loadClass20Names();
    } catch (_) {}
    if (!mounted) return;
    // 表示文言の解決は最初の await より後で（initState から呼ばれるため）
    final l10n = context.l10n;
    for (final office in widget.offices) {
      try {
        final resp = await http.get(
          Uri.parse('https://www.jma.go.jp/bosai/warning/data/r8/'
              '$office.json?_=${DateTime.now().millisecondsSinceEpoch}'),
          headers: {'Cache-Control': 'no-cache'},
        ).timeout(const Duration(seconds: 15));
        if (resp.statusCode != 200) continue;
        final reports = jsonDecode(utf8.decode(resp.bodyBytes)) as List;
        // 気象警報(VPWW55)と土砂災害(VPWW56)等は別報のため、
        // 報種別ごとに最新報を採用して合算する
        final latestByType = <String, Map<String, dynamic>>{};
        for (final rep in reports.cast<Map<String, dynamic>>()) {
          final type = rep['dataTypeCode'] as String? ?? '';
          final dt = rep['reportDatetime'] as String? ?? '';
          final cur = latestByType[type];
          if (cur == null ||
              dt.compareTo(cur['reportDatetime'] as String? ?? '') > 0) {
            latestByType[type] = rep;
          }
        }
        for (final latest in latestByType.values) {
          final warning =
              latest['warning'] as Map<String, dynamic>? ?? const {};
          for (final area in (warning['class20Items'] as List? ?? const [])
              .cast<Map<String, dynamic>>()) {
            final code = area['areaCode'] as String? ?? '';
            if (code.length < 5 || !code.startsWith(widget.pref)) continue;
            for (final w in (area['kinds'] as List? ?? const [])
                .cast<Map<String, dynamic>>()) {
              final status = w['status'] as String? ?? '';
              if (status == '解除' || status.contains('なし')) continue;
              final wcode = w['code'] as String? ?? '';
              final valid = widget.isAdvisory
                  ? advisoryCodes.contains(wcode)
                  : warningCodes.contains(wcode);
              if (!valid) continue;
              final muni = code.substring(0, 5);
              final entry = byMuni[muni] ??
                  (jmaCityName(names[code] ?? l10n.bosaiMuniCodeFallback(muni)),
                      <String>{});
              entry.$2.add(wcode);
              byMuni[muni] = entry;
            }
          }
        }
        anyOk = true;
      } catch (_) {
        // この官署の詳細が取れなくても他の官署は処理を続ける
      }
    }
    if (!mounted) return;
    final sortedCodes = byMuni.keys.toList()..sort();
    final list = [
      for (final muni in sortedCodes)
        (muni, byMuni[muni]!.$1, byMuni[muni]!.$2.toList()..sort())
    ]..sort((a, b) {
        final ae = a.$3.isEmpty
            ? 9
            : a.$3.map(warningLevelRank).reduce((x, y) => x < y ? x : y);
        final be = b.$3.isEmpty
            ? 9
            : b.$3.map(warningLevelRank).reduce((x, y) => x < y ? x : y);
        return ae.compareTo(be);
      });
    setState(() {
      _munis = list;
      _failed = !anyOk;
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = _munis == null
        ? const Center(child: CircularProgressIndicator())
        : (_munis!.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                      _failed
                          ? context.l10n.bosaiMuniFetchFailed
                          : context.l10n.bosaiMuniNone,
                      textAlign: TextAlign.center),
                ),
              )
            : ListView.separated(
                itemCount: _munis!.length + 1,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(context.l10n.bosaiMuniNote,
                          style: TextStyle(
                              fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    );
                  }
                  final (muni, name, warns) = _munis![i - 1];
                  final camCount = widget.app.repository
                      .displayableCameras()
                      // 政令市（千葉市 12100 など）は配下の区のカメラも数える（2026-09-21: 千葉市が4台と出ていた）
                      .where((c) =>
                          c.prefecture == widget.pref &&
                          c.inMunicipality(muni))
                      .length;
                  final emergency = warns.any(emergencyCodes.contains);
                  Color chipColor(String code) => widget.isAdvisory
                      ? const Color(0xFFF9A825)
                      : warningLevelColor(code);
                  final iconColor = warns.isEmpty
                      ? const Color(0xFFF29900)
                      : chipColor((warns.toList()
                            ..sort((a, b) => warningLevelRank(a)
                                .compareTo(warningLevelRank(b))))
                          .first);
                  return ListTile(
                    leading: Icon(
                      emergency
                          ? Icons.warning
                          : Icons.warning_amber_outlined,
                      color: iconColor,
                    ),
                    title: Row(children: [
                      Flexible(
                          child: Text(name,
                              overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: 6),
                      Text(
                        camCount > 0
                            ? context.l10n.bosaiCameraCount(camCount)
                            : context.l10n.bosaiNoCamera,
                        style: TextStyle(
                            fontSize: 12,
                            color: camCount > 0
                                ? Theme.of(context).colorScheme.onSurfaceVariant
                                : Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    ]),
                    subtitle: Wrap(spacing: 4, runSpacing: 2, children: [
                      for (final w in warns)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: chipColor(w),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                              (widget.isAdvisory
                                      ? advisoryNameOf(context.l10n, w)
                                      : warningNameOf(context.l10n, w)) ??
                                  w,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 11)),
                        ),
                    ]),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => PrefCamerasScreen(
                            app: widget.app,
                            pref: widget.pref,
                            title: context.l10n.bosaiMuniCamerasTitle(name),
                            municipality: muni))),
                  );
                },
              ));
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.title, overflow: TextOverflow.ellipsis)),
      bottomNavigationBar: AdFooter(app: widget.app),
      body: body,
    );
  }
}

/// 災害速報の一覧共通: 上部固定の「LIVEのみ」トグルバー
class _LiveOnlyBar extends StatelessWidget {
  const _LiveOnlyBar(
      {required this.liveOnly,
      required this.liveCount,
      required this.onChanged});

  final bool liveOnly;
  final int liveCount;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Container(
        decoration: BoxDecoration(
            border: Border(
                bottom: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant))),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            FilterChip(
              label: Text(context.l10n.bosaiLiveOnly(liveCount)),
              selected: liveOnly,
              onSelected: onChanged,
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}

class PrefCamerasScreen extends StatefulWidget {
  const PrefCamerasScreen(
      {super.key,
      required this.app,
      required this.pref,
      required this.title,
      this.municipality});

  final AppState app;
  final String pref;
  final String title;

  /// 指定時はこの市区町村コード(5桁)のカメラのみ表示する
  final String? municipality;

  @override
  State<PrefCamerasScreen> createState() => _PrefCamerasScreenState();
}

class _PrefCamerasScreenState extends State<PrefCamerasScreen> {
  bool _liveOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final app = widget.app;
    final all = app.repository
        .displayableCameras()
        .where((c) => c.prefecture == widget.pref)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    List<Camera> base = all;
    String? note;
    if (widget.municipality != null) {
      final matched =
          all.where((c) => c.inMunicipality(widget.municipality!)).toList();
      if (matched.isNotEmpty) {
        base = matched;
      } else {
        note = l10n.bosaiMuniFallbackNote;
      }
    }
    final liveCount = base.where((c) => c.isLiveVideo).length;
    final cams = _liveOnly ? base.where((c) => c.isLiveVideo).toList() : base;
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.title, overflow: TextOverflow.ellipsis)),
      bottomNavigationBar: AdFooter(app: widget.app),
      body: base.isEmpty
          ? Center(child: Text(l10n.bosaiPrefNoCameras))
          : Column(children: [
              _LiveOnlyBar(
                liveOnly: _liveOnly,
                liveCount: liveCount,
                onChanged: (v) => setState(() => _liveOnly = v),
              ),
              Expanded(
                  child: cams.isEmpty
                      ? Center(child: Text(l10n.bosaiNoLiveCameras))
                      : _buildList(cams, note)),
            ]),
    );
  }

  Widget _buildList(List<Camera> cams, String? note) {
    final app = widget.app;
    return ListView.builder(
              itemCount: cams.length + (note != null ? 1 : 0),
              itemBuilder: (context, i) {
                if (note != null && i == 0) {
                  final dark = Theme.of(context).brightness == Brightness.dark;
                  return Container(
                    color: tintedSurface(context, const Color(0xFFFFF4E5)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    child: Text(note,
                        style: TextStyle(
                            fontSize: 12,
                            color: dark
                                ? Colors.orange[200]
                                : Colors.orange[900])),
                  );
                }
                final camera = cams[note != null ? i - 1 : i];
                final url = app.thumbUrlFor(camera);
                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(
                      width: 72,
                      height: 48,
                      child: url != null
                          ? CameraThumb(url: url)
                          : Container(
                              color: Theme.of(context).colorScheme.surfaceContainerHighest,
                              child: Icon(Icons.videocam,
                                  size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    ),
                  ),
                  title: Text(camera.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    [if (camera.isVideo) 'LIVE', camera.operator].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          DetailScreen(camera: camera, app: app))),
                );
              },
            );
  }
}

/// 積雪の観測点の周辺カメラ（近い順・20km 以内・30台まで）。
/// 観測値が実際の積雪と合っているかを、すぐ近くのカメラで確かめられるようにする
void openSnowStationCameras(
        BuildContext context, AppState app, SnowStation station) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => NearbyCamerasScreen(
        app: app,
        title: context.l10n.bosaiNearbyCamerasTitle(station.name),
        lat: station.lat,
        lng: station.lng,
        radiusMeters: snowStationCameraRadiusMeters,
        limit: 30,
      ),
    ));

const double snowStationCameraRadiusMeters = 20000;

/// 指定地点の周辺カメラ一覧（距離順・50km以内）。
class NearbyCamerasScreen extends StatefulWidget {
  const NearbyCamerasScreen({
    super.key,
    required this.app,
    required this.title,
    required this.lat,
    required this.lng,
    this.radiusMeters = 50000,
    this.limit,
  });

  final AppState app;
  final String title;
  final double lat;
  final double lng;

  /// 検索半径（既定50km。台風の予報円では数百kmを渡す）
  final double radiusMeters;

  /// 近い順の上限件数（null は無制限）
  final int? limit;

  @override
  State<NearbyCamerasScreen> createState() => _NearbyCamerasScreenState();
}

class _NearbyCamerasScreenState extends State<NearbyCamerasScreen> {
  bool _liveOnly = false;

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final base = <(Camera, double)>[];
    for (final c in app.repository.displayableCameras()) {
      if (!c.hasLocation) continue;
      final d = distanceMeters(widget.lat, widget.lng, c.lat!, c.lng!);
      if (d <= widget.radiusMeters) base.add((c, d));
    }
    base.sort((a, b) => a.$2.compareTo(b.$2));
    final limit = widget.limit;
    if (limit != null && base.length > limit) base.removeRange(limit, base.length);
    final liveCount = base.where((e) => e.$1.isLiveVideo).length;
    final cams =
        _liveOnly ? base.where((e) => e.$1.isLiveVideo).toList() : base;
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.title, overflow: TextOverflow.ellipsis)),
      bottomNavigationBar: AdFooter(app: widget.app),
      body: base.isEmpty
          ? Center(
              child: Text(widget.radiusMeters == 50000
                  ? context.l10n.bosaiNoCamerasWithin50km
                  : context.l10n.bosaiNoCamerasNearby))
          : Column(children: [
              _LiveOnlyBar(
                liveOnly: _liveOnly,
                liveCount: liveCount,
                onChanged: (v) => setState(() => _liveOnly = v),
              ),
              Expanded(child: _buildList(cams)),
            ]),
    );
  }

  Widget _buildList(List<(Camera, double)> cams) {
    final app = widget.app;
    final l10n = context.l10n;
    if (cams.isEmpty) {
      return Center(child: Text(l10n.bosaiNoLiveCameras));
    }
    return ListView.separated(
              itemCount: cams.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final (camera, dist) = cams[i];
                final url = app.thumbUrlFor(camera);
                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(
                      width: 72,
                      height: 48,
                      child: url != null
                          ? CameraThumb(url: url)
                          : Container(
                              color: Theme.of(context).colorScheme.surfaceContainerHighest,
                              child: Icon(Icons.videocam,
                                  size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    ),
                  ),
                  title: Text(camera.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    [
                      if (camera.isVideo) 'LIVE',
                      l10n.detailDistanceKm(
                          (dist / 1000).toStringAsFixed(dist < 10000 ? 1 : 0)),
                      camera.operator,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          DetailScreen(camera: camera, app: app))),
                );
              },
            );
  }
}

/// 震源・津波の発生時刻の表示（24時間以内は相対、それ以降は「M月D日 H時頃」）。
///
/// [at] は気象庁 list.json の `"…+09:00"` を `DateTime.parse` したもので、
/// **UTCフラグが付いている**（エポック値は正しい）。差の計算はそのままでよいが、
/// `.month` / `.hour` をそのまま読むとUTCの値になり9時間ずれるため、
/// 表示の直前に必ず `toLocal()` する（2026-09-01 の時刻点検で発見）。
String formatQuakeWhen(AppLocalizations l10n, DateTime at, {DateTime? now}) {
  final d = (now ?? DateTime.now()).difference(at);
  if (d.inMinutes < 1) return l10n.bosaiTimeJustNow;
  if (d.inMinutes < 60) return l10n.bosaiTimeMinutesAgo(d.inMinutes);
  if (d.inHours < 24) return l10n.bosaiTimeHoursAgo(d.inHours);
  final local = at.toLocal();
  return l10n.bosaiTimeMonthDayHour(local.month, local.day, local.hour);
}

/// 暑さ指数の予測コマの時刻表示。当日は「15時」、翌日は「翌3時」、
/// それ以外は「9/2 12時」。[t] [now] はいずれもJSTの壁時計（素のDateTime）。
///
/// `difference().inDays` は夏時間のある端末TZで23時間＝0日になり得るため、
/// カレンダー上の日数差（[daysBetween]）で判定する。
String wbgtTimeLabel(AppLocalizations l10n, DateTime t, DateTime now) {
  final diff = daysBetween(asWallClock(now), asWallClock(t));
  if (diff == 0) return l10n.bosaiWbgtHour(t.hour);
  if (diff == 1) return l10n.bosaiWbgtNextDayHour(t.hour);
  return l10n.bosaiWbgtDateHour(t.month, t.day, t.hour);
}

/// 指定河川洪水予報の河川に紐づくカメラ一覧（台帳の river_or_route で照合）。
/// 該当が無ければ対象都道府県のカメラ一覧へ誘導する
class RiverCamerasScreen extends StatelessWidget {
  const RiverCamerasScreen({super.key, required this.app, required this.forecast});

  final AppState app;
  final FloodForecast forecast;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cams = forecast.matchCameras(app.repository.displayableCameras());
    final prefs = forecast.prefectures.where(prefectureNames.containsKey).toList()..sort();
    return Scaffold(
      appBar: AppBar(
          title: Text(l10n.bosaiRiverCamerasTitle(forecast.riverName),
              overflow: TextOverflow.ellipsis)),
      bottomNavigationBar: AdFooter(app: app),
      body: Column(children: [
        Container(
          width: double.infinity,
          color: forecast.level.color.withValues(alpha: 0.12),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            '${floodKindNameOf(l10n, forecast.level)} · ${l10n.bosaiFloodLevel(forecast.level.level)}',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: cams.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(l10n.bosaiRiverNoCameras, textAlign: TextAlign.center),
                    ),
                    for (final pref in prefs)
                      TextButton(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => PrefCamerasScreen(
                                  app: app,
                                  pref: pref,
                                  title: prefectureNameOf(l10n, pref),
                                ))),
                        child: Text(l10n.bosaiRiverPrefCameras(prefectureNameOf(l10n, pref))),
                      ),
                  ]),
                )
              : ListView.separated(
                  itemCount: cams.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final camera = cams[i];
                    final url = app.thumbUrlFor(camera);
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: SizedBox(
                          width: 72,
                          height: 48,
                          child: url != null
                              ? CameraThumb(url: url)
                              : Container(
                                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                  child: Icon(Icons.videocam,
                                      size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                        ),
                      ),
                      title: Text(camera.name,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        [if (camera.isVideo) 'LIVE', camera.operator].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => DetailScreen(camera: camera, app: app))),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}



/// 積雪深（cm）の色。地図の積雪深レイヤーの凡例（SnowLayers.depthScale）と同じ段階
Color snowDepthColor(int cm) {
  if (cm >= 200) return const Color(0xFFB40068);
  if (cm >= 150) return const Color(0xFFFF2800);
  if (cm >= 100) return const Color(0xFFFF9900);
  if (cm >= 50) return const Color(0xFFE0C000);
  if (cm >= 20) return const Color(0xFF0041FF);
  if (cm >= 5) return const Color(0xFF218CFF);
  return const Color(0xFF7FB2E5);
}

/// 市区町村コード（JIS 5桁）の表示名。政令市の区は同梱の区名表、
/// それ以外は気象庁 area.json 由来の市区町村表で引く
String municipalityNameOf(String? code) {
  if (code == null) return '';
  return wardNames[code] ?? MunicipalityNames.nameOf(code) ?? '市区町村 $code';
}

/// 積雪深（と24時間降雪量）のチップ
Widget snowDepthChip(BuildContext context, AppLocalizations l10n, SnowObs o) {
  final color = snowDepthColor(o.depth);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(l10n.bosaiSnowDepthCm(o.depth),
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.bold, color: color)),
      ),
      if (o.snow24h != null && o.snow24h! > 0)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(l10n.bosaiSnow24hCm(o.snow24h!),
              style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ),
    ],
  );
}

/// 都道府県の積雪一覧：市区町村（最深の深い順）ごとに観測点を並べ、
/// 市区町村の行からその市区町村のカメラ一覧へ進める
class SnowPrefectureScreen extends StatelessWidget {
  const SnowPrefectureScreen(
      {super.key,
      required this.app,
      required this.title,
      required this.data,
      this.sources = const []});

  final AppState app;
  final String title;
  final SnowPrefecture data;

  /// 合算に含まれている外部情報源。この県に出てくるものだけ出典に並べる
  final List<SnowPointSource> sources;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = <Widget>[];
    final inPref = {
      for (final m in data.municipalities)
        for (final o in m.stations)
          if (o.station.sourceId != null) o.station.sourceId!
    };
    for (final m in data.municipalities) {
      final name = municipalityNameOf(m.code);
      rows.add(ListTile(
        tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        leading: Icon(Icons.ac_unit, color: snowDepthColor(m.maxDepth)),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(l10n.bosaiSnowMuniCameras,
            style: const TextStyle(fontSize: 11)),
        trailing: const Icon(Icons.videocam_outlined),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => PrefCamerasScreen(
                app: app,
                pref: data.prefCode,
                municipality: m.code,
                title: l10n.bosaiSnowPrefCamerasTitle(name)))),
      ));
      for (final o in m.stations) {
        final grey = TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.onSurfaceVariant);
        rows.add(ListTile(
          key: ValueKey('snow_row_${o.station.id}'),
          dense: true,
          contentPadding: const EdgeInsets.fromLTRB(32, 0, 16, 0),
          title: Text.rich(TextSpan(children: [
            TextSpan(text: o.station.name),
            // 路線名を添えて、市街地ではなく道路沿いの値だと分かるようにする
            if (o.station.route != null)
              TextSpan(text: '  ${o.station.route}', style: grey),
            if (o.station.source != null)
              TextSpan(text: '  ${o.station.source}', style: grey),
          ])),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            if (o.depth < 1)
              Text(l10n.bosaiSnowNoSnowAtPoint, style: grey)
            else
              snowDepthChip(context, l10n, o),
            const SizedBox(width: 6),
            Icon(Icons.videocam_outlined,
                size: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ]),
          onTap: () => openSnowStationCameras(context, app, o.station),
        ));
      }
    }
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
              '${SnowPoints.attributionText(sources.where((s) => inPref.contains(s.id)))}\n${l10n.bosaiSnowDisclaimer}',
              style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ),
        ...rows,
      ]),
    );
  }
}
