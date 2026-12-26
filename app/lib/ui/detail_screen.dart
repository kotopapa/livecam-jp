import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:google_mobile_ads/google_mobile_ads.dart' show AdSize;
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../app_state.dart';
import '../config.dart';
import '../data/affiliate.dart';
import '../data/analytics.dart';
import '../data/data_saver.dart';
import '../data/hotel_links.dart';
import '../data/point_weather.dart' show PointWeathers;
import '../data/stockpile_products.dart';
import '../data/tide_level.dart' show TideLevels;
import '../data/wave_forecast.dart' show WaveForecasts;
import '../l10n/l10n.dart';
import '../models/camera.dart';
import '../models/status.dart';
import '../util/geo.dart';
import '../util/jst.dart';
import '../util/time_format.dart';
import 'ad_banner.dart';
import 'tip_screen.dart';
import '../data/ad_free.dart';
import '../data/support_prompt.dart';
import 'elevation_label.dart';
import 'pin_bitmaps.dart';
import 'pin_style.dart';
import 'point_weather_card.dart';
import 'water_level_card.dart';
import 'wave_forecast_card.dart';
import 'x_accounts_screen.dart';

/// 免責文言（SPEC 9.5。削ってはいけない）。
/// 1.4.0 で多言語化。日本語版を正文とする（l10n.legalJapaneseAuthoritative を併記）
String disclaimerTextOf(AppLocalizations l10n) => l10n.disclaimerText;

