import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_state.dart';
import '../data/analytics.dart';
import '../data/hotel_links.dart' show MunicipalityNames;
import '../data/jma_area.dart';
import '../data/muni_warnings.dart';
import '../data/point_weather.dart';
import '../data/viewer_area.dart';
import '../data/warning_levels.dart';
import '../data/weather_votes.dart';
import '../l10n/l10n.dart';
import '../models/camera.dart';
import '../util/geo.dart';
import '../util/jst.dart';
import 'point_weather_card.dart' show WeatherIcon, WxKind;

/// 市区町村と、その一次細分区域（現在地のときは座標も持つ）
class HereArea {
  const HereArea({
    this.lat,
    this.lng,
    required this.muni,
    required this.muniName,
    required this.area,
    required this.areaName,
    required this.areaEnName,
  });
  final double? lat;
  final double? lng;

  /// JIS 5桁
  final String muni;
  final String muniName;

  /// 一次細分区域コード（6桁）
  final String area;
  final String areaName;
  final String areaEnName;

  String label(bool ja) => ja || areaEnName.isEmpty ? areaName : areaEnName;
}

typedef HereAreaLoader = Future<HereArea?> Function();
typedef MuniAreaLoader = Future<HereArea?> Function(String muni);

/// 市区町村コード（JIS 5桁）から区域を求める（カメラ詳細・地図の移動先）。引けなければ null
Future<HereArea?> loadAreaOfMunicipality(String muni, {double? lat, double? lng}) async {
  await JmaAreaNames.load();
  final area = JmaAreaNames.class10Of(muni);
  if (area == null) return null;
  await MunicipalityNames.load();
  final office = JmaAreaNames.officeNameOf(area.office);
  return HereArea(
    lat: lat,
    lng: lng,
    muni: muni,
    muniName: MunicipalityNames.nameOf(muni) ?? '',
    area: area.code,
    // 区域名は「東部」だけなので府県名を前に付ける（「神奈川県東部」）
    areaName: '${office?.name ?? ''}${area.name}',
    areaEnName: [office?.enName ?? '', area.enName].where((e) => e.isNotEmpty).join(' '),
  );
}

/// 地図の中心 ([lat], [lng]) にいちばん近い国内カメラの市区町村（JIS 5桁）。
/// 台帳にある情報だけで決める（地図を動かすたびに逆ジオコーダを呼ばない）。
/// [maxKm] 以内にカメラが無ければ null（海上・国外）
String? nearestMunicipality(Iterable<Camera> cameras, double lat, double lng,
    {double maxKm = 30}) {
  String? best;
  var bestD = double.infinity;
  final k = math.cos(lat * math.pi / 180);
  for (final c in cameras) {
    final m = c.municipality;
    final clat = c.lat, clng = c.lng;
    if (m == null || m.length != 5 || c.isWorld || clat == null || clng == null) continue;
    final dy = clat - lat, dx = (clng - lng) * k;
    final d = dx * dx + dy * dy;
    if (d < bestD) {
      bestD = d;
      best = m;
    }
  }
  if (best == null) return null;
  return math.sqrt(bestD) * 111.0 <= maxKm ? best : null;
}

/// 市区町村 [muni]（JIS 5桁）へ地図を動かすときの行き先。その市区町村のカメラのうち、
/// 真ん中（緯度・経度の中央値）にいちばん近い 1 台の位置を返す。カメラの位置そのものなので、
/// そこで [nearestMunicipality] を引くと同じ市区町村になる。1 台も無ければ null
(double, double)? municipalityCenter(Iterable<Camera> cameras, String muni) {
  final pts = <(double, double)>[
    for (final c in cameras)
      if (c.municipality == muni && !c.isWorld && c.lat != null && c.lng != null)
        (c.lat!, c.lng!),
  ];
  if (pts.isEmpty) return null;
  final lats = [for (final p in pts) p.$1]..sort();
  final lngs = [for (final p in pts) p.$2]..sort();
  final mLat = lats[lats.length ~/ 2], mLng = lngs[lngs.length ~/ 2];
  final k = math.cos(mLat * math.pi / 180);
  double d2((double, double) p) {
    final dy = p.$1 - mLat, dx = (p.$2 - mLng) * k;
    return dx * dx + dy * dy;
  }

  return pts.reduce((a, b) => d2(a) <= d2(b) ? a : b);
}

