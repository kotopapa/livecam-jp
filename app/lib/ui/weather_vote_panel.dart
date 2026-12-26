import 'dart:async';
import 'dart:convert';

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
import '../util/geo.dart';
import '../util/jst.dart';
import 'point_weather_card.dart' show WeatherIcon, WxKind;

/// 現在地（市区町村と一次細分区域）
class HereArea {
  const HereArea({
    required this.lat,
    required this.lng,
    required this.muni,
    required this.muniName,
    required this.area,
    required this.areaName,
    required this.areaEnName,
  });
  final double lat;
  final double lng;

  /// JIS 5桁
  final String muni;
  final String muniName;

  /// 一次細分区域コード（6桁）
  final String area;
  final String areaName;
  final String areaEnName;
}

typedef HereAreaLoader = Future<HereArea?> Function();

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
        distanceMeters(
              (j['lat'] as num).toDouble(),
              (j['lng'] as num).toDouble(),
              pos.latitude,
              pos.longitude,
            ) <
            1000) {
      muni = j['muni'] as String;
    }
  } catch (_) {}
  if (muni == null) {
    muni = await ViewerArea().municipalityOf(pos.latitude, pos.longitude);
    if (muni == null) return null;
    await prefs.setString(
      key,
      jsonEncode({'lat': pos.latitude, 'lng': pos.longitude, 'muni': muni}),
    );
  }
  await JmaAreaNames.load();
  final area = JmaAreaNames.class10Of(muni);
  if (area == null) return null;
  await MunicipalityNames.load();
  final office = JmaAreaNames.officeNameOf(area.office);
  return HereArea(
    lat: pos.latitude,
    lng: pos.longitude,
    muni: muni,
    muniName: MunicipalityNames.nameOf(muni) ?? '',
    area: area.code,
    // 区域名は「東部」だけなので府県名を前に付ける（「神奈川県東部」）
    areaName: '${office?.name ?? ''}${area.name}',
    areaEnName: [
      office?.enName ?? '',
      area.enName,
    ].where((e) => e.isNotEmpty).join(' '),
  );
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

/// 地図の下部シートに置く「現在地の気象情報＋みんなの天気」（2026-12-26）。
///
/// 1 行目は現在地の市区町村・気温（最寄りのアメダス）・発表中の警報の段階。
/// その下に、同じ一次細分区域の人が押した天気の数（直近 30〜60 分）と、
/// 6 時間ぶんの移り変わり。天気のマークを押すとそのまま投票になる。
/// 現在地が分からない（位置情報が未許可・国外）ときは何も出さない
class WeatherVotePanel extends StatefulWidget {
  const WeatherVotePanel({
    super.key,
    required this.app,
    this.hereLoader = loadHereArea,
    this.votes,
    this.loadExtras = true,
    this.now,
  });

  final AppState app;
  final HereAreaLoader hereLoader;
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

  DateTime _wall() => widget.now?.call() ?? jstNow();

  @override
  void initState() {
    super.initState();
    widget.app.resumeTick.addListener(_load);
    SharedPreferences.getInstance()
        .then((p) {
          if (mounted && (p.getBool(_collapsedKey) ?? false)) {
            setState(() => _collapsed = true);
          }
        })
        .catchError((_) {});
    _load();
    // 通信節約中は定期更新しない（復帰時と投票の直後だけ読み直す）
    _timer = Timer.periodic(_refreshEvery, (_) {
      if (!widget.app.dataSaverActive) _load();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.app.resumeTick.removeListener(_load);
    super.dispose();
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
      final tallyF = _votes.fetch(here.area, here.muni, nowJst: wall);
      final mineF = _votes.myVote(here.area);
      final tempF = widget.loadExtras
          ? PointWeathers.amedasAt(here.lat, here.lng)
          : Future<AmedasNow?>.value();
      final warnF = widget.loadExtras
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
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(context.l10n.wvFailed)));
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
    Analytics.event(
      'weather_vote',
      params: {'kind': kind.name, 'changed': prev == null ? 0 : 1},
    );
  }