/// カメラ詳細画面（SPEC 9.2③・デザイン画面6/7）。
class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.camera, required this.app});

  final Camera camera;
  final AppState app;

  /// テスト用: 宿サイトの配信フラグ取得（ネットワーク）を省く
  @visibleForTesting
  static void skipHotelFlagsFetch() {
    _DetailScreenState._hotelFlagsFuture = Future.value();
  }

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  DateTime? _lastManualRefresh;
  int _refreshTick = 0; // 画像再取得用のキー
  Timer? _cooldownTimer;
  // 静止画をアプリが読み込んだ時刻。画像は表示のたびに配信元から直接取得される
  DateTime _imageLoadedAt = DateTime.now();

  Camera get camera => widget.camera;
  AppState get app => widget.app;

  Timer? _viewTimer;

  /// カメラ詳細を開いた累計（応援のお願いの出し分け用。読めるまでは 0＝出さない）
  int _openCount = 0;

  /// 応援のお願いを出すか。よく使う人にだけ、お礼の期間外にだけ出す。
  /// YouTube のカメラでは出さない（プレーヤーのある画面に宣伝を置かない。広告と同じ扱い）
  bool get _showSupportNote =>
      !camera.isLiveVideo &&
      SupportPrompt.shouldShow(
          openCount: _openCount, adFreeActive: AdFree.instance.isActive);

  /// 小地図のカメラピン画像（map_screen.dart と同じ仕組み。dpr が確定してから
  /// 一度だけ作る）
  PinBitmaps? _pinBitmaps;
  PinBitmaps _pinsFor(BuildContext context) =>
      _pinBitmaps ??= PinBitmaps(MediaQuery.devicePixelRatioOf(context));

  void _onPinReady() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    // 誤タップの一瞬の表示をカウントしないよう、5秒以上見た場合のみ記録する
    _viewTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) app.recordView(camera);
    });
    Analytics.screen('detail');
    Analytics.cameraView(camera);
    SupportPrompt.recordCameraOpen().then((n) {
      if (mounted && n != _openCount) setState(() => _openCount = n);
    });
    app.resumeTick.addListener(_onResume);
    AdFree.instance.addListener(_onPinReady); // 支援の直後に応援のお願いを消す
    _prepareHotelLinks();
  }

  // --- この付近の宿を探す（1.4.1） ---------------------------------------

  /// 配信フラグ（products.json の merchants）はアプリ起動中1回だけ読む
  static Future<void>? _hotelFlagsFuture;

  void _prepareHotelLinks() {
    if (!HotelLinks.eligible(camera)) return;
    final waits = <Future<void>>[];
    if (!camera.isWorld && !MunicipalityNames.isLoaded) {
      waits.add(MunicipalityNames.load());
    }
    waits.add(_hotelFlagsFuture ??= _loadHotelFlags());
    Future.wait(waits).then((_) {
      if (mounted) setState(() {});
    });
  }

  static Future<void> _loadHotelFlags() async {
    try {
      Directory? dir;
      try {
        dir = await getTemporaryDirectory();
      } catch (_) {
        dir = null;
      }
      final p = await StockpileProductsRepository(cacheDir: dir).load();
      if (p != null) AffiliateLinks.applyRemoteFlags(p.merchants);
    } catch (_) {
      // 取得できなければ config.dart の既定値で出す
    }
  }

  /// 観光系カテゴリ・海外カメラのみ。利用者が特別警報の発表エリアに居る間は伏せる
  /// （カメラの所在地では判定しない。広告と同じ規則）
  bool get _showHotels =>
      HotelLinks.eligible(camera) && !app.viewerInSpecialWarningArea;

  Widget? _hotelSection() {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final links = HotelLinks.linksFor(
      camera,
      checkIn: jstNow().add(const Duration(days: 1)),
      jalanKeyword: MunicipalityNames.sjisKeywordOf(camera.municipality),
    );
    if (links.isEmpty) return null;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l10n.detailHotelsTitle,
          style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      Wrap(spacing: 8, runSpacing: 4, children: [
        for (final l in links)
          OutlinedButton.icon(
            // アフィリエイトリンクは必ず外部ブラウザで開く（affiliate.dart）
            onPressed: () =>
                launchUrl(l.url, mode: LaunchMode.externalApplication),
            icon: const Icon(Icons.hotel, size: 18),
            label: Text(l.site.nameFor(lang)),
          ),
      ]),
      // アフィリエイトの明示は利用規約（terms.html）で行い、画面には出さない
    ]);
  }

  @override
  void dispose() {
    app.resumeTick.removeListener(_onResume);
    AdFree.instance.removeListener(_onPinReady);
    _cooldownTimer?.cancel();
    _viewTimer?.cancel();
    super.dispose();
  }

  /// 手動更新の残りクールダウン秒（SPEC 9.4: 最短60秒を強制・変更不可）
  int get _cooldownLeft {
    if (_lastManualRefresh == null) return 0;
    final elapsed = DateTime.now().difference(_lastManualRefresh!);
    final left = minRefetchInterval - elapsed;
    return left.isNegative ? 0 : left.inSeconds + 1;
  }

  /// バックグラウンドからの復帰時。前回の画像取得から60秒以上経っていれば静止画を
  /// 取り直す（手動更新のクールダウンは触らない）。YouTube など再生中の映像は触らない
  void _onResume() {
    if (!mounted || camera.isLiveVideo) return;
    if (DateTime.now().difference(_imageLoadedAt) < const Duration(seconds: 60)) return;
    final url = app.imageUrlFor(camera);
    if (url != null) NetworkImage(url).evict();
    setState(() {
      _imageLoadedAt = DateTime.now();
      _refreshTick++;
    });
  }

  void _manualRefresh() {
    if (_cooldownLeft > 0) return;
    // 同一URLはFlutterのメモリ内画像キャッシュに残るため、明示的に追い出して
    // 再取得させる（キーの付け替えだけではネットワークへ行かない）
    final url = app.imageUrlFor(camera);
    if (url != null) NetworkImage(url).evict();
    // status.json も鮮度切れ(5分)なら再取得し、取得時刻表示を最新化する
    app.refresh();
    setState(() {
      _lastManualRefresh = DateTime.now();
      _imageLoadedAt = DateTime.now();
      _refreshTick++;
    });
    // クールダウン表示の更新
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_cooldownLeft == 0) t.cancel();
      if (mounted) setState(() {});
    });
  }

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    // 通信節約モードの入り切り・status の更新に追従して描き直す
    return ListenableBuilder(listenable: app, builder: (_, _) => _buildScaffold());
  }

  Widget _buildScaffold() {
    final st = app.repository.status[camera.id];
    final pageUrl = camera.sourcePageUrl ?? camera.fallbackUrl;
    final hotels = _showHotels ? _hotelSection() : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(camera.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: Icon(app.isFavorite(camera) ? Icons.star : Icons.star_border),
            onPressed: () => app
                .toggleFavorite(camera)
                .then((_) => mounted ? setState(() {}) : null),
          ),
          if (pageUrl != null)
            IconButton(
              icon: const Icon(Icons.ios_share),
              // 共有は画像ではなく元ページのURL（SPEC 9.2③。画像の再配布はしない）
              onPressed: () => SharePlus.instance.share(
                  ShareParams(text: '${camera.name}\n$pageUrl')),
            ),
        ],
      ),
      body: _buildBody(
        media: _MediaView(camera: camera, app: app, refreshTick: _refreshTick),
        details:
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // バナー広告（映像の直下。スクロールなしで見える位置。
            // 読み込み失敗時は区切り線ごと自動で消える）。
            // YouTube のカメラでは出さない: YouTube API 開発者ポリシー III.G.1 は
            // プレーヤーの周囲や YouTube の内容が主である画面での広告・宣伝の販売を禁じて
            // おり、2026-10-01 に Google Play がこの画面（動画直下のバナー）を根拠に
            // 1.6.0 を却下した。誘導型（watch リンク）の画面も同じ扱いにする
            // 応援のお願いを出す人には、すぐ下に同じ行き先の一文があるのでリンクを重ねない
            if (!camera.isLiveVideo) AdBannerPlaceholder(showRemoveLink: !_showSupportNote),
            _timeAndRefreshRow(st),
            const SizedBox(height: 8),
            _badges(st),
            if (_showSupportNote) _supportNote(),
            const Divider(height: 24),
            // 河川カメラの水位グラフ（川の防災情報の観測所が紐付いているときだけ）
            if (camera.waterLevel != null) ...[
              WaterLevelCard(camera: camera, resumeTick: app.resumeTick),
              const Divider(height: 24),
            ],
            // 海岸・港湾カメラの波の予報（気象庁の府県予報。無ければ区切り線ごと出ない）
            if (WaveForecasts.appliesTo(camera) || TideLevels.appliesTo(camera))
              WaveForecastCard(camera: camera, resumeTick: app.resumeTick),
            // この地点の天気（気象庁。国内カメラのみ。取れなければ区切り線ごと出ない）
            if (PointWeathers.appliesTo(camera))
              PointWeatherCard(
                showAreaVotes: true,
                camera: camera,
                resumeTick: app.resumeTick,
                onOpenWarningTab: () {
                  app.navigationRequest.value = null;
                  app.navigationRequest.value = 'bosai/warning';
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
              ),
            _locationSection(),
            const Divider(height: 24),
            if (hotels != null && !camera.isLiveVideo) ...[hotels, const Divider(height: 24)],
            // 地図の下にレクタングル広告(300×250)。上部バナーがスクロールで
            // 見えなくなる位置まで来た利用者向け。失敗時は区切り線ごと消える
            if (!camera.isLiveVideo)
              AdBannerPlaceholder(size: AdSize.mediumRectangle, adUnitId: admobRectangleUnitId),
            _sourceSection(pageUrl),
            const Divider(height: 24),
            _nearbySection(),
            const Divider(height: 24),
            Text(disclaimerTextOf(context.l10n),
                style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 16),
          ]),
        )
      ),
    );
  }

  /// YouTube系は動画を画面上部に固定し、その下だけをスクロールさせる。
  /// ListView内に置くと画面外へスクロールした時点でiOSのWebViewが画面階層から
  /// 外れて再生が止まる（KeepAliveでは防げない）ため。静止画は従来どおり全体スクロール
  Widget _buildBody({required Widget media, required Widget details}) {
    final t = camera.feed.type;
    final pinned = t == FeedType.youtubeVideo || t == FeedType.youtubeChannel || t == FeedType.hls;
    if (!pinned) return ListView(children: [media, details]);
    return Column(children: [
      media,
      Expanded(child: ListView(children: [details])),
    ]);
  }

  /// 取得時刻を大きく表示 + 手動更新（60秒クールダウン）。
  /// 更新ボタンは静止画の再取得用のため、常時流れ続けるYouTube系では出さない
  /// 応援のお願い（一文＋支援画面へのリンク）
  Widget _supportNote() {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final style = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: InkWell(
        key: const ValueKey('detail_support_note'),
        onTap: () => TipScreen.open(context, source: 'detail_note'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text.rich(
            TextSpan(style: style, children: [
              TextSpan(text: '${l10n.detailSupportNote} '),
              TextSpan(
                text: l10n.settingsSupportTitle,
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  decorationColor: scheme.primary,
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _timeAndRefreshRow(CameraStatus? st) {
    // 静止画はアプリがいま配信元から直接取得した画像なので、アプリの読込時刻を出す。
    // 都度解決型(roadinfo)はURL自体に撮影時刻が入っており status の image_time が正
    // 端末の読込時刻は「絶対時刻」なので必ずUTC(末尾Z)で渡す。オフセットなしの
    // 文字列は formatTakenTime が提供元のJST表記として扱うため、日本以外のTZの
    // 端末で「たった今」が9時間ずれる
    final time = camera.feed.type == FeedType.stillImage
        ? _imageLoadedAt.toUtc().toIso8601String()
        : (st?.imageTime ?? st?.lastOkAt);
    final left = _cooldownLeft;
    final l10n = context.l10n;
    // YouTube への誘導型（埋め込み不可のライブ）も「取得時刻・更新ボタン」ではなくライブ表示にする
    if (camera.isLiveVideo) {
      final offline = camera.feed.type == FeedType.youtubeChannel && st?.live == false;
      return Row(children: [
        Icon(offline ? Icons.sensors_off : Icons.sensors,
            size: 18,
            color: offline ? Theme.of(context).colorScheme.onSurfaceVariant : const Color(0xFFE53935)),
        const SizedBox(width: 6),
        Text(offline ? l10n.detailLiveOffline : l10n.detailLive,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ]);
    }
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
              time != null
                  ? formatTakenTime(time, l10n: l10n)
                  : l10n.detailTimeUnknown,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(l10n.detailRefreshEvery(camera.feed.refreshSec ?? 600),
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ]),
      ),
      FilledButton.icon(
        onPressed: left > 0 ? null : _manualRefresh,
        icon: const Icon(Icons.refresh, size: 18),
        label: Text(
            left > 0 ? l10n.detailRefreshIn(left) : l10n.detailRefreshNow),
      ),
    ]);
  }

  Widget _badges(CameraStatus? st) {
    final l10n = context.l10n;
    final chips = <Widget>[];
    // 通信節約中は静止画の自動更新を止めている（手動の更新ボタンだけ）。
    // 常時再生のライブ映像は自動再生しない旨が画面に出るので、ここは静止画だけ
    if (app.dataSaverActive && !camera.isLiveVideo) {
      chips.add(_InfoChip(
          text: l10n.detailDataSaverChip, color: Colors.blueGrey));
    }
    if (camera.coordAccuracy == CoordAccuracy.area) {
      chips.add(_InfoChip(
          text: l10n.detailPosRepresentative, color: uncertainBorderColor));
    } else if (camera.coordAccuracy.isUncertain) {
      chips.add(
          _InfoChip(text: l10n.detailPosApprox, color: uncertainBorderColor));
    }
    if (st?.state == CameraState.frozen) {
      // いつから止まっているかを添える（何年も前の画像が「ライブ」に見える事故の判別用）。
      // frozen_since は監視が同一画像を確認し始めた時刻（UTC）→ JST の日付で表示
      final since = st?.frozenSince;
      String? sinceLabel;
      if (since != null) {
        final at = DateTime.tryParse(since);
        if (at != null) {
          final j = toJstWallClock(at.toUtc());
          sinceLabel = '${j.year}/${j.month}/${j.day}';
        }
      }
      chips.add(_InfoChip(
          text: sinceLabel == null
              ? l10n.detailNotUpdating
              : l10n.detailNotUpdatingSince(sinceLabel),
          color: Colors.grey));
    }
    if (camera.riverOrRoute != null) {
      chips.add(_InfoChip(
          text: camera.riverOrRoute!, color: categoryColor(camera.category)));
    }
    return Wrap(spacing: 6, runSpacing: 4, children: chips);
  }

  /// カテゴリと設置位置（ミニマップ）。ミニマップをタップすると地図タブへ移動する
  Widget _locationSection() {
    final l10n = context.l10n;
    final cat = camera.category;
    final label = categoryLabelOf(l10n, cat);
    // 海外カメラの prefecture は "99" で県名が無い。「海外」チップだけ出す（2026-10-14 利用者報告で "99" が出ていた）
    final pref = camera.prefecture.isEmpty || camera.isWorld
        ? ''
        : prefectureNameOf(l10n, camera.prefecture);
    final chips = Wrap(spacing: 6, runSpacing: 4, children: [
      Chip(
        avatar: CircleAvatar(backgroundColor: categoryColor(cat), radius: 6),
        label: Text(label),
        visualDensity: VisualDensity.compact,
      ),
      if (pref.isNotEmpty)
        Chip(label: Text(pref), visualDensity: VisualDensity.compact),
      if (camera.isWorld)
        Chip(
            label: Text(l10n.detailWorld),
            visualDensity: VisualDensity.compact),
    ]);
    // 国内カメラは所在県の災害情報 X アカウント一覧へ誘導する（外部リンクのみ）
    final xLink = (camera.isWorld || pref.isEmpty)
        ? null
        : Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => XAccountsScreen(pref: camera.prefecture))),
              icon: const Icon(Icons.campaign_outlined, size: 16),
              label: Text(l10n.xAccountsDetailLink(pref),
                  style: const TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  visualDensity: VisualDensity.compact),
            ),
          );
    if (!camera.hasLocation) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l10n.detailCategoryAndPlace,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        chips,
        ?xLink,
      ]);
    }
    final pos = LatLng(camera.lat!, camera.lng!);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l10n.detailCategoryAndPlace,
          style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      chips,
      ?xLink,
      // 標高（国土地理院の標高API。国内のみ・1画面1リクエスト）
      if (!camera.isWorld)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: ElevationLabel(lat: pos.latitude, lng: pos.longitude),
        ),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 170,
          child: Stack(children: [
            gmaps.GoogleMap(
              initialCameraPosition: gmaps.CameraPosition(
                  target: gmaps.LatLng(pos.latitude, pos.longitude), zoom: 14),
              // Android は軽量表示（liteModeEnabled）に切り替えて描画負荷を抑える。
              // iOS はこのフラグを無視するため、下の各種 Enabled:false で操作を止める
              liteModeEnabled: true,
              scrollGesturesEnabled: false,
              zoomGesturesEnabled: false,
              tiltGesturesEnabled: false,
              rotateGesturesEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: false,
              myLocationButtonEnabled: false,
              markers: {
                gmaps.Marker(
                  markerId: gmaps.MarkerId(camera.id),
                  position: gmaps.LatLng(pos.latitude, pos.longitude),
                  icon: _pinsFor(context).cameraPin(
                        category: camera.category,
                        isVideo: camera.isVideo,
                        favorite: app.isFavorite(camera),
                        uncertain: camera.coordAccuracy.isUncertain,
                        frozen: app.stateOf(camera) == CameraState.frozen,
                        onReady: _onPinReady,
                      ) ??
                      gmaps.BitmapDescriptor.defaultMarker,
                  anchor: const Offset(0.5, 0.5),
                ),
              },
            ),
            // タップで地図タブへ（この位置を中心に表示）
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    app.navigationRequest.value = null;
                    app.navigationRequest.value =
                        'map/${pos.latitude},${pos.longitude}';
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                ),
              ),
            ),
            Positioned(
              right: 6,
              top: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(12)),
                child:
                    Text(l10n.detailOpenMap, style: const TextStyle(fontSize: 11)),
              ),
            ),
          ]),
        ),
      ),
    ]);
  }

  Widget _sourceSection(String? pageUrl) {
    final l10n = context.l10n;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l10n.commonSource,
          style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(camera.attribution.isNotEmpty ? camera.attribution : camera.operator),
      if (pageUrl != null)
        TextButton(
          onPressed: () => _open(pageUrl),
          child: Text(l10n.detailOpenSourceSite),
        ),
      if (camera.feed.type == FeedType.youtubeChannel) ...[
        TextButton(
          onPressed: () =>
              _open('https://www.youtube.com/channel/${camera.feed.url}/live'),
          child: Text(l10n.detailOpenYoutube),
        ),
        TextButton(
          onPressed: () =>
              _open('https://www.youtube.com/channel/${camera.feed.url}'),
          child: Text(l10n.detailOpenChannel),
        ),
      ],
      if (camera.feed.type == FeedType.youtubeVideo)
        TextButton(
          onPressed: () =>
              _open('https://www.youtube.com/watch?v=${camera.feed.url}'),
          child: Text(l10n.detailOpenYoutube),
        ),
      TextButton.icon(
        onPressed: _openReportForm,
        icon: const Icon(Icons.flag_outlined, size: 18),
        label: Text(l10n.detailReportProblem),
        style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ]);
  }

  /// 不具合報告: 依頼フォームをカメラ名・URL入りで開く（ログイン不要）。
  /// フォームの事前入力値は開発者が読むもののため、表示言語によらず日本語のまま
  void _openReportForm() {
    const base = 'https://docs.google.com/forms/d/e/'
        '1FAIpQLScRz0Enqfrq-lrbuDVBdFD1jwSyl4GJEZtgTJxAoZfYo-QWJw/viewform';
    final ref = camera.sourcePageUrl ?? camera.fallbackUrl ?? '';
    final uri = Uri.parse(base).replace(queryParameters: {
      'usp': 'pp_url',
      'entry.803872053': '不具合の報告',
      'entry.285662317': '${camera.name}（ID: ${camera.id}）',
      'entry.1884263750': ref,
      'entry.799104956': '【不具合報告】症状: ',
    });
    _open(uri.toString());
  }

  Widget _nearbySection() {
    final nearby = nearbyCameras(camera, app.displayableCameras);
    if (nearby.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.l10n.detailNearby,
          style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      SizedBox(
        height: 96,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: nearby.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final (c, dist) = nearby[i];
            return GestureDetector(
              onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                      builder: (_) => DetailScreen(camera: c, app: app))),
              child: SizedBox(
                width: 120,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          width: 120,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: Icon(Icons.videocam,
                              color: categoryColor(c.category)),
                        ),
                      ),
                      Text(c.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11)),
                      Text(context.l10n.detailDistanceKm(
                          (dist / 1000).toStringAsFixed(1)),
                          style: TextStyle(
                              fontSize: 10, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    ]),
              ),
            );
          },
        ),
      ),
    ]);
  }
}