/// 最後の既知位置から現在地の区域を求める。位置情報の許可は新たに求めない。
/// 逆ジオコーダは、前回から 1km 以上動いたときだけ呼ぶ（結果は端末に控える）
Future<HereArea?> loadHereArea() async {
  final pos = await ViewerArea.lastKnownPosition();
  if (pos == null) return null;
  const key = 'weather_vote_here';
  final prefs = await SharedPreferences.getInstance();
  String? muni;
  try {
    final j = jsonDecode(prefs.getString(key) ?? 'null');
    if (j is Map &&
        j['muni'] is String &&
        distanceMeters((j['lat'] as num).toDouble(), (j['lng'] as num).toDouble(),
                pos.latitude, pos.longitude) <
            1000) {
      muni = j['muni'] as String;
    }
  } catch (_) {}
  if (muni == null) {
    muni = await ViewerArea().municipalityOf(pos.latitude, pos.longitude);
    if (muni == null) return null;
    await prefs.setString(
        key, jsonEncode({'lat': pos.latitude, 'lng': pos.longitude, 'muni': muni}));
  }
  return loadAreaOfMunicipality(muni, lat: pos.latitude, lng: pos.longitude);
}

WxKind _wx(VoteKind k) => switch (k) {
  VoteKind.sun => WxKind.sun,
  VoteKind.cloud => WxKind.cloud,
  VoteKind.rain => WxKind.rain,
  VoteKind.snow => WxKind.snow,
  VoteKind.thunder => WxKind.thunder,
};

String voteKindLabel(AppLocalizations l, VoteKind k) => switch (k) {
  VoteKind.sun => l.wvSun,
  VoteKind.cloud => l.wvCloud,
  VoteKind.rain => l.wvRain,
  VoteKind.snow => l.wvSnow,
  VoteKind.thunder => l.wvThunder,
};

/// 天気の色タイル（カメラ詳細の天気カードと同じ色とマーク）
class _WxTile extends StatelessWidget {
  const _WxTile(this.kind, {required this.size});
  final VoteKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final k = _wx(kind);
    final white = !WeatherIcon.isPrecolored(k);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: WeatherIcon.tileColor(k),
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      child: Image.asset(
        'assets/weather/${WeatherIcon.assetOf(k)}.png',
        width: size * 0.82,
        height: size * 0.82,
        color: white ? Colors.white : null,
        colorBlendMode: white ? BlendMode.srcIn : null,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}

/// 全国の直近 6 時間（「いま」を見ているあいだ、区域の票の下に出す）
class NationLine {
  const NationLine(this.total, this.items);
  final int total;

  /// 新しい順の（場所の名前, 票）。多くて 3 件
  final List<(String, NationVote)> items;
}

/// 票の数（マークの行）と 6 時間の移り変わり。[onVote] が null なら見るだけ。
/// 移り変わりの時刻を押すと、マークの行がその時間帯の内訳に替わる（「いま」で戻る）
class VoteBody extends StatefulWidget {
  const VoteBody({
    super.key,
    required this.area,
    required this.tally,
    required this.wall,
    this.mine,
    this.sending,
    this.onVote,
    this.showMuni = false,
    this.hideWhenEmpty = false,
    this.loading = false,
    this.nation,
    this.onNationTap,
  });

  /// 全国の直近 6 時間。「いま」を見ているあいだ出す（2027-01-02 利用者指摘:
  /// 投票したとたんに消えていた）。過去の時間帯の内訳を見ているあいだは出さない
  final NationLine? nation;

  /// 全国の行の市区町村を押したとき（JIS 5桁）。地図をその場所へ動かす
  final ValueChanged<String>? onNationTap;
  final HereArea area;
  final VoteTally? tally;
  final DateTime wall;
  final VoteKind? mine;
  final VoteKind? sending;
  final ValueChanged<VoteKind>? onVote;

  /// 「うち藤沢市 3人」を添える（現在地のとき）
  final bool showMuni;

