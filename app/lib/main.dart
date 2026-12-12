import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:firebase_core/firebase_core.dart';
// AppState名がアプリ本体のクラスと衝突するためshowで絞る
import 'package:google_mobile_ads/google_mobile_ads.dart' show MobileAds;
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart'
    show FirebaseMessaging, RemoteMessage;
import 'package:flutter/foundation.dart' show kDebugMode, LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'firebase_options.dart';
import 'package:path_provider/path_provider.dart';

import 'app_state.dart';
import 'data/api_client.dart';
import 'data/cache_store.dart';
import 'data/camera_repository.dart';
import 'data/locale_controller.dart';
import 'data/widget_bridge.dart';
import 'l10n/l10n.dart';
import 'ui/home_shell.dart';
import 'data/ad_free.dart';
import 'data/analytics.dart';
import 'data/fcm_channel.dart';
import 'ui/onboarding_screen.dart';

Future<void> main() async {
  // 天気マーク（Meteocons、Bas Milius、MIT。雪だるまの形は Tabler Icons、Paweł Kuna、MIT）の
  // ライセンスを設定のライセンス画面に載せる
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
        const ['Meteocons'], await rootBundle.loadString('assets/weather/LICENSE.txt'));
    yield LicenseEntryWithLineBreaks(
        const ['Tabler Icons'], await rootBundle.loadString('assets/weather/LICENSE_tabler.txt'));
  });
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // 画像はカメラ静止画(数MB級)が主体のため、既定100MBでは端末メモリを
  // 圧迫しすぎる。デコード画像のキャッシュ上限を50MBに抑える
  PaintingBinding.instance.imageCache.maximumSizeBytes = 50 << 20;
  // ネイティブ起動画面はFlutter初回フレームで即消えるため、最低表示時間を保証する
  FlutterNativeSplash.preserve(widgetsBinding: binding);
  // 災害プッシュ通知用（対応プラットフォームのみ・失敗しても起動は続行）
  try {
    final options = DefaultFirebaseOptions.currentPlatform;
    if (options != null) {
      await Firebase.initializeApp(options: options);
      // Android: FCM の通知チャンネル bosai を重要度「高」で作る（iOS は no-op）
      await FcmChannel.ensure();
      // 利用状況の集計（Firebase Analytics）。デバッグビルドでは収集しない
      await Analytics.init(enabled: !kDebugMode);
      // クラッシュ検知（HANDOFF 2-8-3）。デバッグビルドでは送信しない
      if (!kDebugMode) {
        // Flutterフレームワークの例外（タイル画像の404等、アプリは継続する）は
        // 非致命として記録し、本当の強制終了と区別できるようにする
        FlutterError.onError =
            FirebaseCrashlytics.instance.recordFlutterError;
        PlatformDispatcher.instance.onError = (error, stack) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
          return true;
        };
      }
    }
  } catch (_) {}
  final dir = await getApplicationSupportDirectory();
  final app = AppState(CameraRepository(
    api: ApiClient(),
    cache: CacheStore(dir),
  ));
  final onboardingDone = await OnboardingScreen.isDone();
  // 支援へのお礼（広告非表示期間）。広告ウィジェットが参照する
  await AdFree.instance.load();
  // 表示言語（未設定なら端末の言語設定から自動判定。SPEC 1.4.0 多言語対応）
  final localeController = await LocaleController.load();
  // 広告プラグインの内部初期化（_init）を、最初の広告を読み込む前に済ませる。
  // MobileAds.instance に初めて触れたとき、プラグインはネイティブ側の広告を全部破棄する
  // （ホットリスタート用の後始末）。これが下部バナーの読み込みより後（_initAds の 2 秒後）に
  // 走ると、読み込んだばかりのバナーがネイティブ側だけ消え、iOS は AdWidget の生成時に
  // 「Could not find an ad with id: 0」で落ちる（起動 1〜2 秒後。2026-11 の Crashlytics で
  // iOS の最多。落ちない場合もその起動ではバナーが出ない）
  try {
    MobileAds.instance.hashCode;
  } catch (_) {}
  runApp(LiveCamApp(
      app: app,
      onboardingDone: onboardingDone,
      localeController: localeController));
  _hookNotificationTaps(app);
  _hookWidgetLinks(app);
  app.init(); // キャッシュ復元→バックグラウンド更新（待たずに起動する）
  Future.delayed(
      const Duration(milliseconds: 1600), FlutterNativeSplash.remove);
  _initAds(); // 起動をブロックしない（ATT許可→AdMob初期化）
}

/// 広告の初期化。ATT（トラッキング許可）の回答を待ってからSDKを起動する。
/// 拒否されても広告は表示される（非パーソナライズ配信になるだけ）
Future<void> _initAds() async {
  try {
    // スプラッシュ消滅後に許可ダイアログを出す（起動直後は表示に失敗する）
    await Future<void>.delayed(const Duration(milliseconds: 2000));
    await AppTrackingTransparency.requestTrackingAuthorization();
  } catch (_) {}
  try {
    await MobileAds.instance.initialize();
  } catch (_) {}
}