/// feed.type による表示分岐（SPEC 9.2③）。
class _MediaView extends StatelessWidget {
  const _MediaView(
      {required this.camera, required this.app, required this.refreshTick});

  final Camera camera;
  final AppState app;
  final int refreshTick;

  @override
  Widget build(BuildContext context) {
    switch (camera.feed.type) {
      case FeedType.stillImage:
      case FeedType.mlitRoadinfo:
      case FeedType.jmaVolcam:
      case FeedType.thrCamxml:
      case FeedType.camidxLatest:
      case FeedType.saitamaFlood:
      case FeedType.kochiSuibo:
      case FeedType.sizenken:
      case FeedType.shimantoKasen:
      case FeedType.takashimaRiver:
      case FeedType.higashiomiRiver:
      case FeedType.yamaguchiRomen:
      case FeedType.yamaguchiKasen:
      case FeedType.shimaneSuibo:
      case FeedType.fukuokaKasen:
      case FeedType.yachiyoKansen:
      case FeedType.roundshot:
        final url = app.imageUrlFor(camera);
        if (url == null) {
          return _MediaFallback(
              text: app.imagesBlockedByWifiSetting
                  ? context.l10n.detailWifiOnlyBlocked
                  : context.l10n.detailNoImage);
        }
        // refreshTick をキーに含めて手動更新時に再取得する
        final headers = camera.feed.requiresReferer &&
                camera.sourcePageUrl != null
            ? {'Referer': camera.sourcePageUrl!}
            : null;
        final image = _ZoomableImage(
          title: camera.name,
          builder: (fullscreen) => Image.network(
            url,
            key: ValueKey('$url#$refreshTick#$fullscreen'),
            fit: BoxFit.contain,
            headers: headers,
            errorBuilder: (_, _, _) =>
                _MediaFallback(text: context.l10n.detailNoImage),
            loadingBuilder: (_, child, progress) => progress == null
                ? child
                : const Center(child: CircularProgressIndicator()),
          ),
        );
        // 提供元が公式プレーヤーで動画も出しているカメラは、静止画の上にそのページを
        // 開くボタンを置く（動画の直接再生はしない。Camera.officialVideoPageUrl）
        final videoPage = camera.officialVideoPageUrl;
        return AspectRatio(
          aspectRatio: 4 / 3,
          child: videoPage == null
              ? image
              : Stack(fit: StackFit.expand, children: [
                  image,
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: FilledButton.icon(
                      key: const ValueKey('detail_watch_video'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.7),
                        foregroundColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () => launchUrl(Uri.parse(videoPage),
                          mode: LaunchMode.inAppBrowserView),
                      icon: const Icon(Icons.play_circle_outline, size: 18),
                      label: Text(context.l10n.detailWatchVideo),
                    ),
                  ),
                ]),
        );
      case FeedType.mieDouro:
        // 三重県道路規制情報: 画像はAPI応答内のbase64のみ（直URLなし）
        return AspectRatio(
          aspectRatio: 4 / 3,
          child: _MieDouroView(
            apiUrl: camera.feed.url,
            cameraRef: camera.feed.cameraRef ?? '',
            refreshTick: refreshTick,
          ),
        );
      case FeedType.sakuraBosaicam:
        // 佐倉市 河川等監視カメラ: wholemap.json の STATIONS[].CAMERA.PICT_ENCODED（base64）
        return AspectRatio(
          aspectRatio: 4 / 3,
          child: _MieDouroView(
            apiUrl: camera.feed.url,
            cameraRef: camera.feed.cameraRef ?? '',
            refreshTick: refreshTick,
            format: _Base64JsonFormat.sakura,
          ),
        );
      case FeedType.youtubeChannel:
        // IFrame Player をWebViewで表示（SPEC C6遵守）。いまの配信の動画IDを monitor が
        // 解決していればそれで埋め込む。live_stream?channel= はチャンネルが配信中でも
        // 「この動画は再生できません」になることがある（2026-09 富士見台どうぶつ病院で報告）
        final chSt = app.repository.status[camera.id];
        if (chSt?.live == false) {
          // 配信なし（営業時間外・季節休止など）。live_stream?channel= を埋め込むと
          // 放置された古い「配信予定」枠の待機画面が出ることがあるため出さない
          return AspectRatio(
            aspectRatio: 16 / 9,
            child: _MediaFallback(
              icon: Icons.videocam_off_outlined,
              text: context.l10n.detailLiveOfflineHint,
            ),
          );
        }
        final liveId = chSt?.videoId;
        return AspectRatio(
          aspectRatio: 16 / 9,
          child: _YoutubeGate(
            app: app,
            thumbnailVideoId: liveId,
            embedPath: liveId ?? 'live_stream?channel=${camera.feed.url}',
          ),
        );
      case FeedType.youtubeVideo:
        // 動画ID固定のIFrame埋め込み（1チャンネル多配信のライブ用）
        return AspectRatio(
          aspectRatio: 16 / 9,
          child: _YoutubeGate(
            app: app,
            thumbnailVideoId: camera.feed.url,
            embedPath: camera.feed.url,
          ),
        );
      default:
        // iHighway(NEXCO)は個別ページが無いため、公式地図をアプリ内で開き
        // 該当カメラ位置へ自動ズームする（画像の転載はしない）
        final feedUri = Uri.tryParse(camera.feed.url);
        if (feedUri != null &&
            feedUri.host == 'ihighway.jp' &&
            feedUri.queryParameters.containsKey('x') &&
            feedUri.queryParameters.containsKey('y')) {
          return AspectRatio(
            aspectRatio: 16 / 9,
            child: Material(
              color: const Color(0xFF12306B),
              child: InkWell(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => _IHighwayBrowserScreen(
                          title: camera.name,
                          url: camera.feed.url,
                          x: feedUri.queryParameters['x']!,
                          y: feedUri.queryParameters['y']!,
                          camId: feedUri.queryParameters['cam'] ?? '',
                        ))),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.open_in_new, color: Colors.white, size: 36),
                    const SizedBox(height: 10),
                    Text(context.l10n.detailIHighwayTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(context.l10n.detailIHighwayBody,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ),
            ),
          );
        }
        // YouTube誘導型（埋め込み不可のライブ）は文言とボタンをYouTube向けにする
        final url = camera.fallbackUrl ?? camera.sourcePageUrl;
        final isYoutube = url != null && url.contains('youtube.com');
        return _MediaFallback(
          text: isYoutube
              ? context.l10n.detailEmbedBlockedYoutube
              // 運営者の利用条件（転載・直リンク不可）で誘導型にしているものが大半。
              // 「非対応」だと不具合に見えるため理由を示す
              : context.l10n.detailEmbedBlockedPage,
          action: url,
          actionLabel: isYoutube
              ? context.l10n.detailOpenYoutube
              : context.l10n.detailOpenOriginalPage,
          icon: isYoutube ? Icons.play_circle_outline : Icons.videocam_off,
        );
    }
  }
}