  /// 6 時間ぶんの票が 1 つも無ければ何も出さない（カメラ詳細）
  final bool hideWhenEmpty;

  /// 票を読んでいる途中（見出しだけ出す）
  final bool loading;

  @override
  State<VoteBody> createState() => _VoteBodyState();
}

class _VoteBodyState extends State<VoteBody> {
  /// 内訳を見ている過去の時（null なら「いま」）
  DateTime? _hour;

  @override
  void didUpdateWidget(VoteBody old) {
    super.didUpdateWidget(old);
    // 区域が替わったら「いま」に戻す
    if (old.area.area != widget.area.area) _hour = null;
  }

  @override
  Widget build(BuildContext context) {
    final area = widget.area, tally = widget.tally, wall = widget.wall;
    final mine = widget.mine, sending = widget.sending, onVote = widget.onVote;
    final showMuni = widget.showMuni, hideWhenEmpty = widget.hideWhenEmpty;
    final loading = widget.loading;
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final ja = Localizations.localeOf(context).languageCode == 'ja';
    final timeline = tally?.timeline(wall) ?? const <(DateTime, VoteKind?)>[];
    final hasHistory = timeline.any((e) => e.$2 != null);
    // 選んだ時が 6 時間の窓から外れたら「いま」に戻す
    final past = hasHistory &&
            _hour != null &&
            timeline.take(timeline.length - 1).any((e) => e.$1 == _hour)
        ? _hour
        : null;
    final counts = (past != null ? tally?.hourCounts(past) : tally?.nowCounts(wall)) ??
        const <VoteKind, int>{};
    final total = counts.values.fold(0, (a, b) => a + b);
    final muniTotal = past != null ? 0 : (tally?.nowMuniTotal(wall) ?? 0);
    if (hideWhenEmpty && !hasHistory) return const SizedBox.shrink();
    final readOnly = onVote == null;
    final sub = TextStyle(fontSize: 11, color: scheme.onSurfaceVariant);
    // 見るだけの区域で、いまの票も過去の票も無ければ 1 行だけ
    final bare = readOnly && total == 0 && !hasHistory;
    final waiting = loading && readOnly;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(children: [
            Expanded(
              child: Text(
                  total > 0 || past != null || waiting || (readOnly && !bare)
                      ? l.wvTitle(area.label(ja))
                      : (readOnly ? l.wvEmptyOther : l.wvEmpty),
                  maxLines: total == 0 && past == null ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: sub),
            ),
            if (past != null)
              Text(l.wvHourCount(past.hour, total),
                  key: const Key('weather_vote_hour_count'),
                  style: sub.copyWith(fontWeight: FontWeight.bold, color: scheme.onSurface))
            else if (total > 0)
              Text(
                  showMuni && muniTotal > 0 && muniTotal < total && ja && area.muniName.isNotEmpty
                      ? '${l.wvNowCount(total)}（${l.wvMuniCount(area.muniName, muniTotal)}）'
                      : l.wvNowCount(total),
                  style: sub.copyWith(fontWeight: FontWeight.bold, color: scheme.onSurface)),
          ]),
        ),
        if (!bare && !waiting)
          Row(children: [
            for (final k in VoteKind.values)
              Expanded(
                child: _VoteButton(
                  kind: k,
                  count: total == 0 && !readOnly && past == null ? null : (counts[k] ?? 0),
                  mine: past == null && mine == k,
                  sending: sending == k,
                  // 過去の内訳を見ているあいだは投票せず、「いま」に戻すだけ
                  onTap: past != null
                      ? () => setState(() => _hour = null)
                      : (readOnly ? null : () => onVote(k)),
                ),
              ),
          ]),
        if (hasHistory && !waiting)
          Row(key: const Key('weather_vote_timeline'), children: [
            for (var i = 0; i < timeline.length; i++)
              Expanded(child: _hourCell(context, timeline, i, past, sub)),
          ]),
        if (widget.nation != null &&
            widget.nation!.total > 0 &&
            past == null &&
            !waiting)
          _nationRow(context, widget.nation!, sub),
      ],
    );
  }

  /// 「全国ではこの6時間に 8人」と、新しい順の市区町村（マーク・名前・時刻）
  Widget _nationRow(BuildContext context, NationLine nation, TextStyle sub) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      key: const Key('weather_vote_nation'),
      padding: const EdgeInsets.only(top: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.wvNation(nation.total), style: sub),
        Row(children: [
          for (final (name, v) in nation.items)
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Semantics(
                  label: '$name ${voteKindLabel(l, v.kind)} ${v.timeLabel}',
                  button: widget.onNationTap != null,
                  excludeSemantics: true,
                  child: InkWell(
                    key: Key('weather_vote_nation_${v.muni}'),
                    borderRadius: BorderRadius.circular(6),
                    onTap: widget.onNationTap == null
                        ? null
                        : () => widget.onNationTap!(v.muni),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                    _WxTile(v.kind, size: 16),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: sub.copyWith(color: scheme.onSurface)),
                    ),
                    const SizedBox(width: 4),
                    Text(v.timeLabel, style: sub.copyWith(fontSize: 10)),
                  ])),
                  ),
                ),
              ),
            ),
        ]),
      ]),
    );
  }

  /// 移り変わりの 1 コマ。押すとその時間帯の内訳、最後の「いま」か同じコマで戻る
  Widget _hourCell(BuildContext context, List<(DateTime, VoteKind?)> timeline, int i,
      DateTime? past, TextStyle sub) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final last = i == timeline.length - 1;
    final (hour, kind) = timeline[i];
    final selected = last ? past == null : past == hour;
    final label = last ? l.wvNow : '${hour.hour}:00';
    return Semantics(
      button: true,
      selected: selected,
      label: kind == null ? label : '$label ${voteKindLabel(l, kind)}',
      excludeSemantics: true,
      child: InkWell(
        key: Key('weather_vote_hour_$i'),
        borderRadius: BorderRadius.circular(8),
        onTap: () => setState(() => _hour = last || selected ? null : hour),
        child: Container(
          height: 28,
          margin: const EdgeInsets.only(top: 2, left: 1, right: 1),
          decoration: BoxDecoration(
            color: selected ? scheme.secondaryContainer.withValues(alpha: 0.7) : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            kind == null
                ? Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                        border: Border.all(color: scheme.outlineVariant),
                        borderRadius: BorderRadius.circular(4)),
                  )
                : _WxTile(kind, size: 16),
            const SizedBox(width: 3),
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  softWrap: false,
                  style: sub.copyWith(
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.bold : null,
                      color: selected ? scheme.onSurface : null)),
            ),
          ]),
        ),
      ),
    );
  }
}

