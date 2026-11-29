import 'dart:io' show Platform;

/// 配信エンドポイント（SPEC 8章）。
const String apiBaseUrl = 'https://kotopapa.github.io/livecam-jp/v1/';
const String manifestUrl = '${apiBaseUrl}manifest.json';

/// アプリのバージョン表記（pubspec.yaml の version と一致させる。test/app_version_test.dart が照合する）。
/// 画面の表示には実行時の PackageInfo（AppState.runtimeVersion）を使い、この定数は UA 文字列などの控えに使う
const String appVersion = '1.7.10';

/// アクセス制御（SPEC 9.4）。ユーザーが変更できない下限値。
const Duration minRefetchInterval = Duration(seconds: 60);
const int maxConcurrentFetches = 3;

/// 全国ランキング用 Firebase 設定（未設定=空文字なら機能無効）。
/// Firestoreは書き込み専用で使い、ランキングの読み込みは
/// GitHub Pages の静的JSON（/v1/ranking.json）から行う。
const String firebaseProjectId = 'livecam-jp';
const String firebaseApiKey = 'AIzaSyBlNICazXyF_x9A5aLARTW3k2L-K62lae0';

/// AdMob バナー広告ユニットID（詳細画面）。
/// アプリID(Info.plist の GADApplicationIdentifier)とペアで管理する。
/// デバッグ検証にはGoogle公式テストID
/// (ca-app-pub-3940256099942544/2934735716) に一時差し替えて使う。
const String _admobBannerUnitIdIos = 'ca-app-pub-9639294688594011/6375938678';
const String _admobRectangleUnitIdIos =
    'ca-app-pub-9639294688594011/5827278377';

/// Android用ユニットID（2026-09-10 発行。アプリID ~2743659899 は AndroidManifest）
const String _admobBannerUnitIdAndroid =
    'ca-app-pub-9639294688594011/8466408213';
const String _admobRectangleUnitIdAndroid =
    'ca-app-pub-9639294688594011/6926095832';

/// AdMob バナー広告ユニットID（映像直下・各タブ下部）
String get admobBannerUnitId =>
    Platform.isAndroid ? _admobBannerUnitIdAndroid : _admobBannerUnitIdIos;

/// AdMob レクタングル広告ユニットID（詳細画面 ミニマップ下・300×250）
String get admobRectangleUnitId => Platform.isAndroid
    ? _admobRectangleUnitIdAndroid
    : _admobRectangleUnitIdIos;

/// App Store のアプリID（招待・評価導線用）。manifest の store_url が無い場合の既定
const String appStoreId = '6802841521';
const String appStoreUrl = 'https://apps.apple.com/jp/app/id$appStoreId';

/// Google Play のアプリページ（Android。manifest の play_store_url が無いときの既定）
const String androidPackageName = 'jp.livecam.livecam_jp';
const String playStoreUrl =
    'https://play.google.com/store/apps/details?id=$androidPackageName';

/// 実行中プラットフォームのストア名・運営者名（文言の {store} / {vendor} に差し込む）
String get storeName => Platform.isAndroid ? 'Google Play' : 'App Store';
String get storeVendorName => Platform.isAndroid ? 'Google' : 'Apple';

/// 実行中プラットフォームのストアURL（配信 manifest で上書き可）
String get defaultStoreUrl => Platform.isAndroid ? playStoreUrl : appStoreUrl;

// ---------------------------------------------------------------------------
// アフィリエイト（バリューコマース）
// ---------------------------------------------------------------------------

/// バリューコマースのサイトID（アフィリエイター＝このアプリ側の固定値）。
const String vcSid = '3780235';

/// バリューコマースのリファラル（クリック計測）エンドポイント。
const String vcReferralEndpoint =
    'https://ck.jp.ap.valuecommerce.com/servlet/referral';

/// 提携先（広告主）1件の定義。
///
/// 新しい広告主を足すときは [vcMerchants] に1行足すだけでよい。
/// 提携が**承認されるまでは [enabled] を false** にしておくこと
/// （未承認のpidでリンクを出すと成果が計上されず、規約上も好ましくない）。
class VcMerchant {
  const VcMerchant({
    required this.key,
    required this.name,
    required this.pid,
    required this.enabled,
    required this.searchUrl,
  });

  /// 内部キー（保存・テスト用の安定した識別子）
  final String key;

  /// 画面に出す店舗名（固有名詞なので翻訳しない）
  final String name;

  /// バリューコマースの広告主プログラムID
  final String pid;

  /// 提携が承認済みか。false の店舗は画面に出さない
  final bool enabled;

  /// 検索語 → 店舗の検索結果ページURL
  final Uri Function(String keyword) searchUrl;
}