/// YouTube の埋め込みの入口。通常はそのまま埋め込む。通信節約モード中は WebView を
/// 自動で開かず、サムネイル＋再生ボタンを出してタップされたときだけ埋め込む
/// （動画の自動再生が通信量の大半を占めるため）。一度埋め込んだら節約モードが
/// 後から入っても止めない（再生中の映像を勝手に消さない）
class _YoutubeGate extends StatefulWidget {
  const _YoutubeGate(
      {required this.app, required this.embedPath, this.thumbnailVideoId});

  final AppState app;
  final String embedPath;

  /// サムネイルの動画ID。youtube_channel で配信IDが未解決なら null（無地）
  final String? thumbnailVideoId;

  @override
  State<_YoutubeGate> createState() => _YoutubeGateState();
}

class _YoutubeGateState extends State<_YoutubeGate> {
  bool _embedded = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.app.dataSaverActive) _embedded = true;
    if (_embedded) return _YoutubeEmbedView(embedPath: widget.embedPath);
    final thumb = youtubeThumbnailUrl(widget.thumbnailVideoId);
    return Material(
      color: Colors.black,
      child: InkWell(
        key: const ValueKey('youtube_tap_to_play'),
        onTap: () => setState(() => _embedded = true),
        child: Stack(alignment: Alignment.center, children: [
          if (thumb != null)
            Positioned.fill(
              child: Image.network(thumb,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink()),
            ),
          const Icon(Icons.play_circle_fill, size: 64, color: Colors.white),
          Positioned(
            left: 8,
            right: 8,
            bottom: 8,
            child: Text(context.l10n.detailDataSaverTapToPlay,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    shadows: [Shadow(blurRadius: 4, color: Colors.black)])),
          ),
        ]),
      ),
    );
  }
}