/// カメラ詳細の天気カードに添える、その区域のみんなの天気（見るだけ）。
/// 直近 6 時間に票が無ければ何も出さない
class AreaVotesSection extends StatefulWidget {
  const AreaVotesSection({super.key, required this.municipality, this.votes, this.areaLoader});
  final String? municipality;
  final WeatherVotes? votes;
  final MuniAreaLoader? areaLoader;

  @override
  State<AreaVotesSection> createState() => _AreaVotesSectionState();
}

class _AreaVotesSectionState extends State<AreaVotesSection> {
  HereArea? _area;
  VoteTally? _tally;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final muni = widget.municipality;
    if (muni == null || muni.length != 5 || !WeatherVotes.enabled) return;
    try {
      final area = await (widget.areaLoader ?? loadAreaOfMunicipality)(muni);
      if (area == null) return;
      final tally = await (widget.votes ?? WeatherVotes()).fetch(area.area, area.muni);
      if (!mounted || tally == null) return;
      setState(() {
        _area = area;
        _tally = tally;
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final area = _area;
    if (area == null) return const SizedBox.shrink();
    final body = VoteBody(area: area, tally: _tally, wall: jstNow(), hideWhenEmpty: true);
    if (!(_tally?.timeline(jstNow()).any((e) => e.$2 != null) ?? false)) {
      return const SizedBox.shrink();
    }
    return Padding(
      key: const Key('area_votes_section'),
      padding: const EdgeInsets.only(bottom: 12),
      child: body,
    );
  }
}

/// 地図の下部シートに置く「現在地の気象情報＋みんなの天気」（2026-12-26）。
///
/// 1 行目は現在地の市区町村・気温（最寄りのアメダス）・発表中の警報の段階。
/// その下に、同じ一次細分区域の人が押した天気の数（直近 60〜90 分）と、
/// 6 時間ぶんの移り変わり。天気のマークを押すとそのまま投票になる。
///
/// 地図を別の区域へ動かすと（[viewMuni] ＝ 地図の中心に近いカメラの市区町村）、
/// その区域の票を見るだけの表示に替わる。投票できるのは現在地の区域だけ
/// （離れた場所の天気に投票できると集計の意味がなくなる）。「現在地」を押すと戻る。
/// 現在地が分からず、見ている区域も無いときは何も出さない
class WeatherVotePanel extends StatefulWidget {
  const WeatherVotePanel({
    super.key,
    required this.app,
    this.viewMuni,
    this.viewLat,
    this.viewLng,
    this.onOpenMunicipality,
    this.hereLoader = loadHereArea,
    this.areaLoader,
    this.votes,
    this.loadExtras = true,
    this.now,
  });

  final AppState app;

  /// 地図で見ている場所の市区町村（JIS 5桁）。引いて見ているときなどは null
  final String? viewMuni;

  /// 地図の中心（見ている場所の気温を最寄りのアメダスから取る）
  final double? viewLat;
  final double? viewLng;

  /// 全国の行の市区町村を押したとき（JIS 5桁）。地図をその場所へ動かす
  final ValueChanged<String>? onOpenMunicipality;
  final HereAreaLoader hereLoader;
  final MuniAreaLoader? areaLoader;
  final WeatherVotes? votes;

  /// 気温と警報も取る（テストでは false）
  final bool loadExtras;

  /// テスト用の現在時刻（JST 壁時計）
  final DateTime Function()? now;

  @override
  State<WeatherVotePanel> createState() => _WeatherVotePanelState();
}

class _WeatherVotePanelState extends State<WeatherVotePanel> {
  static const _collapsedKey = 'weather_vote_collapsed';
  static const _refreshEvery = Duration(minutes: 5);

  /// 地図を止めてから移動先の区域を読むまでの待ち
  static const _viewDelay = Duration(seconds: 1);

  late final WeatherVotes _votes = widget.votes ?? WeatherVotes();
  HereArea? _here;
  VoteTally? _tally;
  MyVote? _mine;
  double? _temp;
  MuniWarnings? _warnings;
  bool _collapsed = false;
  bool _loading = false;
  VoteKind? _sending;
  Timer? _timer;

  /// 地図で見ている場所（市区町村と区域）と、その気温・警報。
  /// 1 行目は見ている場所に合わせる（2026-12-26 利用者指摘: 座間を見ているのに
  /// 藤沢市の気温と注意報が出ていた）。区域が現在地と違うときは票も [_viewTally] に替える
  HereArea? _place;
  double? _placeTemp;
  MuniWarnings? _placeWarn;
  VoteTally? _viewTally;

  /// 全国の直近 6 時間
  NationLine? _nation;
  bool _nationLoading = false;

  /// 見ている区域の票を読んでいる途中（「投票はまだありません」を出さない）
  bool _viewLoading = false;
  Timer? _viewTimer;

  /// 「現在地」を押して戻した区域（同じ区域を見ているあいだは現在地を出す）
  String? _viewDismissed;

  DateTime _wall() => widget.now?.call() ?? jstNow();

  @override
  void initState() {
    super.initState();
    widget.app.resumeTick.addListener(_reload);
    SharedPreferences.getInstance().then((p) {
      if (mounted && (p.getBool(_collapsedKey) ?? false)) {
        setState(() => _collapsed = true);
      }
    }).catchError((_) {});
    _load();
    _loadNation();
    _scheduleView();
    // 通信節約中は定期更新しない（復帰時と投票の直後だけ読み直す）
    _timer = Timer.periodic(_refreshEvery, (_) {
      if (!widget.app.dataSaverActive) _reload();
    });
  }

  @override
  void didUpdateWidget(WeatherVotePanel old) {
    super.didUpdateWidget(old);
    if (old.viewMuni != widget.viewMuni) _scheduleView();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _viewTimer?.cancel();
    widget.app.resumeTick.removeListener(_reload);
    super.dispose();
  }

  void _scheduleView() {
    _viewTimer?.cancel();
    final muni = widget.viewMuni;
    if (muni == null) {
      if (_place != null) setState(() => _place = null);
      return;
    }
    _resolvePlace(muni);
  }

  bool _stale(String muni) => !mounted || widget.viewMuni != muni;

  /// 見ている場所の名前はすぐ替える（通信なし）。気温・警報・票は、地図を止めて少し
  /// 待ってから読む。読めるまでは前の場所の値や現在地の値を出さず、空けておく
  /// （2026-12-26 利用者指摘: 移動のたびに一瞬、現在地の名前・気温・注意報が出ていた）
  Future<void> _resolvePlace(String muni) async {
    if (!WeatherVotes.enabled) return;
    try {
      final area = await (widget.areaLoader ?? loadAreaOfMunicipality)(muni);
      if (_stale(muni)) return;
      if (area == null) {
        if (_place != null) setState(() => _place = null);
        return;
      }
      final other = area.area != _here?.area;
      setState(() {
        if (_place?.muni != muni) {
          _placeTemp = null;
          _placeWarn = null;
        }
        if (other && area.area != _place?.area) {
          _viewTally = null;
          _viewLoading = true;
        }
        _place = area;
        if (_viewDismissed != area.area) _viewDismissed = null;
      });
      _viewTimer?.cancel();
      _viewTimer = Timer(_viewDelay, () => _loadView(area));
    } catch (_) {}
  }

  /// 定期更新と復帰のとき。現在地に加えて、地図で見ている別の区域の票も読み直す
  /// （地図を動かさずに見続けていると、票が古いまま残っていた）
  void _reload() {
    _load();
    _refreshView();
    _loadNation();
  }

  /// 全国の直近 6 時間を読み、新しい順に 3 件の名前を引く
  Future<void> _loadNation({bool fresh = false}) async {
    if (_nationLoading || !WeatherVotes.enabled) return;
    _nationLoading = true;
    try {
      final now = fresh
          ? await _votes.fetchNation(nowJst: _wall(), maxAge: Duration.zero)
          : await _votes.fetchNation(nowJst: _wall());
      if (!mounted || now == null) return;
      final ja = Localizations.localeOf(context).languageCode == 'ja';
      final items = <(String, NationVote)>[];
      for (final v in now.recent) {
        if (items.length >= 3) break;
        final a = await (widget.areaLoader ?? loadAreaOfMunicipality)(v.muni);
        if (!mounted) return;
        if (a == null) continue;
        // 「北佐久郡軽井沢町」は郡名を外して短くする（幅が限られる）
        final name = ja && a.muniName.isNotEmpty
            ? a.muniName.replaceFirst(RegExp(r'^.+郡(?=.+[町村]$)'), '')
            : a.label(ja);
        if (name.isNotEmpty) items.add((name, v));
      }
      setState(() => _nation = NationLine(now.total, items));
    } catch (_) {
      // 取れなければ前の表示のまま
    } finally {
      _nationLoading = false;
    }
  }

  Future<void> _refreshView() async {
    final area = _place;
    if (area == null || !WeatherVotes.enabled) return;
    if (area.area == _here?.area || _viewDismissed == area.area || _viewLoading) return;
    try {
      final tally =
          await _votes.fetch(area.area, area.muni, nowJst: _wall(), maxAge: Duration.zero);
      if (_stale(area.muni) || _place?.area != area.area || tally == null) return;
      setState(() => _viewTally = tally);
    } catch (_) {}
  }

  Future<void> _loadView(HereArea area) async {
    final muni = area.muni;
    if (_stale(muni)) return;
    try {
      // 区域が現在地と違うときだけ、その区域の票を読む
      if (area.area != _here?.area && _viewLoading) {
        final tally = await _votes.fetch(area.area, area.muni, nowJst: _wall());
        if (_stale(muni)) return;
        setState(() {
          _viewTally = tally;
          _viewLoading = false;
        });
      }
      if (!widget.loadExtras || muni == _here?.muni) return;
      final lat = widget.viewLat, lng = widget.viewLng;
      final amedas = lat == null || lng == null ? null : await PointWeathers.amedasAt(lat, lng);
      final warn = await MuniWarnings.fetchForMunicipality(muni).catchError((_) => null);
      if (_stale(muni)) return;
      setState(() {
        _placeTemp = amedas?.temp;
        _placeWarn = warn;
      });
    } catch (_) {}
  }

  Future<void> _load() async {
    if (_loading || !WeatherVotes.enabled) return;
    _loading = true;
    try {
      final here = await widget.hereLoader();
      if (!mounted) return;
      if (here == null) {
        if (_here != null) setState(() => _here = null);
        return;
      }
      if (_here?.area != here.area) {
        _tally = null;
        _mine = null;
      }
      setState(() => _here = here);
      final wall = _wall();
      // 定期更新と復帰のたびに読み直す（控えは使わない）
      final tallyF = _votes.fetch(here.area, here.muni, nowJst: wall, maxAge: Duration.zero);
      final mineF = _votes.myVote(here.area);
      final extras = widget.loadExtras && here.lat != null && here.lng != null;
      final tempF = extras
          ? PointWeathers.amedasAt(here.lat!, here.lng!)
          : Future<AmedasNow?>.value();
      final warnF = extras
          ? MuniWarnings.fetchForMunicipality(here.muni).catchError((_) => null)
          : Future<MuniWarnings?>.value();
      final tally = await tallyF;
      final mine = await mineF;
      final amedas = await tempF;
      final warn = await warnF;
      if (!mounted) return;
      setState(() {
        if (tally != null) _tally = tally;
        _mine = mine;
        if (amedas?.temp != null) _temp = amedas!.temp;
        if (warn != null) _warnings = warn;
      });
    } catch (_) {
      // 取れなければ前の表示のまま
    } finally {
      _loading = false;
    }
  }

  Future<void> _vote(VoteKind kind) async {
    final here = _here;
    if (here == null || _sending != null) return;
    if (_mine?.kind == kind) return;
    HapticFeedback.selectionClick();
    setState(() => _sending = kind);
    final prev = _mine;
    final mine = await _votes.vote(here.area, here.muni, kind);
    if (!mounted) return;
    if (mine == null) {
      setState(() => _sending = null);
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(context.l10n.wvFailed)));
      return;
    }
    setState(() {
      _sending = null;
      final t = _tally ??= VoteTally();
      if (prev != null) {
        t.add(prev.slot, prev.kind, -1, alsoMuni: prev.muni == here.muni);
      }
      t.add(mine.slot, mine.kind, 1);
      _mine = mine;
    });
    // 全国の行に自分の票を入れる
    _loadNation(fresh: true);
    Analytics.event('weather_vote', params: {'kind': kind.name, 'changed': prev == null ? 0 : 1});
  }