  Future<void> _toggle() async {
    setState(() => _collapsed = !_collapsed);
    try {
      (await SharedPreferences.getInstance()).setBool(
        _collapsedKey,
        _collapsed,
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final here = _here;
    if (here == null) return const SizedBox.shrink();
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final ja = Localizations.localeOf(context).languageCode == 'ja';
    final wall = _wall();
    final tally = _tally;
    final counts = tally?.nowCounts(wall) ?? const <VoteKind, int>{};
    final total = counts.values.fold(0, (a, b) => a + b);
    final muniTotal = tally?.nowMuniTotal(wall) ?? 0;
    final timeline = tally?.timeline(wall) ?? const <(DateTime, VoteKind?)>[];
    final hasHistory = timeline.any((e) => e.$2 != null);
    final place = ja && here.muniName.isNotEmpty
        ? here.muniName
        : (here.areaEnName.isNotEmpty ? here.areaEnName : here.areaName);
    final areaLabel = ja || here.areaEnName.isEmpty
        ? here.areaName
        : here.areaEnName;
    final w = _warnings;
    final level = w?.topLevel ?? 0;
    final sub = TextStyle(fontSize: 11, color: scheme.onSurfaceVariant);

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Padding(
        key: const Key('weather_vote_panel'),
        padding: const EdgeInsets.fromLTRB(14, 0, 6, 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Divider(height: 1, color: scheme.outlineVariant),
            // 1 行目: 現在地・気温・警報の段階。行を押すと投票の欄を畳む
            InkWell(
              key: const Key('weather_vote_toggle'),
              onTap: _toggle,
              child: SizedBox(
                height: 32,
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(Icons.near_me, size: 14, color: scheme.primary),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              place,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (_temp != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              '${_temp!.toStringAsFixed(1)}℃',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                          if (w != null && level > 0) ...[
                            const SizedBox(width: 8),
                            InkWell(
                              key: const Key('weather_vote_warning'),
                              borderRadius: BorderRadius.circular(10),
                              onTap: () {
                                widget.app.navigationRequest.value = null;
                                widget.app.navigationRequest.value =
                                    'bosai/warning';
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: warningBadgeColor(level),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  l.pwWarnBadge(switch (level) {
                                    5 => l.pwLevel5,
                                    4 => l.pwLevel4,
                                    3 => l.pwLevel3,
                                    _ => l.pwLevel2,
                                  }, '$level'),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: warningBadgeTextColor(level),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Icon(
                      _collapsed ? Icons.expand_more : Icons.expand_less,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
              ),
            ),
            if (!_collapsed) ...[
              Padding(
                padding: const EdgeInsets.only(right: 8, bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        total == 0 ? l.wvEmpty : l.wvTitle(areaLabel),
                        maxLines: total == 0 ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: sub,
                      ),
                    ),
                    if (total > 0)
                      Text(
                        muniTotal > 0 &&
                                muniTotal < total &&
                                ja &&
                                here.muniName.isNotEmpty
                            ? '${l.wvNowCount(total)}（${l.wvMuniCount(here.muniName, muniTotal)}）'
                            : l.wvNowCount(total),
                        style: sub.copyWith(
                          fontWeight: FontWeight.bold,
                          color: scheme.onSurface,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    for (final k in VoteKind.values)
                      Expanded(
                        child: _VoteButton(
                          kind: k,
                          count: total == 0 ? null : (counts[k] ?? 0),
                          mine: _mine?.kind == k,
                          sending: _sending == k,
                          onTap: () => _vote(k),
                        ),
                      ),
                  ],
                ),
              ),
              if (hasHistory)
                Padding(
                  padding: const EdgeInsets.only(top: 4, right: 8),
                  child: Row(
                    key: const Key('weather_vote_timeline'),
                    children: [
                      for (var i = 0; i < timeline.length; i++)
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              timeline[i].$2 == null
                                  ? Container(
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: scheme.outlineVariant,
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    )
                                  : _WxTile(timeline[i].$2!, size: 16),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  i == timeline.length - 1
                                      ? l.wvNow
                                      : '${timeline[i].$1.hour}:00',
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                  softWrap: false,
                                  style: sub.copyWith(fontSize: 10),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ],
        ),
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
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    return Semantics(
      button: true,
      selected: mine,
      label: l.wvVoteFor(voteKindLabel(l, kind)),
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