/// YouTube 埋め込み WebView 内で起きた遷移をどう扱うか
enum YoutubeEmbedNavigation { allow, openExternal, prevent }

/// [url] への遷移の扱いを決める（WebView に依存しない純粋な判定。テスト対象）。
/// - 枠内（iframe）の遷移はプレーヤーの動作なので通す。ただし Google の
///   サインインだけは枠内でも止める
/// - 最上位フレームは、最初に読み込む自前 HTML（baseUrl）以外へ移らせない。
///   YouTube の URL なら外部の YouTube アプリ／ブラウザで開く
YoutubeEmbedNavigation youtubeEmbedNavigation(String url,
    {required bool isMainFrame}) {
  final uri = Uri.tryParse(url);
  if (uri == null) return YoutubeEmbedNavigation.prevent;
  final host = uri.host.toLowerCase();
  if (host == 'accounts.google.com' || host.endsWith('.accounts.google.com')) {
    return YoutubeEmbedNavigation.prevent;
  }
  if (!isMainFrame) return YoutubeEmbedNavigation.allow;
  if (uri.scheme == 'about' || host == 'livecam-jp.local') {
    return YoutubeEmbedNavigation.allow;
  }
  const youtubeHosts = {'youtube.com', 'youtu.be', 'youtube-nocookie.com'};
  final isYoutube = youtubeHosts.any((h) => host == h || host.endsWith('.$h'));
  if (isYoutube && (uri.scheme == 'https' || uri.scheme == 'http')) {
    return YoutubeEmbedNavigation.openExternal;
  }
  return YoutubeEmbedNavigation.prevent;
}