class LiveCamApp extends StatefulWidget {
  const LiveCamApp(
      {super.key,
      required this.app,
      required this.onboardingDone,
      required this.localeController});

  final AppState app;
  final bool onboardingDone;
  final LocaleController localeController;

  @override
  State<LiveCamApp> createState() => _LiveCamAppState();
}

class _LiveCamAppState extends State<LiveCamApp>
    with WidgetsBindingObserver {
  late bool _onboardingDone = widget.onboardingDone;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // バックグラウンド移行時にデコード済み画像を全て解放する。
    // 画面は見えていないため副作用がなく、復帰時の再デコードが
    // 「溜まった分の上に乗る」形にならずメモリの土台を低く保てる
    if (state == AppLifecycleState.paused) {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    }
    // 復帰時にホーム画面ウィジェットの内容を最新化する
    if (state == AppLifecycleState.resumed && widget.app.initialized) {
      widget.app.syncWidgets();
      // 端末の省データ設定は復帰のたびに取り直す（設定アプリで切り替えた直後など）
      widget.app.refreshDeviceLowData();
      // 長く離れていたあとの死活状態・「いま起きていること」・詳細画面の画像等の最新化
      unawaited(widget.app.onResumed());
    }
  }

  @override
  Widget build(BuildContext context) {
    // 言語切替は MaterialApp ごと作り直す（ListenableBuilder で locale を反映）
    return ListenableBuilder(
      listenable: widget.localeController,
      builder: (context, _) => MaterialApp(
        onGenerateTitle: (context) => context.l10n.appTitle,
        theme: ThemeData(colorSchemeSeed: const Color(0xFF1E6FD9)),
        // 夜間は端末の外観設定（自動なら夜にダーク）に合わせる。Google マップも
        // 端末の設定に従って暗くなるので、アプリ側も同じ瞬間に切り替わる（2026-09-28）
        darkTheme: ThemeData(
            colorSchemeSeed: const Color(0xFF1E6FD9), brightness: Brightness.dark),
        themeMode: ThemeMode.system,
        locale: widget.localeController.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // 端末が ja-Hira 等を要求してくることは無いが、未知のロケールが来ても
        // 落ちないように英語へ寄せる（ja 系だけ日本語）
        localeResolutionCallback: resolveAppLocale,
        home: _onboardingDone
            ? HomeShell(
                app: widget.app, localeController: widget.localeController)
            : OnboardingScreen(
                app: widget.app,
                localeController: widget.localeController,
                onDone: () => setState(() => _onboardingDone = true)),
      ),
    );
  }
}

/// ホーム画面ウィジェットのタップ（`livecamjp://camera/<id>` / `livecamjp://bosai`）を
/// 通知タップと同じ遷移要求に流す。App Group の設定もここで行う（iOSのみ）
void _hookWidgetLinks(AppState app) {
  WidgetBridge.init(onRoute: (route) {
    app.navigationRequest.value = null; // 同一値でも通知されるように
    app.navigationRequest.value = route;
  });
}

/// プッシュ通知のタップでアプリが開かれたら災害速報タブへ移動する。
/// 送信側(tools/bosai_notify.py)は data.screen/tab を付けるが、無くても災害速報へ
void _hookNotificationTaps(AppState app) {
  String route(RemoteMessage m) {
    final screen = m.data['screen'] as String? ?? 'bosai';
    final tab = m.data['tab'] as String? ?? '';
    return tab.isEmpty ? screen : '$screen/$tab';
  }
  try {
    // 終了状態から通知タップで起動した場合
    FirebaseMessaging.instance.getInitialMessage().then((m) {
      if (m != null) {
        app.navigationRequest.value = null; // 同一値でも通知されるように
        app.navigationRequest.value = route(m);
      }
    }).catchError((_) {});
    // バックグラウンドから通知タップで復帰した場合
    FirebaseMessaging.onMessageOpenedApp.listen((m) {
      app.navigationRequest.value = null;
      app.navigationRequest.value = route(m);
    });
  } catch (_) {}
}

/// 端末やフレームワークから渡されたロケールを、対応7ロケールへ解決する。
/// `MaterialApp.locale` を明示している間は基本的に呼ばれないが、
/// `locale` が null になった場合の保険として同じ規則を持たせておく。
/// 判定規則は `AppLanguage.fromLocale()` と同一（`zh-TW`/`zh-HK`/`zh-MO` は繁体字）
@visibleForTesting
Locale resolveAppLocale(Locale? locale, Iterable<Locale> supported) {
  if (locale == null) return const Locale('ja');
  return (AppLanguage.fromLocale(locale) ?? AppLanguage.en).locale;
}