  /// 全国の行の市区町村へ地図を動かす。「現在地」で戻していた区域でも、その票を出す
  void _openMuni(String muni) {
    if (_viewDismissed != null) setState(() => _viewDismissed = null);
    Analytics.event('weather_vote_nation_open');
    widget.onOpenMunicipality?.call(muni);
  }

  Future<void> _toggle() async {
    setState(() => _collapsed = !_collapsed);
    try {
      (await SharedPreferences.getInstance()).setBool(_collapsedKey, _collapsed);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final here = _here;
    // 1 行目に出す場所: 地図で見ている市区町村（「現在地」で戻した区域と、引いて見ているときは現在地）
    // 次の場所の名前が決まるまでは、前に見ていた場所のまま（現在地には戻さない）
    final seen = widget.viewMuni != null ? _place : null;
    final shown = seen != null && (here == null || _viewDismissed != seen.area) ? seen : here;
    if (shown == null) return const SizedBox.shrink();
    // 区域が現在地と違えば、票は見るだけ
    final viewing = shown.area != here?.area;
    final atHere = shown.muni == here?.muni;
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final ja = Localizations.localeOf(context).languageCode == 'ja';
    final placeName = ja && shown.muniName.isNotEmpty ? shown.muniName : shown.label(ja);
    final temp = atHere ? _temp : _placeTemp;
    final w = atHere ? _warnings : _placeWarn;
    final level = w?.topLevel ?? 0;
    const bold = TextStyle(fontSize: 13, fontWeight: FontWeight.bold);

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Padding(
        key: const Key('weather_vote_panel'),
        padding: const EdgeInsets.fromLTRB(14, 0, 6, 6),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Divider(height: 1, color: scheme.outlineVariant),
          // 1 行目: 場所・気温・警報の段階。行を押すと投票の欄を畳む
          InkWell(
            key: const Key('weather_vote_toggle'),
            onTap: _toggle,
            child: SizedBox(
              height: 32,
              child: Row(children: [
                Expanded(
                  child: Row(children: [
                    Icon(atHere ? Icons.near_me : Icons.map_outlined,
                        size: 14, color: scheme.primary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(placeName,
                          key: const Key('weather_vote_place'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: bold),
                    ),
                    if (temp != null) ...[
                      const SizedBox(width: 8),
                      Text('${temp.toStringAsFixed(1)}℃', style: bold),
                    ],
                    if (w != null && level > 0) ...[
                      const SizedBox(width: 8),
                      InkWell(
                        key: const Key('weather_vote_warning'),
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          widget.app.navigationRequest.value = null;
                          widget.app.navigationRequest.value = 'bosai/warning';
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                              color: warningBadgeColor(level),
                              borderRadius: BorderRadius.circular(10)),
                          child: Text(
                              l.pwWarnBadge(
                                  switch (level) {
                                    5 => l.pwLevel5,
                                    4 => l.pwLevel4,
                                    3 => l.pwLevel3,
                                    _ => l.pwLevel2,
                                  },
                                  '$level'),
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: warningBadgeTextColor(level))),
                        ),
                      ),
                    ],
                  ]),
                ),
                // 見ている区域から現在地の表示へ戻す
                if (viewing && here != null)
                  InkWell(
                    key: const Key('weather_vote_back_here'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _viewDismissed = shown.area),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                          border: Border.all(color: scheme.outline),
                          borderRadius: BorderRadius.circular(12)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.near_me, size: 12, color: scheme.primary),
                        const SizedBox(width: 3),
                        Text(l.wvBackToHere, style: const TextStyle(fontSize: 11)),
                      ]),
                    ),
                  ),
                const SizedBox(width: 4),
                Icon(_collapsed ? Icons.expand_less : Icons.expand_more,
                    size: 20, color: scheme.onSurfaceVariant),
                const SizedBox(width: 4),
              ]),
            ),
          ),
          if (!_collapsed)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: viewing
                  ? VoteBody(
                      area: shown,
                      tally: _viewTally,
                      wall: _wall(),
                      loading: _viewLoading,
                      nation: _nation,
                      onNationTap: _openMuni)
                  : VoteBody(
                      // 同じ区域の別の市区町村を見ているときも、票は現在地の区域のもの
                      area: here!,
                      tally: _tally,
                      wall: _wall(),
                      mine: _mine?.kind,
                      sending: _sending,
                      onVote: _vote,
                      showMuni: atHere,
                      nation: _nation,
                      onNationTap: _openMuni,
                    ),
            ),
        ]),
      ),
    );
  }
}

class _VoteButton extends StatelessWidget {
  const _VoteButton({
    required this.kind,
    required this.count,
    required this.mine,
    required this.sending,
    required this.onTap,
  });
  final VoteKind kind;

  /// null なら数を出さない（まだ票が無い）
  final int? count;
  final bool mine;
  final bool sending;
  /// null なら押せない（現在地以外の区域は見るだけ）
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    return Semantics(
      button: onTap != null,
      selected: mine,
      label: onTap != null ? l.wvVoteFor(voteKindLabel(l, kind)) : voteKindLabel(l, kind),
      child: InkWell(
        key: Key('weather_vote_${kind.name}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 40,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: mine ? scheme.secondaryContainer : null,
            border: Border.all(
              color: mine ? scheme.primary : Colors.transparent,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Opacity(
                opacity: sending ? 0.4 : 1,
                child: _WxTile(kind, size: 30),
              ),
              if (count != null) ...[
                const SizedBox(width: 5),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: mine ? FontWeight.bold : FontWeight.w500,
                    color: count == 0
                        ? scheme.onSurfaceVariant
                        : scheme.onSurface,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