class _YoutubeEmbedView extends StatefulWidget {
  const _YoutubeEmbedView({required this.embedPath});

  /// youtube.com/embed/ 以降のパス（動画ID or live_stream?channel=...）
  final String embedPath;

  @override
  State<_YoutubeEmbedView> createState() => _YoutubeEmbedViewState();
}

class _YoutubeEmbedViewState extends State<_YoutubeEmbedView>
    with AutomaticKeepAliveClientMixin {
  // ListView内で画面外へスクロールしてもWebView(再生中の動画)を破棄しない
  @override
  bool get wantKeepAlive => true;

  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    // embed URLを直接開くとYouTubeが「設定エラー」を返すため、
    // iframeを含むHTMLをbaseUrl付きで読み込む（IFrame Player APIの正規の使い方）
    PlatformWebViewControllerCreationParams params =
        const PlatformWebViewControllerCreationParams();
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    }
    final sep = widget.embedPath.contains('?') ? '&' : '?';
    // YouTube API サービス利用規約（Developer Policies III.I.4/6, RMF）に従い、
    // プレーヤーの機能は無効化しない: 標準コントロール・全画面・YouTube ロゴを
    // そのまま出す（2026-10-01 Google Play が「YouTube 利用規約違反」で 1.6.0 を却下。
    // 以前は controls=0&fs=0&disablekb=1 で再生バー等を隠していた）。
    // 音声なしの自動再生は RMF で認められている（プレーヤーが画面内に見えている1台だけ）
    final src = 'https://www.youtube.com/embed/${widget.embedPath}'
        '${sep}playsinline=1&autoplay=1&mute=1&rel=0';
    _controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      // プレーヤー枠の外へは遷移させない。YouTube は審査端末などデータセンターの
      // 回線からの再生に「ログインしてロボットでないことを確認」を出し、その
      // 「ログイン」を押すと WebView 全体が Google のサインイン画面になる。
      // Google Play はこれを「アプリにログインが必要なのに認証情報が無い」と
      // 判定して 1.6.9 (53) を却下した（2026-11-01）。YouTube への遷移
      //（ロゴ・「YouTube で見る」）は規約どおり外部の YouTube で開く
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (req) {
          switch (youtubeEmbedNavigation(req.url, isMainFrame: req.isMainFrame)) {
            case YoutubeEmbedNavigation.allow:
              return NavigationDecision.navigate;
            case YoutubeEmbedNavigation.openExternal:
              launchUrl(Uri.parse(req.url), mode: LaunchMode.externalApplication);
              return NavigationDecision.prevent;
            case YoutubeEmbedNavigation.prevent:
              return NavigationDecision.prevent;
          }
        },
      ))
      ..loadHtmlString('''
<!DOCTYPE html><html><head>
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>html,body{margin:0;padding:0;background:#000;height:100%;overflow:hidden}
iframe{width:100%;height:100%;border:0}</style></head>
<body><iframe src="$src"
 allow="autoplay; encrypted-media; picture-in-picture" allowfullscreen></iframe>
</body></html>
''', baseUrl: 'https://livecam-jp.local');
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return WebViewWidget(controller: _controller);
  }
}