Uri _yahooSearchUrl(String keyword) => Uri.parse(
  'https://shopping.yahoo.co.jp/search?p=${Uri.encodeQueryComponent(keyword)}',
);

Uri _rakutenSearchUrl(String keyword) => Uri.parse(
  'https://search.rakuten.co.jp/search/mall/${Uri.encodeComponent(keyword)}/',
);

Uri _amazonSearchUrl(String keyword) => Uri.parse(
  'https://www.amazon.co.jp/s?k=${Uri.encodeQueryComponent(keyword)}',
);

/// 提携先の一覧（表示順）。
///
/// 2026-09-01 時点の状態:
/// - Yahoo!ショッピング … 提携済み（**唯一有効**）
/// - 楽天市場 … バリューコマースで審査中
/// - Amazon.co.jp … 審査中
///
/// **承認後の有効化はアプリ更新不要**: `data/stockpile/products.json` の
/// `merchants.<key>.enabled` を true にして publish すると、配信JSONを読んだ
/// アプリ側で `AffiliateLinks.remoteFlags` がここの値を上書きする（1.4.0）。
/// ここの `enabled` は配信が届く前・取得失敗時の既定値
///
/// 手順は docs/stockpile_1.4.0.md「広告主を増やす／有効にする手順」を参照。
const List<VcMerchant> vcMerchants = <VcMerchant>[
  // 並び順が店舗選択シートの表示順（2026-09-15 ユーザー指定: Amazon → 楽天 → Yahoo!）
  VcMerchant(
    key: 'amazon',
    name: 'Amazon.co.jp',
    pid: '892690207',
    enabled: true, // 2026-09-15 提携承認
    searchUrl: _amazonSearchUrl,
  ),
  VcMerchant(
    key: 'rakuten',
    name: '楽天市場',
    pid: '892690205',
    enabled: true, // 2026-09-15 提携承認
    searchUrl: _rakutenSearchUrl,
  ),
  VcMerchant(
    key: 'yahoo',
    name: 'Yahoo!ショッピング',
    pid: '892690203',
    enabled: true,
    searchUrl: _yahooSearchUrl,
  ),
];

/// 既定（先頭）の広告スペースID。いまは Amazon.co.jp。
const String vcPidPrimary = '892690207';

// ---------------------------------------------------------------------------
// カメラ詳細「この付近の宿を探す」の宿泊予約サイト（1.4.1）
// ---------------------------------------------------------------------------

/// 宿泊予約サイト1件の定義。URLの組み立ては `data/hotel_links.dart`。
///
/// - [pid] が空のサイトはアフィリエイト無し（楽天トラベルはバリューコマースに無い）
/// - 承認状況の切替は備蓄品と同じく `data/stockpile/products.json` の
///   `merchants.<key>.enabled` で行える（[enabled] は配信が届く前の既定値）
class HotelSite {
  const HotelSite({
    required this.key,
    required this.name,
    required this.nameEn,
    required this.pid,
    required this.enabled,
    this.domestic = true,
    this.world = false,
  });

  /// 内部キー（配信フラグ・テスト用）
  final String key;

  /// 日本語表示名（固有名詞）
  final String name;

  /// 日本語以外のロケールでの表示名
  final String nameEn;

  /// バリューコマースの広告スペースID（空ならリファラルで包まない）
  final String pid;

  /// 提携承認済みか（配信フラグで上書きされる）
  final bool enabled;

  /// 国内カメラに出すか
  final bool domestic;

  /// 海外カメラに出すか
  final bool world;

  bool get isAffiliate => pid.isNotEmpty;

  String nameFor(String languageCode) => languageCode == 'ja' ? name : nameEn;
}

/// 宿泊予約サイトの一覧（表示順）。2026-09-03 に各社の検索URLを実測して決めた
/// （docs/research_2026-09-03/hotel_deeplinks.md）。
const List<HotelSite> hotelSites = <HotelSite>[
  HotelSite(
    key: 'jalan',
    name: 'じゃらん',
    nameEn: 'Jalan',
    pid: '892691492',
    enabled: true,
  ),
  HotelSite(
    key: 'rakuten_travel',
    name: '楽天トラベル',
    nameEn: 'Rakuten Travel',
    pid: '', // バリューコマースに無いためアフィリエイト無しで導線だけ出す
    enabled: true,
  ),
  HotelSite(
    key: 'jtb',
    name: 'JTB',
    nameEn: 'JTB',
    pid: '892691495',
    enabled: true,
  ),
  HotelSite(
    key: 'expedia',
    name: 'Expedia',
    nameEn: 'Expedia',
    pid: '892691493',
    enabled: true,
    domestic: false,
    world: true,
  ),
];