/// iHighway(NEXCO)の交通情報地図をアプリ内で開き、該当カメラの
/// デフォルメ地図座標(x,y)へ自動センタリング+最大ズームする。
/// ページ内容は改変せず、地図操作(ユーザー操作相当)のみを自動化する。
/// 埋め込みではなく「アプリ内ブラウザで公式サイトを開く」体裁の全画面表示
class _IHighwayBrowserScreen extends StatefulWidget {
  const _IHighwayBrowserScreen(
      {required this.title,
      required this.url,
      required this.x,
      required this.y,
      required this.camId});

  final String title;
  final String url;
  final String x;
  final String y;
  final String camId;

  @override
  State<_IHighwayBrowserScreen> createState() => _IHighwayBrowserScreenState();
}

class _IHighwayBrowserScreenState extends State<_IHighwayBrowserScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    final js = '''
(function(){
  var tries = 0;
  function ready(){
    try {
      return window.MP_OL && MP_OL.ol
        && window.CM_POPUP && CM_POPUP.CAMERA
        && window.CM_COMMON && CM_COMMON.config
        && CM_COMMON.config.JSON && CM_COMMON.config.JSON.CAMERA_POINT
        && Object.keys(CM_COMMON.config.JSON.CAMERA_POINT).length > 0
        && document.querySelector('#mp_pop_camhlayer')
        && document.querySelector('#mp_pop_area');
    } catch(e){ return false; }
  }
  function opened(){
    var m = document.querySelector('#mp_pop_area');
    return m && !m.classList.contains('cm_display_none');
  }
  function go(){
    tries++;
    if (ready()) {
      try {
        var v = MP_OL.ol.getView();
        v.setCenter([${widget.x}, ${widget.y}]);
        v.setZoom(4);
        if (!opened()) {
          CM_POPUP.CAMERA.showPopup(
              '#mp_pop_area', '#mp_pop_camhlayer', 1, '${widget.camId}');
        }
        if (opened()) return;
      } catch(e) {}
    }
    if (tries < 60) setTimeout(go, 500);
  }
  go();
})();
''';
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) => _controller.runJavaScript(js),
      ))
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title,
                style: const TextStyle(fontSize: 15),
                overflow: TextOverflow.ellipsis),
            Text(context.l10n.detailIHighwayHost,
                style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: context.l10n.commonOpenInSafari,
            icon: const Icon(Icons.open_in_browser),
            onPressed: () => launchUrl(Uri.parse(widget.url),
                mode: LaunchMode.externalApplication),
          ),
        ],
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}

/// 三重県道路規制情報のカメラ表示。
/// 画像は camera_get_api.php の応答内にbase64でのみ含まれる（直URLなし）ため、
/// アプリが提供元APIを直接取得してデコード表示する（自前中継はしない）。
/// 画像が JSON 内の base64 で配られる情報源の形式
enum _Base64JsonFormat {
  /// 三重県: {<camera_ref>: {picture: "data:...base64,..."}}
  mie,

  /// 佐倉市: {STATIONS: [{STATION_ID, CAMERA: {ICON_FLG, PICT_ENCODED}}]}（ICON_FLG 501 のみ有効）
  sakura,
}

class _MieDouroView extends StatefulWidget {
  const _MieDouroView(
      {required this.apiUrl,
      required this.cameraRef,
      required this.refreshTick,
      this.format = _Base64JsonFormat.mie});

  final String apiUrl;
  final String cameraRef;
  final int refreshTick;
  final _Base64JsonFormat format;

  @override
  State<_MieDouroView> createState() => _MieDouroViewState();
}

class _MieDouroViewState extends State<_MieDouroView> {
  Uint8List? _bytes;
  bool _error = false;
  int _loadedTick = -1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _MieDouroView old) {
    super.didUpdateWidget(old);
    if (old.refreshTick != widget.refreshTick) _load();
  }

  Future<void> _load() async {
    if (_loadedTick == widget.refreshTick) return;
    _loadedTick = widget.refreshTick;
    setState(() => _error = false);
    try {
      final resp = await http
          .get(Uri.parse(widget.apiUrl))
          .timeout(const Duration(seconds: 20));
      final data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      String pic = '';
      if (widget.format == _Base64JsonFormat.sakura) {
        final stations = data['STATIONS'];
        if (stations is List) {
          for (final st in stations) {
            if (st is Map && st['STATION_ID']?.toString() == widget.cameraRef) {
              final cam = st['CAMERA'];
              if (cam is Map && cam['ICON_FLG']?.toString() == '501') {
                pic = cam['PICT_ENCODED']?.toString() ?? '';
              }
              break;
            }
          }
        }
      } else {
        final ent = data[widget.cameraRef] as Map<String, dynamic>?;
        pic = ent?['picture'] as String? ?? '';
      }
      final i = pic.indexOf('base64,');
      if (i < 0) throw const FormatException('no image');
      final bytes = base64Decode(pic.substring(i + 7));
      if (mounted) setState(() => _bytes = bytes);
    } catch (_) {
      if (mounted) setState(() => _error = _bytes == null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error) return _MediaFallback(text: context.l10n.detailNoImage);
    if (_bytes == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final bytes = _bytes!;
    return _ZoomableImage(
      title: '',
      builder: (_) =>
          Image.memory(bytes, fit: BoxFit.contain, gaplessPlayback: true),
    );
  }
}

class _MediaFallback extends StatelessWidget {
  const _MediaFallback({
    required this.text,
    this.action,
    this.actionLabel,
    this.icon = Icons.videocam_off,
  });

  final String text;
  final String? action;
  /// null のときは「元ページで見る」（l10n から解決）
  final String? actionLabel;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 40, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center),
          if (action != null)
            FilledButton.tonal(
              onPressed: () => launchUrl(Uri.parse(action!),
                  mode: LaunchMode.externalApplication),
              child: Text(actionLabel ?? context.l10n.detailOpenOriginalPage),
            ),
        ]),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }
}


/// 静止画のピンチズーム。埋め込み表示ではピンチのみ（縦スクロールを妨げない
/// よう移動は無効）、タップで全画面ビューア（ピンチ＋ドラッグ移動）を開く
class _ZoomableImage extends StatelessWidget {
  const _ZoomableImage({required this.builder, required this.title});

  /// fullscreen=true のとき全画面用に同じ画像を組み立てる
  final Widget Function(bool fullscreen) builder;
  final String title;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => FullscreenImageView(title: title, child: builder(true)),
      )),
      child: InteractiveViewer(
        minScale: 1,
        maxScale: 5,
        panEnabled: false,
        clipBehavior: Clip.hardEdge,
        child: builder(false),
      ),
    );
  }
}

/// 静止画の全画面ビューア。画像は画面いっぱいの枠に入れて拡大する
@visibleForTesting
class FullscreenImageView extends StatelessWidget {
  const FullscreenImageView({super.key, required this.child, required this.title});

  final Widget child;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(title, style: const TextStyle(fontSize: 16)),
      ),
      // 画像を画面いっぱいの枠に入れて BoxFit.contain で拡大する（枠が無いと
      // 320×240 の配信画像が等倍の小さな表示になる。2026-10-04 利用者報告）
      body: SizedBox.expand(
        child: InteractiveViewer(
          minScale: 1,
          maxScale: 8,
          child: SizedBox.expand(child: child),
        ),
      ),
    );
  }
}
