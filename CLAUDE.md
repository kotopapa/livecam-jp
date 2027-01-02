# livecam-jp 開発メモ（Claude Code用）

まず [SPEC.md](SPEC.md) を読むこと。特に:
- **2章 絶対制約**（C1〜C6）と **10章 判断ルール** は毎回確認。レート制限の緩和・cameras.jsonへの自動承認・画像の自前中継は禁止
- カメラの採用は必ず `tools/review_cli.py` の人手レビュー経由
- **調査と実装をサブエージェントに任せるときは、必ず Sonnet などの安価なモデルを指定する**（プロジェクト当初からのユーザー指示。Agent ツールの model を省くと親モデルを引き継ぎ、2026-10-05 に調査班13本が上位モデルで動いて利用上限に達した）

## コマンド

```bash
python -m pytest crawler/tests monitor/tests tools/tests   # テスト
python -m crawler.main --all --dry-run          # クロール（書き込みなし）
python -m crawler.main --all --no-verify --no-geocode --limit 5  # 高速動作確認
python -m monitor.main                          # 死活監視
python site/build.py                            # 配信ファイル生成
```

## 実装上の知見（2026-08-17時点）

- **国交省の河川カメラは「川の防災情報」(river.go.jp) に集約されている**。整備局の事務所ページは kawabou へのリンク集で、URLに `scamId` が入っている。`crawler/sources/kawabou.py` がこの公開JSON（`/kawabou/file/files/master/obs/scam/<id>.json`）を解決し、正確な緯度経度と静止画URL（`cam.river.go.jp/cam/now/*.jpg`）を得る。SPAの内部ファイルなので構造変化に注意（フィクスチャ: `crawler/tests/fixtures/`）
- kawabou の prefCd は独自形式（101〜4701。北海道は101〜105に分割）。JIS変換は `kawabou.pref_jis()` / `municipality_jis()`
- 官公庁サイトは中間証明書が不完全なことがある → `truststore.inject_into_ssl()` をエントリポイントで実行済み
- **cam.river.go.jp は存在しない/休止中カメラにも HTTP 200 でプレースホルダPNGを返す**。ステータスコードでは死活を検知できないため、既知プレースホルダのdHash（`monitor/freeze.py` の PLACEHOLDER_HASHES）で判定する。新種のプレースホルダを見つけたらハッシュを追記すること
- kawabou には自治体設置カメラも混ざる（ownName が「神奈川県」等）。SPEC 3.3 に従い license=unknown で手動レビュー行きにしている
- kawabou 静止画の更新間隔は10分前後。クローラの2回取得検証（300秒間隔）では「画像が同一」の検証NG注記が付きやすいが、多くは正常。レビュー時にプレビューで判断する
- パーサを追加したら `crawler/sources/__init__.py` の REGISTRY と `crawler/seeds.yaml` に登録し、フィクスチャ+テストを必ず追加
- **data/cameras.json をスクリプトで直接編集したら、トップレベルの `version` を必ず現在UTCに更新すること**。アプリは manifest の cameras.version が変わったときだけ再取得するため、忘れると配信されない（2026-08-19のHBC座標修正で実際に発生）
- HBC情報カメラの座標はGoogleマップ埋め込みの `!2z`（base64のDMS、マーカー実位置）を使う。`!2d/!3d` はビューポート中心で海上にずれることがある（`crawler/sources/hbc_webcam.py`）

## iOSビルドの知見（2026-08-20追記）

- **Firebase 系パッケージ（firebase_core / messaging / crashlytics / analytics）は必ず一緒に上げる**。1つだけ `pub add` すると firebase_core だけ新しくなり、SwiftPM が「firebase-ios-sdk 12.18.0 と 12.17.0 が競合」で解決できず `flutter build ios --config-only` が失敗する（2026-09-07 firebase_analytics 追加時に発生）。`flutter pub upgrade firebase_core firebase_messaging firebase_crashlytics firebase_analytics` で揃える
- 利用状況の集計は Firebase Analytics（`app/lib/data/analytics.dart`）。名前付きルートを使っていないので各画面の initState から `Analytics.screen()` を明示的に呼ぶ。デバッグビルドは収集しない。プライバシーポリシー 3-4 に記載済み。App Store Connect の「アプリのプライバシー」に「製品の操作」「デバイスID」の申告が必要
- **Flutter SDK を更新すると、次に `flutter` コマンドを実行したときに pubspec.lock と analysis_options.yaml が勝手に変わる**（2026-11-08 確認。SDK が 3.47.9 に上がった 11/5 22:06 の後、11/8 の `flutter test` で両方が同時刻に書き換わった）。lock は flutter_test / flutter_localizations が固定する matcher・test_api・vector_math・intl が SDK の版に合わせて更新されるもの、analysis_options.yaml は flutter_tools の `analysis_options_migration.dart` が `android/**`・`ios/**` を解析対象外に足すもの。どちらも正常な変更なのでそのままコミットしてよい（人が触っていなくても出る）
- **バージョンを上げたら必ず `flutter build ios --config-only` を実行する**。Xcode は `ios/Flutter/Generated.xcconfig` の FLUTTER_BUILD_NAME / FLUTTER_BUILD_NUMBER を使うため、pubspec だけ書き換えてアーカイブすると前のバージョン番号で出る（2026-09-08 に 1.4.4 が 1.4.3 としてアーカイブされた）
- **`flutter pub get` を実行すると `app/ios/Flutter/ephemeral/.../FlutterGeneratedPluginSwiftPackage/Package.swift` の platforms が `.iOS("13.0")` にリセットされる**（Flutter 3.44系の挙動）。Firebase系SwiftPMパッケージはiOS 15.0必須のため、そのままXcodeビルドすると「requires minimum platform version 15.0」エラーになる。`flutter build ios --config-only` だけがプロジェクトの17.0を反映する。**対策としてRunner.xcschemeのビルド前スクリプトにsedによる自動修正を組み込み済み**（xcode_backend.sh prepare の直後。2026-09-27: Flutter が 15.0 で書き出すようになり `13\.0` 固定の sed が効かず Google Maps SDK 10（iOS 16 必須）のアーカイブが「this target supports 15.0」で失敗したため、パターンを `1[0-9]\.0` に広げた。Runner.xcscheme はコミットしないローカルファイルなので、環境を作り直したら再設定が要る）。pub get / pub add / flutter test を実行した後は `flutter build ios --config-only` を実行しておくと安全

## 道路カメラの知見（2026-08-18追記）

- **国交省の道路カメラは「道路情報提供システム」(road-info-prvs.mlit.go.jp) に集約されている**（道路版kawabou）。`pcImage_<整備局CD>_1.html` の hidden input `kokudoJson` に正確な座標・JIS市区町村コード付きの全カメラJSONが埋め込まれている（CD: 81=北海道〜90=沖縄）。パーサ: `crawler/sources/mlit_roadinfo.py`
- **prvsの静止画は固定URLがない**（15分刻みタイムスタンプ・直近3世代）。feed.type=`mlit_roadinfo`（都度解決型）とし、monitorが毎回最新URLを解決して status.json の `image_url` で配信する。アプリはそれを読む。**fileList に載る `s_<管理ID>.jpeg` は 148×98 の縮小版で、同じタイムスタンプの `<管理ID>.jpeg` が原寸（720×480〜、沖縄などは 2MB 超もある）**（2026-11-02 利用者報告「画像が粗い」）。monitor は確認を縮小版で行い（速い・no_data の dHash は縮小版）、status の `image_url` に原寸・`thumb_url` に縮小版を書く。アプリ（1.7.0〜）は一覧に `thumb_url` を優先する（`AppState.thumbUrlFor`）
- prvsの欠測プレースホルダ no_data.jpeg のdHashは `monitor/freeze.py` に登録済み
- 関東(83)・北陸(84)・中部(85)は事務所サイト直のパーサ（固定URL・mlit_ktr_road / mlit_hrr_road / mlit_cbr_road）を優先。prvs側CDは重複回避のため対象外にしている
- 中国地整の道路ポータル www.road.cgr.mlit.go.jp は **robots.txt が Disallow: / のためクロール禁止**（prvs経由で取得する）

## Push通知の知見（2026-08-22追記）

- **新FlutterテンプレートはAPNs自動登録が効かない**。scene lifecycle構成（FlutterImplicitEngineDelegate）ではfirebase_messagingの自動処理が動かず、APNsトークンがnullのままになる。AppDelegateで`registerForRemoteNotifications()`明示呼び出し＋`didRegisterForRemoteNotificationsWithDeviceToken`で`Messaging.messaging().apnsToken`を直接設定して解決
- **FCMトピック購読の一斉送信はレート制限で静かに全滅する**。47都道府県×2系統の購読/解除を並列で投げると全て失敗する（エラーはcatchErrorで握りつぶされ見えない）。`notify_applied_warning_topics`に適用済み集合を保存し差分のみ逐次awaitする方式にした（notification_settings.dart）
- 設定画面の「通知診断」で通知許可/APNsトークン/FCMトークンを確認できる。トークンがあれば `push-test.yml` の mode=inspect で購読状況照会、mode=subscribe でサーバー側から購読登録、mode=send（token指定）で直接送信テストができる
- 通知トピック: special-warning(-XX)=特別警報レベル5 / danger-warning(-XX)=危険警報レベル4(2026新体系) / snow-warning(-XX)=大雪警報・暴風雪警報(1.7.6。設定の別スイッチ。地域は特別警報とは別に持ち、県全体=JIS 2桁か、市区町村=気象庁の市町村等コード7桁の snow-warning-XXXXXXX。発表中の管理は state の active_snow_muni、項目が無い初回は覚えるだけで通知しない。市区町村の通知は県ごとに同じ collapse（apns-collapse-id / Android の tag）を付け、複数選んでいる人には端末で1件に置き換わる)。送信はtools/bosai_notify.py（同一チェック内はトピックごと1通に集約）
- 気象庁のr8警報コードは2026-05-28新体系対応済み（43大雨/44洪水/48高潮/49土砂災害の危険警報=紫表示、34洪水/39土砂災害の特別警報追加）

## Push通知の知見（2026-08-23追記）

- **r8のmap.jsonは官署×報種別(dataTypeCode)で別報が同時刻に並ぶ**（気象警報=VPWW55と土砂災害=VPWW56など）。「官署ごとに最新1報」で絞ると土砂災害報が落ちる（石垣島で実発生）。アプリ表示・bosai_notifyとも官署×報種別で最新を取り合算する
- **quake/list.jsonは同一地震(eid)が複数報並ぶ**（震度速報はanm/magが空文字列）。eidでグループ化し、震源名・Mが埋まった報を優先して1通にする
- **デバッグ版⇄TestFlight版の入替えでトピック配信だけが静かに全滅する**。FCMトークンは同じままAPNsトークンだけ差し替わり、紐付けが腐る。直接送信(token宛)は届くのにトピックは不達で、iid照会では「購読済み」に見え、batchAddやSDKの購読し直しでも直らない。完全アンインストール→再インストール(トークン再発行)でのみ復旧。対策としてhealTokenAndReapply()（起動時にAPNs/FCMトークンを前回値と比較し、APNsのみ変化ならdeleteToken→再発行→全購読作り直し）を実装済み（notification_settings.dart）
- 切り分け手順: push-test.ymlで ①mode=send token指定(直接) ②topics指定(トピック) を**別タイトルで**送り分けると経路が特定できる

## カメラ調査の知見（2026-08-25追記）

- **鳥取県防災情報ポータル(tori-bousai.jp)**は道路(雪みちナビ)266台+河川178台+県営ダム5台がS3固定URL(`tori-bousai.s3.ap-northeast-1.amazonaws.com/{yukinavi|kasen}/camera/NNN/camera.jpg`)で、座標は一覧HTMLの`data-lat/lng`とarcgis geojsonに県公式値がある。他県の防災ポータルも同型の可能性大
- **環境省 sizenken(インターネット自然研究所)の画像URLは日付入り**で固定URL扱いにすると翌日から陳腐化する（既存4件が該当）。都度解決型パーサ`sizenken`をmonitorに追加し、アプリのFeedType対応と同時に投入する（未実装。候補11件は docs/research_followups_2026-08-25.md 参照）
- **YouTubeライブIDは頻繁に切り替わる**（商店街・店舗・観光協会・自治体で多発。石垣YAEYAMA LIVEは毎日変更）。可能なら`channel_id`指定(youtube_channel型)で登録する。oEmbed 401=埋め込み不可のライブは県河川防災系に多い（和歌山県約50本・別海町北方領土カメラ等）→**埋め込み不可でもライブ中なら誘導型(feed_type: web_page, URL=watch)で登録する方針**（2026-08-25ユーザー決定・101本適用済み）。アプリはYouTube watch URLならサムネイルを自動表示する
- **画像URL直リンク禁止を明記する運営者**: 水資源機構 吉野川管理所(早明浦・池田・新宮・富郷)、中山寺。→ 既存の早明浦(camDisp11)・富郷(camDisp31)は要再確認
- 調査エージェントのWebSearchは1セッション200回上限。まとめサイト(cametan/livecam.asia/wcmap)をリンク集として一次サイトへ辿る方式が有効。Nominatimは並列調査で429になるため国土地理院AddressSearch APIを代替に使う
- Canon(`/-wvhttp-01-/GetOneShot`)・Panasonic(`/SnapshotJPEG?Resolution=`)・AXIS(`/axis-cgi/jpg/image.cgi`)のネットワークカメラ直公開は動的DNS(netvolante.jp/mydns.jp/miemasu.net)で見つかる。運営者公式ページからリンクされているもののみ採用
- **都度解決型の追加パターン（2026-08-25）**: 1台ごとに参照ページ→`kochi_suibo`/`sizenken`型（monitor/main.py ref_camsブロック）、一覧1リクエストで全台→`saitama_flood`/`takashima_river`/`higashiomi_river`/`yamaguchi_romen`型（共通ループ）、POST解決→`shimanto_kasen`。新型を足したら schema enum・monitor/check.py・**アプリの FeedType と camera_repository.imageUrlFor** の4箇所に配線（アプリ側はリリースまで「再生非対応」表示になる）
- **複数拠点を同時配信するチャンネル（MBS・アウトバーン・高野町・RNB 等）を youtube_channel にするときは YAML に `live_match`（題名に含まれるべき語）を併記する**（2026-10-28）。monitor の `pick_live_stream` はその語を含む配信だけを候補にし、該当が無ければ `live: false`（配信休止中）にする。`/live` の後詰めは使わない（題名が取れず別拠点を指しうる）。live_match 無しの youtube_channel は従来どおり「前回の枠→目印語→カメラ名の語の重なり」で推測するので、同時配信のあるチャンネルには必ず付ける。道頓堀 2 台（MBS・ラジカルビデオジョッキー）と MBS 伊丹空港で適用。**2026-10-28 に同時配信チャンネルのカメラ 561 台へ一括適用済み**（同一 operator 2 台以上を調べ、名前の語が同チャンネルの他の配信題名・他カメラ名に無いものだけ。残りの要確認 569 台などはメモリ live-match-rollout-2026-10-28）
- 運営者の明示的な断り（「無断転載禁止」「直接リンクはご遠慮」）があるものは技術的に取れても実装しない: ロードネット滋賀・山口県道路見えるナビ・三好市観光カメラ（取得経路は docs/research_followups_2026-08-25.md に記録済み、照会して許諾が得られれば即実装可）
- **MBC南日本放送(mbc.co.jp)は画像の無断転載・二次利用お断りを明記** → 配信URLの直接参照は不可。既存67件は個別ページ(`/web-cam/movie.html?area=<img>`)への誘導型に変更済み、mbc_webcamパーサも誘導型を出す（2026-08-25ユーザー決定）

## 公式サイト（LP）の構成（2026-10-01 全面改修）

- `site/index.html`（文書・SEO・構造化データ）＋ `site/lp/app.css`（見た目）＋ `site/lp/app.js`（動き）。GSAP 3.12＋ScrollTrigger＋Lenis は jsDelivr から defer で読む。フォントは Dela Gothic One（大見出し）・Zen Old Mincho（詩的な見出し・本文リード）・Zen Kaku Gothic New（本文）・Unbounded（英字）・JetBrains Mono（計器表示）
- 地図は**実在カメラの位置**（`site/build.py` の `build_lp_data` → `lp/data.json`）を WebGL の光点（加算合成）で描く。視点は `app.js` の `buildKeys()`（スクロール位置に結び付けたキーフレーム）で決め、文字演出は ScrollTrigger。**地図の視点を GSAP で直接動かさない**（場面同士で衝突する）。`lp/names.json`（`build_lp_names`）は ON AIR 字幕と照準（地図にカーソルを置くと近くのカメラ名）用の公開名だけ
- 読み込み中は `html.is-loading` で本文を不可視にして CLS を抑える（改修前 0.45 → 0.03）。場面の最後で要素を消すと次の場面までに空白ができるので、消さずに場面ごと流す
- 見た目の監査は `tools/lp_audit/`（`audit.mjs` 段階スクロール撮影＋CLS/LCP/FPS、`sheet.mjs` コンタクトシート、`interact.mjs` 照準・音・動きを減らす設定）。Playwright は store_screenshots の node_modules を使うので、`store_screenshots/` にコピーして `python3 -m http.server 8765`（site/ で起動）に向けて実行する
- `build.py` の `update_lp_numbers` は index.html の「約◯台のライブカメラ」等と `data-fallback-total` を書き換える。文言を変えたら規則も合わせる

## Google Play 却下（YouTube 利用規約）の知見（2026-10-01追記・厳守）

- 1.6.0（versionCode 43）が「デバイスおよびネットワークの不正使用: YouTube の利用規約に違反する形でサービスまたは API を使用」で却下された。根拠のスクリーンショットは**カメラ詳細画面で YouTube の埋め込みプレーヤーの直下に AdMob バナー（と地図下のレクタングル）が出ている画面**。YouTube API 開発者ポリシー III.G.1.c/d（プレーヤーの上・内・周囲での広告販売禁止、YouTube の内容が主の画面での広告は独立した価値のある内容が無い限り禁止）と III.I.4/6（プレーヤー機能の無効化禁止: 旧 `controls=0&fs=0&disablekb=1`）に該当
- 対処（1.6.2）: ① `camera.isLiveVideo`（youtube_video / youtube_channel / hls / YouTube への誘導型）の詳細画面では `AdBannerPlaceholder` 2か所と宿導線（HotelLinks）を出さない ② 埋め込みは標準コントロールのまま（`playsinline=1&autoplay=1&mute=1&rel=0` のみ。音声なし自動再生は RMF で可）。**YouTube プレーヤーのある画面に広告・アフィリエイト導線を置かない**こと。一覧・ランキング等の AdFooter は YouTube 以外のカメラも並ぶ画面なので据え置き
- 再提出は Play Console の「公開概要」から新しいバージョンコードを送る（異議申し立てではなく修正して再審査）
- **1.6.2（45）は「不完全な機能（UI が反応しない）」でも却下された（2026-10-03）**。審査端末の地図が無地のベージュでピンも出ない画面。手元のエミュレータで、アップロード鍵署名の APK は正常、未登録の鍵で署名し直すと同じ画面と `Authorization failure`（Maps SDK for Android）を再現。Play 配信版は Google の**アプリ署名鍵**で署名し直されるので、Cloud Console の地図キー（Android 制限）にその SHA-1 が無いと地図が出ない。Play Console「アプリの完全性 → アプリ署名」の「アプリ署名鍵の証明書」SHA-1 を `jp.livecam.livecam_jp` で登録する。Places/Routes の `X-Android-Cert` も同じ指紋になる。確認は内部テストトラックから入れた版で行う（手元ビルドでは再現しない）。**キー制限の登録確認は Places API に `X-Android-Package: jp.livecam.livecam_jp` と `X-Android-Cert: <SHA-1 コロン無し>` を付けて呼べば手元からできる**（200=通過、403「blocked」=未登録。2026-10-03 にアプリ署名鍵 8D:15:3B:…:EB:B8 とアップロード鍵 7F:AB:95:…:69:92 の両方で通過を確認）

- **1.6.9（53）は「アプリのアクセス権: 有効なログイン認証情報が提供されていない」で却下された（2026-11-01）**。証拠画面は海外カメラ（カリフォルニア科学アカデミー）の詳細で、プレーヤー枠が Google の「Sign in to continue to YouTube」になっている画面。YouTube は審査端末などデータセンター回線からの埋め込み再生に「ログインしてロボットでないことを確認」を出し、その「ログイン」が `target=_top` で WebView 全体を accounts.google.com へ遷移させていた（埋め込み WebView に NavigationDelegate が無かった）。対処（54）: `_YoutubeEmbedView` に `youtubeEmbedNavigation()` を付け、最上位フレームは自前 HTML（livecam-jp.local）以外へ移らせない、YouTube の URL は外部の YouTube で開く、accounts.google.com は枠内でも止める（`test/youtube_embed_navigation_test.dart`）。Play Console の「アプリのアクセス権」は「すべての機能を制限なく利用可能」のまま、再提出時の備考（英語）で「ログインは無い・サインイン画面は YouTube 側のボット確認」と説明する

## Crashlytics 対応の知見（2026-09-30追記）

- 1.6.0 (48) の報告 4 件の内訳: ①`-[__NSDictionaryM setObject:forKeyedSubscript:]`（背景スレッド・Runner フレーム無し）= **Firebase Analytics の実験取得（APMEExperiment→GULMutableDictionary）に nil が来るサーバー側の不具合**。firebase-ios-sdk#16728、2026-09-28 23:52 PDT にサーバー側で修正済み。クライアント側の対処不要（GoogleUtilities PR#249 で nil を無視する修正がマージ済み、リリースは 8.1.3 以降待ち） ②`FLTNewGoogleMobileAdsViewFactory createArgsCodec`（実体は同ファイルの「Could not find an ad with id … already disposed?」の @throw）= 画面を閉じた直後に AdWidget の platform view 生成が走り、先に dispose した広告を参照して落ちる → `ad_banner.dart` の `_disposeAdLater`（3秒遅延。テストは `adDisposeDelay = Duration.zero`） ③`GeolocatorApple.getPositionStream` の FlutterError = 追従中のストリームのエラー（位置情報オフ等）が未処理で `recordError(fatal: true)` に流れていた → `onError` で追従停止 ④flutter_map の `DiscreteTileRange._floor` は 1.6.0 で flutter_map を廃止したので旧版のみ
- **2026-11-24 追記（直近 7 日・iOS 309 人 / Android 129 人）**: iOS の最多は引き続き「Could not find an ad with id: 0」（9 人・全件が起動 1〜2 秒後）。真因は **`MobileAds.instance` に初めて触れたときプラグインが `_init` を送り、ネイティブ側の広告を全部破棄する**こと（ホットリスタート用の後始末。Android も同じ）。`_initAds` は 2 秒待ってから触れていたので、先に読み込んだ下部バナー（id 0）がネイティブ側だけ消え、iOS は AdWidget の生成で落ち、落ちない場合もその起動ではバナーが出ていなかった。対処: main.dart で runApp の前に `MobileAds.instance` に触れる（`initialize()` は従来どおり ATT の後）。`_disposeAdLater` の遅延破棄は別経路の保険として残す
- 同日の残り: Android の「libflutter.so が無い」「Glance の trampoline」「Billing の PendingIntent null」は Pixel 8 Pro＋Android 11 など実在しない組み合わせで、自動テスト端末とみられる（対処なし）。iOS の `GMSIOSGLContextPool` は機種 iPhone99,10 の 1 台だけ（同）。地震タブの `Null check operator`（非致命）は `_buildQuakeTab` が再読み込み中の `_quakes!` を遅延ビルドで踏んでいた → build 時点の一覧を使う
- Crashlytics の報告は API で読める（2026-11-24 に `firebasecrashlytics.googleapis.com` を有効化）: `GET https://firebasecrashlytics.googleapis.com/v1alpha/projects/livecam-jp/apps/<アプリID>/reports/topIssues` と `.../events?filter.issue.id=<id>`。`gcloud auth print-access-token` のトークンと `x-goog-user-project: livecam-jp` ヘッダを付ける
- **初回起動で地図が空のままになる不具合（2026-11-24、レビュー「何も表示されない」の有力な原因）**: cameras.json は転送 1.5MB（展開 16.5MB）で、`ApiClient.getJson` の 15 秒（本文の受信完了まで）に収まるには約 800kbps が要る。速度制限中の回線ではキャッシュの無い初回に必ず失敗し、案内も再試行も無かった。対処: cameras は 120 秒・status は 45 秒（`CameraRepository.catalogTimeout` / `statusTimeout`）、台帳が空の間は `CatalogLoadBanner`（取得中の表示／失敗時の文と再試行。`home_shell.dart` の最上部）を出す
- Crashlytics の「Fatal Exception: FlutterError」は main.dart の `PlatformDispatcher.onError` が未処理の Dart エラーを fatal として記録しているもので、アプリは落ちていない。ストリームの `listen` には必ず `onError` を付ける

## 冬のカメラ調査の知見（2026-12-03追記）

- スキー場・道路・冬の景色・お天気カメラ・社寺を 9 班で調べ、**171 台をユーザー判断で採用**（24,168→24,339）し、**33 台の配信枠を付け替えた**。内訳は静止画 59（うち長野県 12・岩手県 4 の道路）、YouTube 95、誘導型 17。ID は `curated-wn-y-*` / `curated-wn-s-*` / `curated-wn-w-*` と `curated-still-nagano-road-<事務所>-NNNN` / `curated-still-iwate-road-<名>`
- **新規のつもりの候補が、台帳にある停止中カメラの後継であることが多い**（同じ運営者が別チャンネルや新しい枠で配信し直している。草津温泉 湯畑・渋谷 ANN・郡上八幡・丸沼高原 天空テラスなど 7 件）。追加の前に、候補の近く（約 400m）にある承認済みカメラの動画を watch ページで確かめ、止まっていれば新規ではなく付け替えにする
- **SKIDAY（skiday.app）の静止画はカメラ ID だけで画像が決まり、URL の組織 ID は見ていない**。他のスキー場のページに同じ ID が貼られている例があるので、採用前に画像を目で見て場所を確かめる（壁や沢が写っていて外したものが 3 台、場所を決められず保留が 2 台）
- 利用者の判断で、転載・直リンク・無断転用を断る表記のあるサイトと、robots.txt が全面禁止のサイトに画像を置くカメラは、誘導型でも載せない
- 長野県 `pref-nagano-roadcamera.jp` は復旧後に地点が増えていた。北信は `CameraDef.js` の `cameraitem` の 3・4 番目の引数が経度・緯度、飯田は 0 のままなので地名から置いた（approx）
- 岩手県 `douro.com` の国道 107 号 4 台（北上土木センター）は画像の置き場が `kitakamidoboku/camera_img/<名>_s.jpg` で、`iwate_road` パーサの URL 規則に乗らないため curated_still.yaml に置いた
- 開業前で配信が止まっているスキー場 35 件と、年末年始・雪まつりの限定配信は再確認が要る（一覧はメモリ winter-camera-survey-2026-12-03）

## 津波の対象区域のカメラ（2026-12-19追記）

- 災害速報タブの津波の行は、震源（沖合）から 50km 以内のカメラを探していて「カメラがありません」になっていた（2026-12-19 利用者報告、北海道東方沖の津波予報）。**津波は対象区域（津波予報区）の海岸に近いカメラを出す**（`app/lib/ui/tsunami_cameras_screen.dart`、データ層 `app/lib/data/tsunami_areas.dart`）
- 対象区域は本文 `bosai/tsunami/data/<json>` の `Body.Tsunami.Forecast.Item[]`（区域コード・種別・`MaxHeight.TsunamiHeight` は "1"・"<0.2"・"10+"、`Condition` は「巨大」「高い」）。取れなければ list.json の `kind[]`（コードと種別）で代える。解除・津波なしの区域は出さない。並びは 大津波警報→津波警報→津波注意報→津波予報
- 区域の海岸線と名前は同梱アセット `app/assets/data/tsunami_areas.json`（`tools/tsunami_areas.py`。海岸線は気象庁 `bosai/common/const/geojson/tsunami.json`＝66 区域の MultiLineString、名前は多言語辞書の XMLコード表 AreaTsunami の行。openpyxl が要る）。津波予報区の見直しは数年に一度
- カメラは海岸・港湾なら海岸線から 3km 以内、それ以外は 1km 以内（河口・海沿いの道路）。海岸線は簡略化されていて、海岸・港湾カメラの 95% が 3km 以内に収まる。区域の境目のカメラは近いほうにだけ入れる。カメラが 1 台も無い区域は 2 つ（202 陸奥湾は海岸・港湾が 0、801 大東島地方は全部 0）
- 種別・高さ・「巨大」などの各言語訳は多言語辞書の公式訳。画面の注意書きも辞書の「海の中や海岸付近は危険です。」を使った

## 国内からしか届かないサイトの監視（2026-11-22追記）

- **GitHub Actions のランナー（海外 IP）からだけ接続失敗・403 になるサイトが 33 ホスト・617 台あり、全台が error で地図から消えていた**（岐阜県道路 200、福岡県河川 195、岩手県道路 75、CCN 41、三重県道路 35 など。last_ok_at は 2026-10-21〜22 に集中。その日に監視の設定は変えておらず、原因は未特定）。対処: `monitor/domestic.py` の `DOMESTIC_ONLY_HOSTS` に挙げたホストは GitHub 側で確認せず、国内で `python -m monitor.main --domestic [--shard N/10]` を回した結果（`data/status_domestic.json`、状態は `monitor/.state/hashes_domestic.json`）を `merge_domestic` で合成する（monitor/main.py と site/build.py の両方。SPEC 5.2）
- ホストを足す条件は「承認済みの全台が error・ランナーからは接続失敗か 403・国内からは中身が取れる」。一部の台だけ error のホスト（石川県道路・島根水防・e-yahiko など）は入れない。調べるときは 200 が返っても中身を見る（**福岡県は 200 で「システム休止中」の案内ページだった**。PHP の脆弱性対応で停止中、再開時期は不明。リストには残してあり、再開すれば国内側の監視が画像 URL を解決して自動で戻る）
- 国内の結果が 3 時間より古いと既定の扱いに落ちる（直接表示できる型は unknown で表示、監視解決型の高知水防 6・高島市 5・福岡 195 は非表示）。status_domestic.json の push だけで publish が走る
- 国内側の定期実行は `tools/domestic_monitor.sh`（`run` で 1 回実行、`install` で launchd に登録して毎時 12 分と 42 分、`uninstall`、`status`）。開発用の作業ツリーとは別に `~/Library/Application Support/livecam-domestic-monitor/repo` へ浅い clone を持ち、1/10 シャードを確認して 2 ファイルだけ push する。launchd と同じ最小環境（PATH=/usr/bin:/bin…）で確認から push まで通ることは確認済み。**launchd への登録はエージェントの権限では拒否されるので、ユーザーが `install` を実行する**
- 実際に止まっていて非表示が正しいもの（同日の内訳）: 川の防災情報 約1,170（準備中・欠測の札画像や 404）、YouTube 約920（配信終了）、京都府 chisuibousai 54（403）、鹿児島県 60（503）など

## 単独カメラの追加調査の知見（2026-11-22追記）

- 台帳に無い地点を配信元ごとに洗い直し、**239 台をユーザー判断で採用**（23,709→23,948）。内訳は静止画 112（うち福島県の道路・河川 35）、誘導型 103、YouTube 24。ID は `curated-cm-s-*` / `curated-cm-w-*` / `curated-cm-y-*` と `curated-still-fukushima-road-NNNN`
- **福島県 道路画像情報（fukushima-road.net）は地区ページごとに扱いが違う**。県中・県北・県南・石川・喜多方・相双の各ページは「各ページに掲載の写真・音声及び記事の無断転載を禁じます」を明記しているので不採用。明記の無い南会津（/maizu/）と富岡（/tomioka/）だけを curated_still.yaml に追加した。あぶくま高原道路（/kentyuu/abukuma/）は県中建設事務所の配下なので見送り。画像は会津と同じ `https://absv2.f-road.info/cs1/ms/cam{ID}m.jpg`（ID は 3 桁ゼロ埋め、4 桁はそのまま）。表示ページ `camViewA.php?CID=` の `<h1>` が名称、`画像更新日時` が鮮度。約 6KB の同一画像は「準備中」の代替画像
- **同じ channel_id の YouTube 候補は `normalize.dedupe` と `merge_candidates` が feed.url 一致で落とす**（live_match 違いでも落ちる）。同一チャンネルの別枠を足すときは `CuratedYoutubeParser().discover(None)` の候補から `to_record()` で直接レコードを作り、`apply_bulk_approval` に渡す
- curated_still.yaml の誘導型（`feed_type: web_page`）にも `image_url` が要る（`test_curated_still_yaml` が全件に要求。`feed_url` と同じ値でよい）
- `apply_bulk_approval` のあとは `tools/fill_municipality.py` をかける。「県違い」と出た新規は座標か prefecture を直す（今回は斑尾高原＝県境、伊丹空港＝兵庫県伊丹市）
- **愛知県 川の防災情報（kasen-aichi.jp）の河川カメラ 51 台を採用**（2026-11-22、`crawler/sources/aichi_kasen.py`、ID `aichi-kasen-<局番号>`）。一覧 `CameraList_<N>.html`（N は 1〜5 と 8）に 93 局あるが、画像が `https://cam.river.go.jp/…` の約 40 局は国の簡易型カメラなので拾わない。県の画像は `Images/CameraImage/<名>.jpg` 固定で約 10 分更新（5 分あけた 2 回取得では 3 分の 1 しか変化しない）。座標は公開が無く、個別ページの「住所」をジオコーディング（approx）。住所が「中川区…」と市名抜きのものは名古屋市を補う。五条川（春日）は同日に単独カメラとして先に採用済み（同一 URL なので候補に出ない）
- **宮崎県の河川監視カメラ 134 台**（`miyazaki_kasen` パーサ、kasen.pref.miyazaki.jp）。https は接続できず http のみ。画像は固定 URL で、番号 300 未満は `/camera/CamData/Now<NNN>.jpg`、300 以上は `/cameraData/now/now_<NNN>.jpg`。一覧 JS の `actionlist` が 1/2 の局は「調整中」の札なので拾わない。座標は公開されていないので、県全体の設置図のピクセル位置をアフィン変換している（kawabou の水位観測所と名称・河川が一致した 13 台で較正、誤差の中央値 160m・最大 1km）。**設置図の画像（itv_ken_000.jpg）が差し替わったら係数を取り直す**（パーサが errors に出す）。河口の橋は逆ジオコーダが空を返すので municipality を手で入れる（美々津大橋 → 45206）
- **宮城県 河川流域情報システムの河川カメラ 40 台**（`miyagi_kasen`、dobokusougou.pref.miyagi.jp）。画像 URL は `camera/miyagi/<area{N}_cam{M}>_<撮影時刻14桁>.jpg` で 10 分更新。撮影時刻は全台共通・area/cam は台ごとに固定なので、monitor は 1 台分だけ POST `/miyagi_sp/camera`（スマホ版ページ自身の問い合わせと同じ形）で最新時刻を取り、残りは組み立てる。**feed.type は既存の `camidx_latest` を流用**（アプリの更新なしで出すため。monitor/main.py がホスト名で見分ける。feed.url はスマホ版の個別ページ、camera_ref が画像の固定部）。台帳は固定の表（県設置 42 台のうち、準備中の江尻橋と、位置を決められない大江川遊水地を除く）。座標は対になる水位観測局の位置（approx）。同日に誘導型で入れていた 6 台（curated-cm-w-*）はこちらに置き換えた
- 冬だけ動くスキー場のカメラを多く含む（琴引・ちくさ高原・八幡平は開業前で配信休止中のまま channel_id 登録）。開業後に配信の題名と live_match（キロロ・札幌国際）が合っているかを見直す

## 全国多角調査の知見（2026-09-30追記）

- 星空・気象/牧場・自然/街・庁舎/交通・文化/産業・季節の5班＋鉱脈4班（CATV/自治体ネットカメラ/日中再点検・港/運営者横展開）で計 987 台を採用（21,954→22,941）。手順は scratchpad の GUIDE.md 方式（テーマ別エージェント→検証済み YAML→build_batch.py で curated_*.yaml に追記→crawler --source→review_cli の apply_bulk_approval）。季節限定・時期待ちの再確認リストはメモリ camera-survey-2026-09-30-followups に置いた
- **ケーブルテレビ局のサイトポリシーにある「一般的な無断転載禁止条項」（CCN岐阜・伊那谷ねっと・CTY/CNS・NCT で同一文面）は、ユーザー判断で出典明記のうえ静止画を直接表示**（福井・広島・道路情報提供システムと同じ扱い）。個別に「許可なく複製・使用を禁じます」と明記する UCV、二次使用禁止を明記する富士河口湖町（KTV 防災カメラ）、自社プレーヤー/HLS の中海テレビ・入間・JCV は誘導型。河口湖駅前（町防災カメラ）も誘導型に統一済み
- 誘導型の同一ページ複数台は URL にアンカー（`#camN`）を付けて区別する（入間ケーブル。CC9 と同じ）
- 東京港総合ポータルの周辺道路カメラ（`portal-tokyoport.jp` `livecamera/image?cameraid=<エリア>&id=<番号>`、青海7・品川5・大井18・中防4）は名称一覧が `js/camera.js`。座標は交差点名からの推定
- 自治体の Canon/Panasonic 直公開の当たり方: `site:lg.jp "SnapshotJPEG"`、`"live/index.html?Language=1"`、`"viewer/live/ja/live.html" 町`。`GetOneShot` が "Unknown Operator" を返す機種は `image.cgi`。日田玖珠九重の共同システム（`webcamera.city.hita.oita.jp/camN/-wvhttp-01-/`）は画像パスがカメラごとに違うので各 `cameraN.html` の IMG SRC を読む
- JCV 上越の一覧 XML `media.jcv.co.jp/onesrc/livecam/town_joetsu_clist.xml`（cid・住所・lat/lng）。可児・テレビ松本は Google My Maps の KML（`google.com/maps/d/kml?mid=…&forcekml=1`）で全点の座標が取れる
- いちごECO発電所（全国約37台）は規約に転載禁止＋リンク前連絡があり導線も撤去済み → **2026-09-30 ユーザー判断で見送り**（照会もしない。再提案不要）
- 放置された「配信予定」枠（足寄町 2024-02）に /live が解決される問題は monitor 側で対処済み（/streams のライブ印優先）

## 国道50号カメラ調査の知見（2026-09-20追記）

- 国道50号（前橋〜水戸）の国交省カメラは 栃木3台（宇都宮国道: 足利陸橋・大平高架橋・小山大橋、mlit_ktr_road）と 茨城4台（常陸河川国道: 岡芹IC・福原・小原(和尚塚)・大塚、curated-still-lcdb）で、道路情報提供システム(CD83)の50号7台と一致＝全て収録済み。**群馬区間（高崎河川国道事務所）の50号カメラ（阿左美仲交差点・西久保町交差点・矢部富若歩道橋、旧URL `takasaki/camera/03015241C0xxxx.jpg`）は2026-09時点で配信終了（404）**。高崎の現行ページ（takasaki_index009）は国道17号・18号のみ
- 群馬県「ライブカメラ画像一覧」(kendobousai-gunma.jp/photo) は「写真・画像等の無断使用を禁じます」明記 → 不採用
  - 同県の YouTube 配信「ぐんまの道路ライブカメラ」（7 チャンネル、埋め込み不可）は別扱いで、2026-12-03 に配信中の 45 件を誘導型（`video_id` + `embed: false`）で収録。1 チャンネルが複数地点を同時配信するため `channel_id` にはしない。配信枠が替わったら video_id を付け替える
- **ケーブルテレビ株式会社（CC9・栃木市/館林/結城/筑西/古河）の地域カメラ 44台**（`cc9.jp/community/livecamera/`、静止画 `cc9.jp/lc/web-cam/lifecam_*.jpg` 約1分更新）。リンク規定が「リンクは必ずトップページへ」のため画像直接表示ではなく誘導型（`#panel_tochigi` 等のパネルアンカー付き）で採用（curated_still.yaml）。まず国道50号の2台、続いてユーザー指示で残り39台（重複の藤岡大橋を除く）を追加し計41台。座標はまとめサイト掲載値か地名からの推定（approx）。**同一 feed_url の候補は crawler が重複として落とす**ので誘導型は URL にアンカーを付けて区別する
- review_cli の `--bulk` は件数入力の確認プロンプトがある（非対話なら `echo <件数> |` で渡す）。review_cli の保存は台帳の並び順を変えて diff が3万行になるので、HEAD の順序を保って追記し直した

## アプリ内お知らせバナーの運用（2026-10-04追記）

- `data/notice.txt` の本文が manifest の `notice` として配信され、地図上部のバナーに出る（閉じると同じ文言は再表示されない）。**先頭行に `until: YYYY-MM-DD`（JST、その日まで有効）を必ず付ける**（2026-10-04 ユーザー要望: 閉じられなくても7日で取り下げる）。`site/build.py` の `_notice()` が期限超過で None を返し、monitor が30分ごとに publish を起動するので翌日0時台に自動で消える。アプリ側の変更は不要。`tools/tests/test_notice.py` が期限行の有無を検査する
- notice.txt は publish.yml の自動起動パスに入っていないので、掲示・文言変更は `gh workflow run publish.yml` で手動配信する（取り下げは期限で自動）
- **強制アップデートは `site/build.py` の `MIN_APP_VERSION`**（manifest の `min_app_version`）。アプリは PackageInfo の version（ビルド番号なし、例 1.6.5）を `isVersionBelow` で比較し、下回ると閉じられないダイアログでストアへ誘導する。site/** の変更なので push すれば publish が走る。両ストアで公開が済んでから上げる（2026-10-08 に 1.6.5 へ）

## 通信節約モードと復帰時の最新化（1.6.5、2026-10-07追記）

- **通信節約モード**（`app/lib/data/data_saver.dart`、設定 SharedPreferences `data_saver_mode`=auto/on/off）。自動は「端末の省データ設定（iOS 低データモード=NWPath.isConstrained / Android データセーバー=isActiveNetworkMetered かつ restrictBackgroundStatus ENABLED。MethodChannel `livecam/native_config` の `isLowDataMode`）」か「特別警報エリア在圏（`viewerInSpecialWarningArea`）」で入る。効くもの: 一覧のサムネイル非表示（`AppState.thumbUrlFor`）、YouTube はサムネイル＋タップで再生（`_YoutubeGate`）、レイヤー自動更新停止、死活状態 5→15分・「いま起きていること」10→30分。**詳細画面の静止画にはもともと自動更新タイマーが無い**（refresh_sec は表示文言のみ）
- 死活状態は manifest の `status_lite`（ok 以外だけ）を優先して読み、載っていないカメラは `default_state` の ok 扱い（`StatusFile.statusOf`）。起動時は cameras まで読んだ時点で地図を出し、status は後から反映
- **復帰時の最新化**: main.dart の resumed → `AppState.onResumed()`（前回 refresh から2分以上なら refresh、`resumeTick` を進める）。地図は「いま起きていること」と時刻レイヤー（節約中はレイヤーだけ更新しない）、詳細は60秒以上経った静止画と水位グラフ（`WaterLevel.invalidate`）を取り直す。Timer.periodic はバックグラウンドで止まり復帰直後に発火しないので、復帰の合図を別に持つ

## 河川カメラの水位グラフ（1.6.4、2026-10-04追記）

- 詳細画面に川の防災情報の最寄り水位観測所の直近48時間グラフ（2026-10-06 時点 6,190台・観測所3,006。国交省 CCTV は画像URLに番号が無く台帳 id `kawabou-<scamId>` から番号を取る。当初これが漏れて CCTV 約4,700台が対象外だった）（`app/lib/ui/water_level_card.dart`、取得は `app/lib/data/water_level.dart`）。対象は台帳に `water_level: {obs, dist_m}` が付いた河川カメラ（`tools/water_stations.py` が一度限りで付ける。規則: 観測所マスタの scamId 一致＝併設 → 同一市町村・同一河川コードの最寄り 3km 以内）。観測所の名称・座標・基準水位は `data/water_stations.json` → `site/v1/water_stations.json`
- **川の防災情報の内部ファイル**（`https://www.river.go.jp/kawabou/file/files/` 配下、SPA 内部なので構造変化に注意）: 観測所マスタ `master/obs/stg/<obsFcd>.json`（lat/lon・scamId・rsrvStg/warnStg/spclWarnStg/dngStg/fldStg）、現況 `tmlist/stg/YYYYMMDD/HHmm/<obsFcd>.json`（10分スロット。最新スロットは未生成のことがあるので3つさかのぼる。obsValue=最新、min10Values=10分値 新しい順 約8時間、predstgValues=予測）、過去 `tmlist/past/stg/YYYYMMDD/<obsFcd>.json`（時間値 約7日）、市町村の観測所一覧 `obslist/obs/twnlist/<twnCd>.json`（obsStg に rvrCd と基準水位、scam/cctv に scamId と rvrCd。座標は無い）、全市町村 `map/twn/twnarea.json`（twnCd = prefCd*1000 + JIS下3桁）
- **水位の値はサーバーで収集せず端末が詳細画面を開いたときに直接取る**（同サイトは規約でツールによる定期収集を控えるよう求めている。対応付けの一度限りの取得も 1.2 秒間隔・控え付き）。時刻は "2026/10/04 22:30" の JST 壁時計を素の DateTime のまま扱う
- 基準水位の各言語訳は気象庁多言語辞書に無いため独自訳（en は MLIT 英語サイトの用語）。色は 待機=緑 / 注意=黄 / 避難判断=橙 / 危険=紫（危険警報と同じ）
- **欠測は `stg: 0`＋`stgCcd: 140` で届く**（値が null にならない）。`stgCcd≠0` の値は捨てる（2026-10-07 札幌 石山でグラフが 0m に落ちていた）。**水位を標高（T.P.）で表す観測所がある**（石山は 104m 台、基準水位も 107.5/108.3m。マスタの `zeroHigh` が 0/null で `altiStdCd` は判別に使えない）。観測値か基準水位が 30m を超えたら標高表示とみなし「標高（海面からの高さ）で表されます」の注記を出す（`WaterLevelSeries.isElevationBased`）。cm ではない
- 見た目の確認はウィジェットテストで `FontLoader('Roboto')` に `/Library/Fonts/Arial Unicode.ttf` を読ませ、`ThemeData(fontFamily: 'Roboto')` で golden を書くと文字が出る（既定の Ahem フォントは四角になる。`tester.view.physicalSize` は devicePixelRatio で割った論理サイズになることに注意）

## 海岸・港湾カメラの波の予報（1.6.7、2026-10-12追記）

- 詳細画面に「波の予報（<一次細分区域>）」カード（`app/lib/ui/wave_forecast_card.dart`、解析と取得は `app/lib/data/wave_forecast.dart`）。対象は category が coast / port の国内カメラ。データは気象庁の府県予報 `bosai/forecast/data/forecast/<官署>.json` の `[0].timeSeries[0].areas[].waves`（3日分の文。海に面さない区域には無い）。カメラの municipality → area.json の class20（5桁＋"00"。政令市は区コード→市コードへも寄せる）→ class15 → class10 → 官署。area.json の取得と階層は `app/lib/data/jma_area.dart`（`JmaAreaNames`、bosai_screen から切り出し）。官署ごとに30分のメモリ控え、復帰時に取り直す
- 文の解析は「後」「時々」「一時」「未満」「うねりを伴う」「ただし 〇〇 では …」。解析できない文は日本語では原文、他言語は原文＋「（日本語）」。訳語は気象庁多言語辞書（波高・うねり・今日/明日/明後日）、「未満」「時々」「一時」は独自訳
- **波高・周期の実況は正式に取れる経路が無い**（2026-10-12 調査）: ナウファス（国交省港湾局）は robots.txt が全面 Disallow で取得不可（使うなら港湾局へ照会）、気象庁 bosai/wave（沿岸6地点）は 2026-03-25 で更新停止、海上保安庁「海の安全情報」は出典明記で商用可だが波高は64地点中6地点だけ・座標は公開ドキュメントの無い内部 API。**潮位は気象庁 `bosai/tidelevel` が使える**（`const/tide_area.json` に166地点・緯度経度、`data/tide/tide_obs_<YYYYMMDD>_<地点>.json`、天文潮位 `const/tide_astro/tide_astro_<年>_<地点>.json`、更新 `data/tide/tide_time.json`。港湾局65・海保20地点の潮位を含む。単位 cm・TP。`tide` 配列の時間刻みは要確認）

## 河川・ダムカメラ座標の見直し（2026-10-05追記）

- 推定座標の河川・ダム（静止画・誘導型）1,202台を4班で見直し。F（鳥取・国交省）268台・G（県システム）218台を反映済み。**公式座標の所在**: 鳥取 `tori-bousai.jp/arcgis/kasenkanshi2.geojson`（feature id＝画像URLの `kasen/camera/NNN/`。道路同様に座標は元から一致）、和歌山 `geojson/wakayama_camera.geojson`＋`chitenconfig/CameraList.csv`（YouTube 誘導型も観測所名で一致。旧座標は約450m の一定ずれ＝日本測地系の疑い）、沖縄 `bousai-kasen.pref.okinawa.jp` の `dat_js/DBDAT_inf.js` cam[]、山形 新サイト `/map/servlet/bousaiweb.servletBousaiMap?dk=4`（ダム。dk=15 は河川カメラ101局）、徳島 県総合地図提供システム WFS（layer_id=1834、市町村層 1838 に未収録約40台）、兵庫 kasenkanshi の dam_detail `data-latitude/longitude`（トップの data-setting に河川カメラ417台の座標）、広島西部山系砂防 `cctv/index.php` の `map.setMarker(lat,lng,…,'cNNN')`、鬼怒川ダム統管 `kinudamu/daminfo/script/comnTbl.js` の CctvTbl。ダム管理所系は Wikidata P625（同名項目は旧座標20km以内で絞る）＋台帳 kawabou のダム本体カメラで本体位置（approx）
- **横浜市水防災（mizubousai.city.yokohama.lg.jp、camidx_latest）は神奈川県のカメラも載せており、川の防災情報（kawabou-3035850xx 等）と二重登録になる**（2026-10-06 利用者報告。同名・300m以内の20台が画像一致度0.98以上で同一→横浜市版を退役）。横浜市サイトから取り込むときは市設置分だけにする
- **cam.river.go.jp 直リンクの lcdb 由来カメラは `master/obs/scam/<id>.json` が 404 なら川の防災情報に無い旧番号**（9桁で1始まり）。81台を退役（同地点は kawabou-* の新番号で収録）。国交省事務所の直リンク版と kawabou 版が同一カメラとみられる重複候補39組は未整理（F_river_mlit_results の duplicate_of）
- 京都府 chisuibousai（54台）は 2026-10-04 時点で全URL 403「メンテナンスのため利用停止中」→ 再開後に座標調査。山口 y-bousai 58台は公式座標が小数3桁のみで approx 据え置き
- 並列調査では Nominatim・Wikidata・Overpass が同一IPで 429/504 になる。班をまたぐときは 3〜6秒間隔にする
- 再調査（2026-10-05）: 県境の6台は管理者の所在で県を決めた（槍ヶ岳山荘→岐阜県高山市、下久保ダム→埼玉県神川町、木野警報所→広島県大竹市、下筌ダム→大分県日田市のまま、高野龍神スカイライン→和歌山県田辺市）。逆ジオコーダの判定と食い違う県境施設は手で反映する。国交省直リンク版と kawabou 版の重複36組は画像の相関（0.94以上）で同一と確認し直リンク側を退役。**残り**: 登川長大橋・荒川穴渕は kawabou 側の画像復旧を確認してから退役、長崎河川国道23台・日田市6台・CTY 11台は公開情報に位置が無い、京都府 chisuibousai 54台はサイト停止中（403）、hiroshima-road-157 は一覧に無いが画像は更新中なので継続

## 道路カメラ座標の全国見直し（2026-10-04追記）

- 道路カメラで座標が推定（approx）だった2,149台を情報源ごとに5班で見直し、**1,280台を置き直し**（exact 約900・approx 約380）。手順と結果は scratchpad（消えたら本節の情報源一覧から再現）。反映は台帳 cameras.json と curated_still/youtube.yaml の lat/lng（人手台帳は `accuracy: exact` を付けると exact になる。**curated_still.py は 2026-10-04 まで一律 approx を付けていた**ため、鳥取の公式 GeoJSON 由来265台まで「位置はおおよそ」表示だった）
- **公式座標の所在（パーサ化の候補）**: 国交省は道路情報提供システム `pcImage_<CD>_1.html` の kokudoJson（CD81〜90 で全1,926台、名称・路線・管理ID gis_point 付き。事務所サイト版との照合は名称正規化＋路線＋距離）、北勢国道 名阪ライブカメラと沼津河川国道は Google My Maps の KML（description に静止画URL）、浜田河川国道 `road-view/ini/douro_cameras.txt`、鳥取 `tori-bousai.jp/arcgis/yukinavi2.geojson`、広島 `getWinter.php?camera=true&romen=true&area=all&sort=sortno`（lat/lon 付き）、山口 roadinfo.pref.yamaguchi.lg.jp の getCamera JSON（ido/keido）、長野県道路気象情報 4事務所は Gmap.htm 内スクリプト（clat/clon）、秩父は Google マップ埋め込みの `!2z`、石川みち情報ネット API、JCV 上越 XML、CCN 各ページの地図埋め込み、伊那谷ねっと一覧の `lat=/lng=`、可児・テレビ松本・静岡県道路公社・にし阿波の My Maps KML、上天草市防災 API（load_camera_meta）、東京港は `images/camera/map_*.png` と `js/camera.js` の coords を基準点で幾何補正
- **地図画像型**: 新潟 live-cam はトップの地図アイコンを河川カメラ48台（kawabou exact）でアフィン較正（±300m）、三重 douro は事務所別の模式図を市町境界マスクで較正（±300〜600m）。宮城 roadgis・静岡土木・南小国・葛巻はイラスト地図で照合不可
- **交差点名は Nominatim で「交差点名だけ」（「交差点」「市名」を付けない）で検索し、都道府県・市町村で検証すると当たる**（ユーザー指摘どおり交差点名付きは正確に置ける）。Overpass は当日 timeout 続きで実用にならず
- **NEXCO iHighway の誘導型257台**: URL の `x=/y=` は手描きデフォルメ路線図のピクセル座標で地理座標に変換できない（アフィンでも残差10km超）。座標は ①NEXCO東日本ドラとらの `lonlat`（日本測地系ミリ秒→WGS84）127台 ②OSM の IC/JCT/SA/PA 名（路線・県一致・一意）97台 ③区間の両端 IC の直線補間（approx）の順で決めた。**IC 名を一般の地名検索にかけると取り違える**（小樽の余市IC が香川、古川IC が愛媛、松原IC が鹿児島、玉川IC が福島に置かれていた。18台は都道府県から修正）。鳥栖JCT 方面別4台は同一地点のまま
- 残課題: 長崎河川国道38台（位置図が番号付き画像）、和歌山・紀勢・三重・岐阜国道60台（個別座標あり・公式無し）、静岡/長野 avis/宮城/南小国/葛巻の大字名のみ約90台、CTY 23台（模式図）、`hiroshima-road-157` 田尻町は一覧に無く退役候補、石川 lcdb の画像 id 付け替え（52→213, 34→212、149〜153 は停止）、municipality の誤り（新宇治川放水路呑口→39386 等は反映済み）。NEXCO iHighway 257台は別途
- 座標調査の補助に `tools/poi_lookup.py`（OpenPOI API＋国土地理院で都道府県一致を検証。店・宿・駅・名前付き施設に強く、自然物・ランドマークは弱い。座標は approx 扱い、保存時は licenses/attributions を併記。Nominatim の 429 の代わりに使う）

## 栃木県道路カメラの座標修正（2026-10-04追記）

- 宇都宮の利用者から「環状線の各アンダーのカメラの場所が全然合ってない」と報告。栃木県道路ライブカメラ（kendo.pref.tochigi.lg.jp/roadcctv、59台）は一覧に座標が無く市町村名でジオコーディングしていたため、同じ市の複数台が市役所付近の同一座標に集まっていた（最大32km ずれ）
- **PC版の地域別地図 `map/map01〜08.html` は地理院標準地図タイル（z11）を 840×525 に並べた画像で、カメラは `img#imgNNN` の CSS left/top**。地図画像を地理院タイルのモザイクと正規化相互相関で照合して原点を求め（`crawler/sources/tochigi_road.py` の GEOREF）、アイコンの指す点は左上から (-1, +18) px（`#mainPanel` の 2px 縁＋脚の位置。OSM の同名アンダーパス12地点で実測）。県の手置きなので精度は ±300m（OSM 同名地点との残差 中央値 340m）→ approx。OSM に同名の単独地点があり 700m 以内の 10 台はその座標にして exact
- 同じ手口は「静止画の地図にアイコンを CSS で置く」型の自治体サイト全般に使える。較正の手順: ①地図画像を保存 ②地理院 `xyz/std/{z}/{x}/{y}.png` を候補ズームでモザイク化 ③エッジ画像の NCC で (z, ox, oy) を求める（第2ピークとの比が10倍以上なら確定）④OSM の同名地点でアイコンの基準点を決める。全県地図 map00.jpg は別種の画像で照合できない
- 宇都宮市内の他の approx（文化会館・下野新聞・livecamera24 等）は施設名からの推定で妥当な範囲

## 千葉市カメラ調査の知見（2026-09-21追記）

- 千葉市内の公開カメラは少ない。河川は千葉県の簡易型河川監視カメラ4台（都川2・葭川・村田川。川の防災情報 ownCd=3073、県内168台は全て収録済み）のみで、**千葉市が独自に公開する河川カメラ・道路カメラは無い**（市の「地下道冠水情報システム」pub.os-alert.info/chiba/devmap は通行可/注意/止めの状態表示だけで映像なし。将来の情報源候補）。国交省千葉国道事務所のライブカメラは柏市の国道16号と道の駅とみうらだけ、道路情報提供システム(CD83)にも千葉県のカメラは無い
- 高速は NEXCO の iHighway 誘導型（千葉北IC・大宮IC・貝塚IC）。**貝塚IC が大阪府貝塚市の座標（OSM ジオコーディングの取り違え）で登録されていた**のを千葉市若葉区へ修正。iHighway 由来の座標は同名地名に注意
- YouTube: 本千葉町交差点（個人 hare teka、channel_id 登録）を追加。稲毛ヨットハーバー（千葉市スポーツ協会）は収録済み。bayfm 幕張・UQ 海浜幕張・ちーサービス緑区・千葉大学・東京情報大学は休止/調整中、千葉ポートタワーの旧ライブ（kankou.city.chiba.jp）は消滅
- **livecamera24.jp 系（運営者未特定）の4台（若葉区小倉町・中野町、中央区新宿・中央港）は 2026-09-21 ユーザー判断で採用**（curated_youtube.yaml、channel_id 登録、削除依頼即応）。同系の沖縄本島南部7本も同じ判断で追加できる。**同日夜に小倉町・中央港・本千葉町交差点は playableInEmbed=false（運営者が他サイト再生を無効化）と判明し誘導型（web_page、URL=channel/live）に変更**。curated_youtube.yaml の `embed: false` でパーサが誘導型を出す。livecamera24 は配信IDが日内でも変わるので watch URL ではなく channel/live を使う（サムネイルは出ない）。朝日新聞LIVE「千葉市街」は配信枠が消えたため退役（curated_still.yaml をコメントアウト）。**YouTube を追加したら埋め込み可否（watch ページの playableInEmbed）を必ず確認する**
- **印旛沼（2026-09-22 北印旛沼東岸の堤防決壊・西印旛沼が管理開始以来最高の5.04m）**: 川の防災情報・利根川下流河川事務所・水資源機構に印旛沼本体/印旛放水路/流入河川のカメラは無い（鏑木橋・馬渡・新妻・利根川3地点のみ）。追加したのは 京相農園の決壊箇所臨時ライブ（成田市、埋め込み可、停止しうる）・酒々井町 国道51号横断（誘導型）・佐倉市八木（livecamera24）。**同日に実装**: 佐倉市 河川等監視カメラ3台（feed.type `sakura_bosaicam`。`wholemap.json` の STATIONS[].CAMERA.PICT_ENCODED の base64、ICON_FLG 501 のみ有効。monitor は mie_douro と同じ `_mie_bytes` 経路、アプリは `_MieDouroView` の sakura 形式）、八千代市 1号幹線水位監視カメラ3台（feed.type `yachiyo_kansen`。`No1〜3.php` の最初の `<img src="cameraN/連番.jpg">` を monitor が解決し status.json の image_url で配信。kochi_suibo と同じ経路）。1.5.3 からアプリ再生対応。水位は川の防災情報 ofcCd=3073 obsCd=64（西印旛沼）/65（北印旛沼）
- **千葉県 YouTube 一斉点検（2026-09-23、70台）**: 38台に問題（配信終了20・非公開/エラー2・配信待機4・時間外7 など）。配信枠の更新13台・日替わりID（流鉄・木更津）をチャンネル登録化・退役11台（review.status=rejected）。**酒々井町上下水道課の排水路カメラはチャンネルの一覧に出ない（限定公開）が動画は配信中**。点検は watch ページの `playabilityStatus.status`（UNPLAYABLE=記録閲覧不可、LIVE_STREAM_OFFLINE=開始待ち、LOGIN_REQUIRED=非公開）と `isLiveNow`、後継はチャンネル `/streams` の lockupViewModel で探す
- ウェザーニュース（千葉市内28か所）は規約第9条で画像転載不可だが、**外部ページへの誘導型（web_page）なら可**（石垣で前例あり）。座標はページに無いので町名からの推定になる

## 地下道（アンダーパス）冠水状況の知見（2026-09-21追記）

- `tools/underpass.py` が5分おき（bosai-notify.yml）に自治体の公開センサー情報を取り `data/underpass_status.json` に書く。**段階（通行可0/注意1/止め2/不明-1）が変わったときだけ更新**して publish を起こす（時刻だけの変化では書かない）。site/build.py が `site/v1/underpass_status.json` へコピー。アプリは `app/lib/data/underpass.dart` → 地図レイヤー `MapLayerKind.underpass`（色付きピン＋タップで状態・情報源リンク）と「いま起きていること」カードの行（注意・止めがあるときだけ）
- 情報源: 千葉市地下道冠水情報システム（オサシ・テクノス「フィールド監視システム」 `pub.os-alert.info/chiba/devmap/JSONlist4`、map_marker.alarm_level が正）と 静岡市「しずみちinfo」（`shizuokashi-road.appspot.com/pub1/flood/underpath`。WebAPIRoot は resources/config_pub.xml、API はオープンデータ提供）。**しずみちinfo の AlertMode は「正常」しか実測できていない**（注意/警戒/通行止の表記は推定でキーワード判定。初回の実発生時に確認する）。全国的にはリアルタイム公開は稀（多くは冠水想定箇所マップのみ）。os-alert の他テナント（sendai/nagoya 等）は JSON なし
- 状態表示は映像ではないので、アプリでは「現地の道路情報板と交通規制に従う」注意書きを必ず添える
- **静岡市「しずみちinfo」は 2026-09-30 にサービス終了**（appspot ごと 404。市の案内は「10/1 以降は静岡県道路通行規制情報提供システムを利用」）。取得失敗のまま 19 か所が灰色の「不明」で 6 週間残っていたので、2026-11-12 に情報源・解析関数・フィクスチャを外した。市内の地下道 19 か所は静岡県の冠水想定箇所 42 に全部含まれる（県側は巴町を JR・静鉄に分け本陣道を加えた 20 か所）ので地点は消えないが、市のセンサーによる注意・警戒の段階表示は無くなった。**静岡県（douro.pref.shizuoka.jp）は 2026-10-22 ごろからシステムメンテナンスで 503**（案内は「11月中旬の再開を見込む」）。廃止ではないので情報源は残してある。再開後に `kansui.json.php` が同じ形で取れるか、42 か所が不明から通行可に戻るかを確認する。**取得失敗が続く情報源は `data/underpass_status.json` の `fetched_at` が古いままになる**ので、点検はそこを見る
- **2026-09-21 ユーザー決定: アンダーパスに限らず、冠水センサーを導入している自治体の冠水も見える化する**。レイヤー名は「道路・地下道の冠水状況」。さいたま市の冠水センサー40か所（place_type 6、s0=1 で「冠水を検知」= level 2）を含め、市サイトが検知中に赤線で出す「想定される冠水範囲」（`data/FLine.geojson`）を点の `lines`（[[lat,lng],...] の配列）で配信し、アプリは注意以上のときだけ道路に沿った太線で描く。更新判定の signature には lines の本数も入れてある（初回配信のため）。市サイトの一覧でオレンジ行は「冠水センサーである」印で検知中の意味ではない（検知中かは地図アイコン色か詳細で判る）
- **冠水センサー再調査（2026-09-21、平面道路・内水氾濫・スマートシティ基盤を軸に4班）で 柏市 RisKma（浸水センサ28、`Origin` ヘッダ必須）・みち情報ネットふくい 冠水情報（9、静止画と同じ扱い）・加古川市オープンデータAPI（アンダーパス2、規約指定の一文を出典に含める）・佐世保市道路冠水モニタリング（市道9、トップ HTML の meta に JSON）を追加し、続いて掛川市（道路冠水観測装置7。「営利目的利用不可」の規約があるがユーザー判断で採用・出典明記）・平塚市 RisKma（4）を加え、**通行止め区間を地図に落とす**要望で 静岡県（`kansui.json.php`。冠水規制区間を WKT/EPSG:3857 から `lines` に変換、想定箇所42は level 0 で常時表示）と 兵庫県道路規制情報（KML 座標＋地域別一覧の「災害時」「気象状況」区分の行を RID で結合し、冠水/大雨系の理由だけ。線は無い）を追加（2026-09-21）。見送り: 戸田市 ArcGIS（国交省 c-sensor と同じデータ）、佐賀市 浸水情報提供システム（規約なし・座標が16MBの TopoJSON のみ。市へ照会すれば候補）。**RisKma の総当たり（2026-09-21）**: 1,695 市区町村・都道府県のローマ字で `*.riskma.jp` を DNS 解決し26テナントを確認（証明書ログには出ない）。浸水センサ型（type 43）があるのは柏市・平塚市（4か所、採用）・静岡市（`shizuoka.riskma.jp` は職員向け「巴川予測システム」へ転送、122か所あるが不採用）だけ。高崎・つくば・秩父・沼田・王寺・苫小牧・東京・光は API が拒否され、画面スクリプトにも浸水センサ機能が無い。伊達・田村は職員向け、袋井・宝達志水・新居浜・佐久穂・白石町・富山市・八王子は水位/カメラ/雨量のみ。手順: `dig <slug>.riskma.jp` → `data.riskma.net/bosai/observatories?domain=<host>`（Origin ヘッダ必須）で type を集計。福井の三本木アンダーは state.id=1 でも表示名「冠水なし」なので表示名を正としている
- **全国調査（2026-09-21、47都道府県＋総務省調査＋メーカー事例）の結果、センサー状態を機械可読で公開しているのは 千葉市・静岡市・さいたま市・高松市・兵庫県の5者だけ**。兵庫県道路総合管理システム（`RoadLan/InternetGeneral/Map/SubmergenceMap.aspx` の KML、styleUrl #1通常/#2注意/#3通行止/#99故障、県管理25か所。免責のみで転載・リンク制限なし）、さいたま市水位情報システム（`ja/place.json`＋`data/water_level_latest.json`、CC BY 4.0、道路22か所。平常時 -0.30m で降雨時だけ注意0.1/警戒0.2m を超える）、たかまつマイセーフティマップ（Geolonia 中継 `cityos-kawaga-takamatsu-FloodSituation/messages`、市オープンデータ CC BY 4.0。中継エンドポイントは開発者ドキュメント非掲載）を追加済み。国交省「浸水センサ表示システム」(c-sensor.river.go.jp、アンダーパス397基) は**二次利用不可・ツール収集お断り**のため不採用。岐阜県「道の情報」は同等の API（`api/getUnderpath`）を持つが公開画面が off・全地点欠測で県へ照会が要る。静岡県の `kansui.json.php` は冠水を原因とする規制区間（センサー状態ではない）。仙台市・奈良県・浜松市は職員更新の告知/規制情報のみ、名古屋市はカメラ画像のみ（規約同意画面あり）。他は静的な冠水想定箇所マップだけ。予防的通行規制（レベル4連動）を導入する自治体が2026-09以降増えているので、Web公開の再確認は年1回程度で足りる

## 道路の通行規制レイヤーの知見（2026-09-21追記）

- **2026-09-21 ユーザー決定: 冠水センサーと国交省の規制は1つのレイヤー「道路の通行止め・規制」に統合し、色＝原因（冠水=青/土砂=茶/雪=水色/気象=紫/その他=灰。雪は 2026-11-23 のユーザー要望で気象から分けた。積雪・凍結・なだれ。1.7.7+66）、チップで原因の絞り込み、塗りつぶし＝通行止め／白抜き＝規制・注意／小さい丸＝センサー正常**（`app/lib/data/road_closures.dart` の `RoadClosures.merge` と `classifyCause`。原因語の分類表はここ）。旧 `MapLayerKind.underpass` / `roadRegulation` の描画コードは残すが選択肢には出さない。「いま起きていること」の冠水行は統合レイヤーを冠水フィルタで開く。出典一覧ページには国交省の行も載せる

- `tools/road_regulation.py` が monitor.yml（30分おき）で国交省「道路情報提供システム」の現在の通行規制を集約し `data/road_regulation.json` → `site/v1/road_regulation.json`（detail_cache は配信から除く）。アプリは `app/lib/data/road_regulation.dart` → `MapLayerKind.roadRegulation`（規制区間の線＋起点ピン、詳細シート）
- **取得の仕組み**: `pc/pcTukokisei_83_1.html` の script src に5分ごとに変わる `backup/<yyyymmddHHMMSS>/<乱数>/` があり、`<dir>TukoKisei/<1次メッシュ>.json` に規制配列（座標・区間の GeoJSON・コード類）。路線名・区間・原因の文字列は `pc/pcTukokiseiDetail_<same_tukokisei_info_id>.html` の div.detailData（複数ブロック）から取り、一度取った分は detail_cache に残す。**詳細ページは Content-Type に charset が無く requests が ISO-8859-1 と誤判定するので `content.decode("utf-8")`**（初回に文字化けで路線名が空になった）
- 対象は工事（原因事象 05/06/07）・冬期通行止（規制内容 01＋詳細 002）・予定（実施状況≠1）を除いた災害・気象・事故等。国道だけでなく高速道路会社・都道府県から提供された規制（「通行止（都道府県道）」等）も含まれる。2026-09-21 時点で338件（通行止め222件）
- 線は Douglas-Peucker（約13m）で間引く（間引き前は4.8万点・配信1.2MB）。1次メッシュ137個は台帳のカメラ座標から生成した固定リスト
- 高速道路（NEXCO iHighway の JSON。原因「雨・災害・地震」等、区間は IC 名、座標はタイル座標）、静岡県・兵庫県・福島県の規制システムは未統合の候補。JARTIC は月次 CSV のみ

## 定期実行の知見（2026-08-28追記）

- **GitHub Actionsのcronは間引かれ・停止することがある**（2026-08-26〜27に5分cronが数時間おきになり、最後は8時間停止。大阪の大雨危険警報の通知が遅れた）。公開リポジトリで実行枠の問題ではなく、GitHub側のスケジュール取りこぼし
- 対策として**ユーザーのGAS（Google Apps Script）から5分おきに`bosai-notify.yml`、30分おきに`monitor.yml`を`workflow_dispatch` APIで起動**している（Fine-grained PAT: livecam-jp限定・Actions Read/write）。GitHub側のcronは予備として併存。実行履歴で`workflow_dispatch`が5分ごとに並んでいれば正常。止まっていたらGASのトリガー/トークン期限(無期限設定)を疑う
- **台帳の再取得は配信側で1日1回に丸めている（2026-10-07）**: site/build.py の `delivery_version()` が manifest/cameras.json の version を UTC 日付だけにするので、日に何度 push・publish しても利用者の再取得（gzip 1.4MB）は1日1回。日中の座標修正・退役はそのまま push してよい。**台帳を変えた当日（UTC）は日付だけの版、日付が変わったら完全な時刻の版で配信する（2026-12-21）**。変えた日に 1 回、翌日（JST 9 時すぎ）にもう 1 回の再取得になる。日付だけのままだった頃は、同じ日の 2 回目以降の変更が次に台帳を変える日まで届かず、12/20 に足したカテゴリ「空」が、その日の早い版を取った端末で 0 件のままだった。**災害時の緊急追加・取り下げ依頼・誤案内の修正は `python tools/mark_urgent.py` で台帳の `urgent_version` に現在の version を写してから push する**（完全な時刻の版番号で配信され、次に台帳が変わるまで保たれる。2026-10-10: `gh workflow run publish.yml -f urgent=true` は2分後の定期 publish に上書きされて利用者に届かなかったため、この方式に変えた。workflow の urgent 入力はその1回だけ効く互換用）。30分ごとの publish（死活状態・都度解決型の画像URL・YouTube の配信ID）はこれまでどおり必要なので止めない
- 配信の軽量化: build.py の `slim_camera()` がアプリの読まない項目（review・first_seen・last_updated・fallback.type・空値）を落とす（gzip では 6% 減、圧縮前は 30% 減で端末の読み込みが軽くなる）。`status_lite.json`（ok 以外と image_url/video_id/live を持つものだけ、gzip 88KB）を manifest の `status_lite` で配信し、1.6.5 以降のアプリが読む。旧アプリ用に status.json も残す
- 台帳の公開(publish)は全ユーザーに1MB(gzip)の再取得を発生させるため、1日1回程度にまとめる
- **監視は10シャード制（1台あたり約5時間に1回）なので、ハッシュ履歴48件は約10日分**。凍結判定は「履歴全件が同一」ではなく「末尾の同一区間の先頭から6時間以上（＋日の出跨ぎ）」で行う（2026-09-07 栄橋の不具合報告: 配信元が19時間止まっても ok のままだった）。配信元サーバが同じ画像を毎回新しい Last-Modified で返すため、ヘッダでは検知できない
- **監視は1回20分の時間予算（`monitor/main.py` の BUDGET_SEC、環境変数 MONITOR_BUDGET_SEC）**。通常18分かかり、川の防災情報を確認する1日4回の枠（UTC 6/12/18/0時台）は台数が増えて timeout-minutes 25 を超え、その回の結果が全部捨てられていた（2026-10-06 修正）。予算を過ぎたら新しい確認を始めず保存する。川の防災情報は後ろに回すので、溢れるのはそちら。GitHub Actions 側の障害（「The job was not acquired by Runner」）では待ちの実行が cancelled になる（こちらの問題ではない。githubstatus.com で確認）
- **画像が止まって 30 日を過ぎたカメラは監視が error にしてアプリの地図・一覧から隠す**（`monitor/check.py` の `LONG_FROZEN_DAYS` / `_hide_long_frozen`。配信が戻れば次の確認で自動で再表示、季節営業は翌シーズンに戻る）。2026-10-17 に、1 年以上止まっていた 107 台（福岡県河川の休止中・北上川ダム・太陽光発電所・灯台・宮峠・紀勢国道・八木山バイパスなど）と金華山灯台（「公開を終了しました」画像）を退役（rejected、YAML はコメントアウト）。60〜364 日止まりの 98 台は季節もの（スキー・桜・ミズバショウ）や長期休止が混ざるので退役せず、自動非表示に任せた。日数は当初 90 日で、2026-11-27 に 30 日へ縮めた（1 か月止まったカメラが札付きで地図に残るため）
- 中部地整(cbr.mlit.go.jp)の道路カメラは配信停止中に「現在、この地点の画像配信は行っておりません」を HTTP 200 で返す → dHash を PLACEHOLDER_HASHES に登録済み（フィクスチャ cbr_road_placeholder.jpeg）
- **川の防災情報の休止プレースホルダは 2 種類ある**（2026-11-09 利用者質問「北海道の『ただいま調整中です』はずっとこのまま？」）。登録済みだった橙字「カメラ画像が取得できませんでした。」のほかに、青字「ただいま調整中です。」（master の `pause: 1`、dHash が 3 ビット違いで PLACEHOLDER_MAX_DISTANCE=2 をすり抜けていた）があり、北海道 580・岩手 114・山形 101 台の県カメラが 10 月下旬の冬期休止で一斉にこれになったのに ok／frozen（半透明）のまま地図に出ていた。北海道開発局（札幌・旭川・帯広開建、ダム、道路情報提供システム）は別絵柄「調整中です」（作業員とキツネ）。両方を PLACEHOLDER_HASHES に登録（フィクスチャ kawabou_pause_placeholder.jpg / hokkaido_mlit_placeholder.jpg）。積雪地の県河川カメラは冬期休止（10月下旬〜翌春）が普通なので、春に自動復帰する

## カメラ調査の知見（2026-08-29追記）

- **ライブカメラDB(livecam.asia)索引経由の取込**は tools/livecamdb_index.py（索引）→ tools/livecamdb_ingest.py（一次ソース確認）→ scratchpad の build_*_yaml.py / merge.py / approve_batch.py（消えたら再作成）で流す。座標はGoogleマップ埋め込みの `!2z`（マーカー実位置）を優先、`!2d/!3d` は中心で約200mずれる
- **YouTubeチャンネルの現在ライブは `/streams` の ytInitialData から取れる**。2026-08時点で一覧は `lockupViewModel`（`contentId` + `thumbnailBadgeViewModel.badgeStyle == THUMBNAIL_OVERLAY_BADGE_STYLE_LIVE`）に変わっており、旧 `videoRenderer` は出ない。索引由来の「チャンネルURLのみ」記録はこれで6割程度が現在の枠に解決できた。ニュース番組・院内番号案内・ペット部屋などカメラ映像でない配信が混ざるので名称/タイトルで除外する
- **埼玉県川の防災情報と和歌山県河川雨量防災は同じJWAテンプレート**（`geojson/<pref>_camera.geojson` + `chitenconfig/CameraList.csv` + 固定URL `hyoujidata/camera/<ID>.jpg`）。`crawler/sources/jwa_river_cam.py` に県設定を足すだけで他県も対応できる。埼玉はkawabou由来と同一地点が72件あり保留中（候補のnoteに「kawabou重複候補」）
- **みち情報ネットふくい・ひろしま道路ナビは転載禁止文言があるが、ユーザー判断(2026-08-29)で静止画の直接表示を継続**（端末が直接取得・出典明記）。県へ照会中（docs/inquiries_2026-08-29.md）。回答が「不可」なら誘導型（福井 `camera.html?id=`・広島 `camera_detail.php?id=`）に切替える
- 掲載元システムの利用条件・取得構造の調査結果は docs/research_2026-08-29/system_parsers_terms.md（静岡SIPOS・名古屋市は要照会、NTTルパルクは不可、山口・島根・福岡は実装可/条件付き）

## アプリの知見（2026-08-29追記）

- **Dartの `DateTime.parse` は `+09:00` 付き文字列をUTCに変換して返す**。気象庁のファイル名（JST）を組み立てるときは明示的にJSTへ戻す（アメダスで9時間前のデータを読んでいた）。**UTCフラグ付きの値の `.hour` / `.month` をそのまま表示してはいけない**（防災タブの震源表示が9時間ずれていた）
- **時刻は「絶対時刻(instant)」と「JSTの壁時計(wall clock)」の2種類しか作らない**。壁時計は `app/lib/util/jst.dart` の `jstNow()` / `toJstWallClock()`（**素のDateTime**で返る）を使い、URL・ファイル名の組み立てと素の日時との比較にだけ使う。`DateTime.now().toUtc().add(9h)` の戻り値をそのまま比較に使うと9時間ずれる（暑さ指数で実発生）。全面点検の結果と原則は [docs/time_audit_2026-09-01.md](docs/time_audit_2026-09-01.md)。Python側は JST の aware datetime に寄せる（`jst_today()` / `parse_jma_time()` / `as_utc()`）
- **気象庁のタイル（雨雲 hrpns・降水短時間予報 rasrf/rasrf24h・キキクル land/inund）は偶数ズームしか生成されない**（各 properties.xml の `zoomUse="even"`、maxNativeZoom 10〜11）。奇数ズームや z12 以上で同じ z を要求すると透明タイル（334バイト・HTTP 200）が返り何も描画されない（2026-09-08 不具合報告「キキクルが遠目でしか出ない」）。`EvenZoomTileProvider`（app/lib/data/even_zoom_tile_provider.dart）が奇数ズームでは1段下の偶数ズームの親タイルを取得して該当4分の1を拡大して返す（TileLayer は 256px のまま・maxNativeZoom 10）。**時刻更新でレイヤーの key を変えない**こと（urlTemplate の変更なら flutter_map が前の画像を残したまま差し替えるが、key を変えると一瞬消える）。設定ファイル: https://www.jma.go.jp/bosai/risk/ の `table/risk.properties__*.xml`、nowc/kaikotan も同様
- **積雪レイヤー（2026-09-16）**: 気象庁「今後の雪」のタイル `bosai/jmatile/data/snow/<basetime>/none/<validtime>/surf/{snowd|snowf24h}/{z}/{x}/{y}.png`（解析積雪深・解析降雪量）。targetTimes.json は実況（basetime==validtime）と予測が混在し降順とは限らないので `JmaLayers.latestSnowTime` で最新実況を選ぶ。偶数ズーム限定（snow.properties zoomUse="even"・maxNativeZoom 10）で雨雲と同じ扱い。凡例色は `bosai/snow/images/legend_deep_snowd.svg` / `legend_deep_snowf24h.svg` の実値（積雪深 5/20/50/100/150/200cm、24時間降雪量 10〜70cm）。9月は全面透明で見た目の確認は初雪待ち
- **洪水キキクル（flood）の PNG タイル `surf/flood` は全国常に透明**。気象庁の表示は pbf（ベクタ）の河川線で、PNG は `flood_mesh`（メッシュ形式）のみ描画がある
- 気象庁の24時間降水量タイル(rasrf24h)の配色しきい値は 〜50/50/80/100/150/200/250/300mm（1時間雨量の 10/20/50/80… とは別）。凡例・ラベル色はタイル画素とアメダス実測値で照合済み
- **地震情報の市区町村コード（list.json `int[].city[].code`）は政令指定都市を区単位で返す**（1410200=横浜市神奈川区）が、名前を引く area.json の class20s は「横浜市北部／南部」等の単位しか持たないため区名が引けず「市区町村 14102」と出ていた（2026-09-17）。総務省「全国地方公共団体コード」から生成した区名テーブル `app/lib/data/ward_names.dart`（20政令市171区、生成は `tools/ward_names.py`）を下敷きにして解決する。区の再編（浜松2024等）があれば再生成する
- **地震レイヤーの「各地の震度」（1.7.2、2026-11-08 要望。ウェザーニュースの地震情報画面に倣う）**: 震源をタップしたシートで地震を選ぶ（または災害速報タブの地図マーク／`navigationRequest = 'map/quake/<eid>'`）と、その地震だけを震源の×印＋各地の震度の色付き丸数字で描く。データは list.json の各報の `json` 欄が指す詳報 `bosai/quake/data/<json>`（震源・震度情報 VXSE53/5k）の `Body.Intensity.Observation.Pref[].Area[].City[].IntensityStation[]` に観測点ごとの震度と座標 `latlon` がある（震度速報 VXSE51 には無い）。`lib/data/quake_detail.dart` がズームに応じて 地域（<7.5）→ 市区町村（<9.5）→ 観測点 に集約（代表点は配下観測点の平均座標・震度は最大）。詳報は選んだ地震だけ 1 回取ってメモリに控える。`QuakePoint.detailJson` は市区町村別震度（`int`）の付く最新報の json 名。期間チップの代わりに見出し（Key `map_quake_selected`、戻る `map_quake_back`）を出す。震源の×は `_capMarkers` の後に足して必ず残す。Hypocenter の Coordinate 末尾（-40000）は深さ m（0 は「ごく浅い」）。**各地の震度のマークは角丸四角（`dotGlyph(square: true)`）**で、丸のカメラ束ねピンと見分ける（2026-11-08 ユーザー要望: 震度からカメラを探すのでカメラ側は変えない）。観測点名末尾の「＊」（気象庁以外＝自治体・防災科研の観測点の印）は `stripStationMark` で外して出す（ユーザー判断: 表記不要）
- quake/list.json の「顕著な地震の震源要素更新」報は cod が度分形式（`+3559.9+14005.7`）。同一eidの複数報は震度が空の報が混ざるので、値の埋まっている項目を合成し最大震度を採る（`JmaLayers.mergeQuakeReports`）
- **都度解決型の追加（2026-08-29）**: `shimane_suibo`（島根県水防情報。`dyn/camera/camera.json` 1リクエスト→`dyn/camera/<日付>/<時刻>/camera_l/<point>.jpg`、saitama_flood型）、`fukuoka_kasen`（福岡県河川防災情報。座標は `river2/map/data/gisItv_0.html` 埋め込みの itvJson(Shift_JIS)、https失敗のためhttp取得）、`yamaguchi_kasen`（一覧ページ型。サーバのDH鍵が弱く `crawler/sources/base.py` の LegacyTlsAdapter が必須）。いずれもアプリの FeedType 配線済み（リリースまで再生非対応表示）
- **監視は HTTP 200・image/* でも本文0バイトを失敗として数える**（石川県道路カメラで停止中カメラが空ファイル配信）
- 運営者不明分の再調査結果は docs/research_2026-08-29/operator_unknown_resolved.md。転載禁止で不採用にした運営者（yamagata-road.net・tollroad-saga・fujikichi 等）と、事前相談文言で見送った臼杵市・高砂市を記録。kawabou 重複候補（埼玉72・福岡24・島根1）は candidates.json に保留中

## 鍵・権限の守り（2026-10-13 点検で設定）

- **Google Maps の API キーは別プロジェクト `livecam-jp-509900`（番号 799882569675）**にあり、Firebase の `livecam-jp` とは別。キーはアプリに同梱されるため抜き取れ、iOS/Android のアプリ制限はヘッダで偽装できる。対策として Cloud Quotas で日次上限を設定済み: Places Autocomplete 2,000 / Place Details 1,000 / Text Search 100 / Nearby 0、Routes ComputeRoutes 1,000 / RouteMatrix 0（`cloudquotas.googleapis.com` の quotaPreferences、`ignoreSafetyChecks` 2種が必要。gcloud alpha は対話確認で止まるので REST で設定）。課金アカウント「Firebase のお支払い」に月 3,000 円の予算（50/90/100%・予測超過で通知）。上限で止まると国土地理院・openrouteservice へ自動で切り替わる
- **FCM の送信は専用サービスアカウント `fcm-sender@livecam-jp.iam.gserviceaccount.com`（役割は Firebase Cloud Messaging API Admin のみ）**。鍵は GitHub の環境 `production`（保護ブランチ＝main からの実行だけが使える）の Secret `FIREBASE_SERVICE_ACCOUNT`。bosai-notify.yml・push-test.yml・**ranking.yml** が `environment: production`（ranking.yml は 2026-10-13 の移設で付け忘れ、Secret が空のまま「スキップ」で成功し続けて全国ランキングが 10/13〜11/2 の 20 日間止まった。同 SA は Firestore（views/favs の読み取り・削除）も使うので `roles/datastore.user` が要る。2026-11-03 に `gcloud projects add-iam-policy-binding livecam-jp --member=serviceAccount:fcm-sender@... --role=roles/datastore.user` を依頼）。旧 `firebase-adminsdk-fbsvc`（sdkAdminServiceAgent）の鍵とリポジトリ直下の Secret は廃止。権限の確認は購読者のいないトピック `test-only` へ送って 200 を見る（本番トピックには送らない）
- main ブランチは強制 push と削除を禁止（PR 必須にはしていない: monitor/bosai の自動コミットと直接 push を使うため）。GitHub アカウントの 2 要素認証はユーザー側で管理
- 残る前提: 配信データ（台帳・お知らせ・min_app_version）はリポジトリを信頼して動く。官公庁カメラは http が約 1,000 台あり平文通信を全面許可（画像の差し替えは起こりうるが端末の乗っ取りにはならない）。アプリ内 WebView は YouTube 埋め込みと NEXCO iHighway の2か所だけ

## Push通知の運用ルール（2026-08-30追記・厳守）

- **本番トピック（special-warning / danger-warning / snow-warning / quake* とその都道府県別）へテスト送信をしてはならない**。一般ユーザー700人超に「【テスト】」通知が届く事故を起こした。切り分けは必ず `push-test.yml` の **mode=send + token指定（直接送信のみ）** で行う。トピック経路の確認が必要なときは、本番と別のテスト専用トピック（例: `test-only`。アプリは購読しない）を使うか、ユーザーに事前に確認を取る
- push-test.yml は token 指定時にトピックへ送らないよう修正済み。topics の既定値も空
- **bosai-notify.yml の checkout は `ref: main` を付ける（2026-12-26）**。既定は起動時点のコミットなので、前の回が長引いて待たされた回が、前の回の保存した通知状態（`data/bosai_notify_state.json`）を読まずに同じ通知を送り直す。島根県の大雪警報が 1 分おきに 2 通届いた（前の回の checkout が 16 分かかった）。状態ファイルを読んで動く workflow を足すときも同じ。市区町村通知の collapse の識別子も、送信時刻の分から警報の発表時刻（`snow_report_stamps`）に変えた。同じ発表を 2 回送っても端末で 1 件に置き換わる。全国・都道府県トピックの通知（特別警報・危険警報・雪・洪水予報）は宛先と文面のハッシュ（`content_collapse`）、地震は `quake-<eid>` を collapse にした

## ハザードマップ・避難場所の知見（2026-08-30追記）

- **ハザードマップ**は国土地理院「重ねるハザードマップ」のPNGタイル（`https://disaportaldata.gsi.go.jp/raster/<ID>/{z}/{x}/{y}.png`、z2〜17、データ無しは404）。ID一覧は https://disaportal.gsi.go.jp/hazardmap/copyright/opendata.html。土砂災害は `05_kyukeishakeikaikuiki` / `05_dosekiryukeikaikuiki` / `05_jisuberikeikaikuiki`（`_data/<県>`付きは県別）。東京中心で試すと土石流タイルは404だが大阪・広島では200（無いだけ）。凡例色はポータルの凡例画像の画素値（app/lib/data/hazard_layers.dart）。月次の `hazard-check.yml` がID一覧とタイル応答を前回(`data/hazard_layers_seen.json`)と比較し、変化時に Issue を作る。`tools/hazard_check.py` の APP_TILE_IDS は hazard_layers.dart と手動同期
- **避難場所**は国土地理院の全国一括CSV（`hinanmap.gsi.go.jp/hinanjocp/defaultFtpData/csv/mergeFromCity_2.csv`=指定緊急避難場所(災害種別フラグ)、`mergeFromCity_1.csv`=指定避難所。市町村別ファイルのURLは取得不可）。`tools/shelters.py` が県別JSON `data/shelters/<JIS>.json`（キー n/a/lat/lng/f/s）と index.json を生成、`shelters.yml` が毎月1日にLast-Modified変化時だけ再生成→publish。site/build.py が `data/shelters/` を `site/v1/shelters/` へコピー（`tools.shelters.sync_site`。**publish環境に requests は無いので遅延import**）。アプリは表示中の県分だけ取得し一時ディレクトリに version 付きでキャッシュ（app/lib/data/shelter_layers.dart）
- 利用条件: 国土地理院コンテンツ利用規約（出典明記）。避難場所は「最新でない場合がある・市町村に確認・災害種別ごとの指定」の注意を伝える必要あり（初回ダイアログ＋凡例下の免責で対応）
- **川の防災情報(kawabou)は「ツール等による定期的なデータ収集はお控えください」と規約に明記**（https://www.river.go.jp/kawabou/kwb_apend/html/caution.html 2026-08-31確認）。死活監視は `monitor/main.py` の `_skip_low_freq` で **1日4回（UTC 18/0/6/12時台＝JST 3/9/15/21時台）に制限**している。同サイトの他データ（Lアラート避難情報・水位JSON）を使う場合も同じ頻度方針を守ること
- **道路情報提供システム(mlit_roadinfo, 1,145台)は規約に「各画像への直接のリンクはご遠慮ください」の記載があるが、2026-08-31のユーザー判断で直接表示を継続**（福井・広島と同じ扱い）。国交省から是正等の連絡があった場合に誘導型へ切替える。規約: https://www.road-info-prvs.mlit.go.jp/roadinfo/pc/pcWhenUsing_00_0.html

## 防災拠点データの知見（2026-08-31追記）

- **給水拠点・防災備蓄倉庫・消防水利は国による全国集約が存在しない**（デジタル庁の自治体標準オープンデータセットは様式のみ）。自治体オープンデータをCKAN横断（BODIK ODCS ほか）で集める `tools/facilities.py` を実装。出力は `data/facilities/<JIS>.json`（キー n/a/lat/lng/k/o/s、`s` は県ファイル内 `sources[]` の添字）＋ index.json、`facilities.yml` が毎月1日に更新→publish
- **2026-08-31 ユーザー判断: 消防水利（消火栓・防火水槽）は対象外**（一般利用者向けでないため）。残る給水拠点905・備蓄倉庫109の計1,014件は**4都県8自治体**（船橋市/東京都水道局・墨田区・品川区・練馬区/名古屋市・豊田市/彦根市）のみ。カバーが狭いため**アプリの防災拠点レイヤーは 1.2.0 では非表示**（`app/lib/ui/map_screen.dart` の `showFacilitiesLayer=false`。実装は残してあり、配信データのカバーが広がったら true にする）。月次収集は継続
- 座標が無いデータは国土地理院AddressSearchで補完（`g:1` を付与）。`data/facilities_geocache.json` にキャッシュ済みなので次回以降は速い
- **robots.txt で `/api/` を禁止している札幌市・横浜市のポータルはクロールしない**（SPEC C4。`BLOCKED_PORTALS` に記録）
- **XLSX対応済み（2026-08-31）**: `read_xlsx()`＋`resource_format()`＋`xlsx_error()`。**148,871件→339,670件 / 22県→24県 / 78→91自治体**。伸びの9割は東京消防庁の消火栓・防火水槽（178,255件・座標あり）。自治体XLSXは1ファイル複数シート・先頭に説明行が数行あるのが普通なのでシートごとにヘッダ行を探す。**format欄よりURLの拡張子を優先**（XLSと書いて実体xlsxが実在）。旧形式XLSはマジックナンバー(`D0CF11E0`)で弾いて理由をrejectedに残す
- **山口県 `yamaguchi-opendata.jp/ckan` を追加**。**CKANの配布時robots.txtは `User-agent:*` に `Disallow: /api/` を含むので、素のCKANを立てている自治体はほぼ全部クロール不可**（岐阜・神奈川・秋田・金沢・港区など16件を`BLOCKED_PORTALS`に記録）。BODIKが使えるのは`/api/`禁止をSogou/Baidu等のUAグループ限定に書き換えているから
- **JISコードより「文字で書かれた県名」を優先する**（`rows_to_records`）。紀美野町の消防水利XLSXは市区町村コードが`030306`で、コード優先だと603件まるごと岩手県に飛んだ
- 埼玉・岡山・広島・島根・宮城は dataeye系ポータル（`/ckan_api/`・robots全面許可）に消防水利がありrobots的には取れるが、**パッケージにライセンス欄が1つも無い**ためSPEC C5に従い不採用。利用規約を確認できれば5県増える（次の一手）
- **YouTubeカメラの一斉点検（2026-08-31）**: 2,686台を watch ページの isLiveNow ＋ チャンネル `/streams`（`https://www.youtube.com/channel/<UC..>/streams` の形式でないと404）で判定し、追従201・退役240。要確認91台（営業時間のみ配信の施設カメラ・冬季のみのスキー場など。深夜に確認したため）は docs/research_2026-08-31/youtube_health.md に一覧。**日中に再確認する**こと。非公開/削除の69件はチャンネルIDが取れず自動追従不可（運営者名から新枠を探せば復活できる）

## 海外カメラ調査の知見（2026-09-02追記）

- 海外カメラは `crawler/curated_world.yaml`（人手台帳）→ `curated_world` パーサ → cameras.json。ID は `world-<sha1(video_id)[:8]>`。**yaml でコメントアウトしただけでは cameras.json から消えない**（8/31 退役分が残っていた）。退役時は cameras.json からも除去し version を更新する
- 2026-09-02 の調査で第1波 +454台・退役136台、第2波（空白地帯・ランドマーク・絶景）+402台（22,341台、海外1,032台）。手順・鉱脈・見送り理由・**YouTube枠が無い有名地点の公式カメラ一覧（静止画/独自プレーヤー。curated_still 化の候補）**は docs/research_2026-09-02/world_cameras.md。取り込み/点検スクリプト（`merge_world.py` / `health_world.py` / `retire_follow.py` / `apply_plan.py`）は scratchpad に置いたので消えたら同文書を元に再作成する
- **SkylineWebcams・feratel・EarthCam は個別カメラの YouTube 配信をやめ巡回コンピレーションのみ**になった。同運営者の個別枠は復活しない前提で扱う。Explore.org は動画IDを別カメラに付け替える（名称と映像が食い違う）ので定期点検が要る
- YouTube watch ページは並列取得で 429 になる。2〜3秒間隔＋429時30〜90秒待ちで安定。調査エージェントの WebSearch は1セッション200回で上限に達するので、後半は YouTube 検索結果ページ（ライブ絞り込み）と既知チャンネルの `/streams` 追跡が有効
- 追従判定のタイトル一致は誤マッチする（例: ハミングバード→ワシの巣、カホンパス→ジョージア）。自動追従は必ず目視で精査する
- cameras.json に同一動画IDの二重登録が12件ある（主に `curated-lcdb-*` と既登録の重複）。未解消
- 宗教団体が画面に聖句・祈りのテロップを重ねるカメラは中立性の観点で不採用。メッカ・メディナはサウジ放送庁の公式チャンネルのみ（再配信多数）。モスクワ中心部の24h固定カメラはYouTube上に無い（ロシアの都市カメラは VK/Rutube に移行）
- **世界遺産・名峰・絶景調査（2026-10-15、3班）で111台をユーザー判断で全採用**（YouTube 38・静止画 73。班間重複3件は除外）。鉱脈: Webcam Nepal（エベレスト街道10本）、Mount Washington Observatory（5本＋コグ鉄道）、Roundshot（ツェルマット9・ユングフラウ9）と Panomax（`panodata.panomax.com` の固定画像、22本）、NPS の `webcams-*`、USGS HVO（キラウエア・マウナロア）、Yosemite Conservancy の pixelcaster、skilouise（レイクルイーズ4本）。静止画は `curated_still.yaml` の `country` 付き（prefecture "99"）。operator が「(推定)」のまま採用したのは ツェルマット モンテローザ・Panomax 8本（掲載ページに運営者の記載が無く Panomax GmbH の著作権表記のみ）
- **feed.type `roundshot`（都度解決型）**: 固定入口 `https://<host>.roundshot.com/cams/<id>` が最新の日付入り画像 `.../yyyy-mm-dd/hh-mm-ss/..._full.jpg`（3〜5MB）へ 302 する。monitor（`crawler/sources/roundshot.py`）が入口へ HEAD（リダイレクトは辿らない）して Location の `_full.jpg` を `_half.jpg`（約0.2〜1.5MB）に置き換え、status.json の `image_url` で配信する。解決に失敗した回は前回の image_url を保って確認を続ける。アプリは FeedType と `imageUrlFor` の配線が要る（別担当）

## 沖縄・離島カメラの知見（2026-09-03追記）

- 沖縄の離島は**公開カメラ自体が無い島が大半**（慶良間・粟国・渡名喜・伊平屋・伊是名・北大東・久高・竹富・波照間・与那国(灯台以外)）。石垣島に集中。詳細は docs/research_2026-09-03/okinawa_cameras.md
- 石垣島の個人・企業チャンネルは配信枠が頻繁に切り替わる。1チャンネル1配信なら **youtube_channel（チャンネルID）で登録**すると追従不要（730交差点・離島ターミナル・舟蔵・空港FI・YAEYAMA LIVE・hotel cava・球美の里はこの形）
- 国内の取り込みでは市町村名→JISコード変換が必要（沖縄41市町村の表は取り込みスクリプト内。震度連動の市区町村カメラ一覧に効く）
- 自治体HPの「一般的な著作権表記」は転載禁止文言ではないので静止画の直接表示可（東村防災カメラ）。明示的な転載禁止（ウェザーニュース規約第9条、arksystem）は誘導型か不採用
- 運営会社名を確認できない設置事業者（livecamera24.jp 系）は見送り。特定できれば沖縄本島南部に7本追加できる（**2026-09-30 更新**: livecamera24 は設置者が月額を払う有料の設置・配信代行サービス（初期費用0円〜・月額1万円〜、視聴は無料）。運営会社名は未特定のままだが、ユーザー判断で全国375チャンネルを channel_id で全数採用。埋め込み不可（playableInEmbed=false）は誘導型。解約で配信が止まるので監視の非表示に任せる）

## 宿泊予約サイト導線の知見（2026-09-03追記）

- カメラ詳細「この付近の宿を探す」は観光系カテゴリ（scenic/coast/volcano/healing）と海外カメラのみ。設計と実機確認項目は docs/hotel_links_1.4.1.md
- **広告と宿導線を伏せる条件は「利用者が特別警報（レベル5）の発表エリアに居る」**（`AppState.viewerInSpecialWarningArea`。2026-09-03 ユーザー決定）。カメラの所在地では判定しない（県外の人が警報エリアのカメラを見るのは普通、復旧期は宿を出す方が支援になる）。現在地は発表中だけ `data/viewer_area.dart`（許可済みの最終既知位置→国土地理院逆ジオコーダ `mreversegeocoder.gsi.go.jp`）で求め、**不明（位置情報オフ等）なら無条件で出す**（警報時ほどアクセスが増えるためのユーザー判断）。危険警報（レベル4）は対象外
- **じゃらんのキーワード検索は Shift_JIS のパーセントエンコード限定**（UTF-8 は0件）。`tools/hotel_keywords.py` が気象庁 area.json から `app/assets/data/municipalities.json` を生成して同梱。市町村合併時に再生成
- 楽天トラベルの座標検索は日本測地系の秒（f_ido/f_kdo）＋宿泊日必須。JTB は県パス必須。各社URLの実測は docs/research_2026-09-03/hotel_deeplinks.md
- **VC の referral は中継の VIEW_URL が固定LPでも vc_url が最終的に優先される**。curl で確認するときは `atrrd…resolve?u=` の中の entry.php に `&vc_url=` を付けて追う
- 宿サイトの有効/無効も products.json の `merchants`（jalan/rakuten_travel/jtb/expedia）で切替
- **国内カメラの municipality（JIS 5桁）は約5,100件が未設定だった**（2026-09-03 時点）。`tools/fill_municipality.py` が国土地理院逆ジオコーダで補完する（控え: data/municipality_geocache.json、県違いは書かずに報告）。新規取り込みで municipality を付けられなかったときはこれを回す。じゃらん導線と震度連動の市区町村カメラ一覧に効く
- **気象庁 r8 map.json の一次細分区域コードのキーは `areaCode`**（`code` ではない）。`AppState.parseSpecialWarnings` は官署×dataTypeCode で最新報を採る
- **アフィリエイトの明示は画面に出さない**（備え・宿導線とも）。利用規約 site/terms.html 第6条とプライバシーポリシー第5条でカバーする（2026-09-03 ユーザー判断）。新しい購入導線を作るときも画面内表記は不要、規約の記載範囲に含まれているかだけ確認する

## 災害情報Xアカウントの知見（2026-09-07追記）

- 自治体・国の機関の災害情報Xアカウントは `data/x_accounts.json`（採用: prefectures / municipalities / national_offices、調査用: candidates / excluded / unresolved_prefectures）。**アプリ内にポストは出さず外部Xを開くだけ**（X APIは従量課金・埋め込みは未ログインで表示されない）。運営主体の種別（type）は必ず併記する
- 配信は `tools/x_accounts_publish.py` → `site/v1/x_accounts.json`（採用分・表示に要る欄だけ。type が official / national / gov_related 以外は落とす）。アプリは `app/lib/data/x_accounts.dart` が取得し6時間はメモリ控え、失敗時はディスク控え
- **採用条件は「県サイトのSNS一覧など一次ソースに掲載されていること」**。ハンドル名の推測で見つかる「〇〇県防災」の多くは個人・休眠・別自治体。防災専用が無い県は県の総合公式を `dedicated=false` で載せる（アプリで「総合アカウント」と併記）
- 実在確認は `tools/x_account_verify.py`（x.com の og メタデータ）。投稿確認 `tools/x_account_posts.py` は429が出やすく1件4分以上空ける
- 国の機関（河川事務所等）は管轄が複数県にまたがるので `area_codes` 配列で持つ（例: 江戸川河川事務所 = 11/12/13）
- **X のポストをアプリ内に出す目的で Angelic-Angel（sh1ma/Angelic-Angel。ログイン Cookie と非公開の通知 API で X の通知を転送する常駐ツール）を 2026-10-05 に調査し、採用しない結論**（X 規約のスクレイピング・非公開インターフェース禁止に当たる可能性が高い、アカウント凍結の恐れ、フォロー＋ベル通知の運用が重い、過去ポストは取れない）。アプリ内表示が要るなら公式 X API（読み取り 0.005 USD/件）か、気象庁・Lアラート・自治体 RSS で補う

## 支援へのお礼（広告非表示期間）の知見（2026-09-20追記）

- **広告非表示は「買う」ものではなく、開発者支援（投げ銭）へのお礼**（2026-09-20 ユーザー決定。文言もそう書く）。`app/lib/data/ad_free.dart` の `AdFree.instance` が期限（SharedPreferences `ad_free_until`、UTC）と履歴（`tip_history`）を持ち、`AdBannerPlaceholder` / `AnchoredAdBanner` は期間中は読み込みもしない。日数は coffee 30 / sweets 90 / lunch 240 / devtools 730（月単価が上位ほど下がる設計）。期間中の再支援は残りに加算
- **ストア側（App Store Connect / Play Console）の変更は不要**。商品は消耗型4種のまま。消耗型は復元できないため期限は端末内のみ（再インストール・機種変更で消える）と支援画面に明記。「永久」は非消耗型を別に作らない限り約束しない
- **支援画面への入口を増やした（1.7.6、2026-11-22 ユーザー決定。それまでは設定画面の 1 か所だけで、支援がほぼ無かった）**: (A) 広告のそばの小さなリンク「応援して広告を消す」（`RemoveAdsLink`。下部固定バナーの上の行と、カメラ詳細の広告の下。広告が読み込めたときだけ出る）、(B) カメラ詳細の一文＋リンク（`_supportNote`。カメラ詳細を開いた累計 20 回以上の人にだけ、お礼の期間外にだけ出す。`lib/data/support_prompt.dart`、SharedPreferences `camera_open_count`）。**YouTube のカメラの画面には (B) を出さない**（広告と同じ扱い。プレーヤーのある画面に宣伝を置かない）。起動時などのポップアップは入れていない（災害時に操作を遮るため。入口ごとの数字を見てから判断する）
- 支援画面を開いたとき Analytics イベント `tip_open`（source = settings / ad_anchor / ad_detail / detail_note）を送り、`tip_purchased` にも source を付ける
- 購入時に Analytics イベント `tip_purchased`（product）を送る。それ以前の支援者は端末からもストアからも特定できない（集計だけ可能）

## Android版の知見（2026-09-10追記）

- Android のリリース手順・Play Console の設定値・コード側の残作業は [docs/playstore_setup.md](docs/playstore_setup.md)。AdMob の Android ID は 2026-09-10 に本番値へ差し替え済み（AndroidManifest と config.dart）
- `flutter build apk/appbundle` は **core library desugaring 必須**（flutter_local_notifications v16+）。`android/app/build.gradle.kts` に `isCoreLibraryDesugaringEnabled = true` と `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")` を設定済み
- ホーム画面ウィジェットは iOS のみ（`WidgetBridge.supported`）。ATT（app_tracking_transparency）は Android では notSupported を返すだけで無害
- **災害速報ウィジェットの「現在地を先頭」（2026-11-04 ユーザー決定・方式B）**: ウィジェット自身は位置情報を取らない（`NSWidgetWantsLocation` は付けない）。本体が `syncWidgets()` のたび（起動・復帰・お気に入り変更・台帳更新）に許可済みの最後の既知位置を App Group の `viewer_location_json`（lat/lng/pref/at）に書く（`WidgetBridge.syncViewerLocation`。県は国土地理院逆ジオコーダで解決し、前回の座標から 3km 以内なら呼ばない。県が同じで 1km 以内の移動なら書き直さない）。災害速報ウィジェットはその県の行を先頭（発表が無ければ「〇〇県 発表なし」）、small/ロック画面の見出しもその県の警報を最優先、通知設定で対象県を絞っていてもいま居る県は含める。位置が 7 日より古ければ使わない。本体を開かない間の移動は反映されない。Swift 側は `xcrun swiftc -typecheck -sdk $(xcrun --sdk iphonesimulator --show-sdk-path) -target arm64-apple-ios17.0-simulator ios/LiveCamWidget/*.swift` で型検査でき、View を除いた部分は macOS 向けにコンパイルして assert で確かめられる
- **お気に入りの並びは利用者がドラッグで決める（2026-11-04 ユーザー決定）**: `FavoritesStore` は登録順 `favorite_camera_ids` と表示順 `favorite_camera_order` を別に持つ（新規登録は表示順の先頭、未保存なら登録が新しい順）。お気に入り画面の既定の並びは「自分で並べた順」、AppBar の並べ替えボタン（Key `favorites_reorder`）で `ReorderableListView`（右端の取っ手 `ReorderableDragStartListener`、`onReorderItem` なので newIndex は取り出し後の位置）の画面に入る。ホーム画面ウィジェット（お気に入り）は `favoriteCameras()`＝この順をそのまま出し、現在地では並べ替えない。ウィジェットテストの並べ替えは `tester.timedDrag`（`drag` だと 1 行しか動かない）
- 署名鍵 `android/upload-keystore.jks` と `key.properties` は gitignore 対象。紛失すると Play へ更新できなくなる
- **macOS 27 には Rosetta が無く、Intel 版 Android Studio（同梱 Java が x86_64）があると `flutter build appbundle` どころか `flutter doctor` も落ちる**（Flutter ツールが Android Studio 検出時に同梱 `jbr/.../java -version` を必ず実行し「Bad CPU type」で toolExit。`flutter config --jdk-dir` を指定しても検出が先に走る）。2026-10-10 に Intel 版 2024.1 をゴミ箱へ移し `brew install --cask android-studio`（Apple Silicon 版 2026.2.1）に入れ替えて復旧。Gradle が使う JDK は `flutter config --jdk-dir` の Homebrew `openjdk@21`（ARM）に固定してある
- **Android の FCM 通知はチャンネル `bosai` を起動時に作る**（`app/lib/data/fcm_channel.dart`、重要度「高」）。マニフェストの default_notification_channel_id に書いてあるだけでは作られず、予備の「その他」チャンネル（ポップアップなし）に落ちる。送信側（bosai_notify.py / push-test.yml）は `android.priority: high` と `android.notification.channel_id: bosai` を付ける

## 台風情報・指定河川洪水予報の知見（2026-09-16追記）

- **台風情報**は気象庁の公開JSON `bosai/typhoon/data/targetTc.json`（発表中の熱帯低気圧一覧。`typhoonNumber` が英字 "a" 等なら「台風になる見込みの熱帯低気圧」、4桁 "2618" なら台風第18号）→ `data/<TC>/specifications.json`（実況・予報の位置・気圧・風速・予報円半径km・暴風警戒域 stormWarning.range）と `data/<TC>/forecast.json`（経路 track.preTyphoon/typhoon、予報円半径 m、暴風警戒域の包絡線 arc/line）。アプリは `app/lib/data/jma_typhoon.dart` で結合し、地図レイヤー `MapLayerKind.typhoon`（経路・予報進路・予報円・暴風警戒域を円で近似）と災害速報タブのカードに出す。5分メモリ控え。**複数発生時は地図左下に「すべて／台風第N号…」の切替チップ**を出し、選択中の台風だけ描く（`_typhoonId`、null=全部）。災害速報タブの「地図で進路を見る」と「いま起きていること」の台風行は `navigationRequest = 'map/typhoon/<TC番号>'` でその台風だけを選択して開く。選択中の台風が一覧から消えたら全表示に戻す
- **指定河川洪水予報**は `bosai/flood/data/r8/flood_xml.json`（発表中の報の配列。無ければ `[]`）。項目は気象庁ページの JS から確認: riverCode / riverName / reportDatetime / infoType（訓練は除外）/ item{code,name} / class20s（対象市町村→都道府県）/ officeCodes。コード 20台=氾濫注意(L2)・30台=氾濫警戒(L3)・40台=氾濫危険(L4)・50台=氾濫発生(L5)。**2026-09-20 善福寺川（東京都・レベル4氾濫危険警報）の実発表で確認: `class20s` は無く `item.areas`（河川）と `officeCodes`（130000=東京）だけ**。都道府県は class20s が無ければ officeCodes の先頭2桁で導く（アプリ・bosai_notify とも。未対応だったため初回はプッシュが送られなかった）。アプリは `app/lib/data/jma_flood.dart`、台帳の `river_or_route` と河川名で照合して `RiverCamerasScreen` に出す
- 災害速報タブの洪水予報の発表時刻は「9/20 21:50発表」と月日付き（前日の発表が翌日まで残るため。2026-09-21 ユーザー要望）
- 洪水予報のプッシュは `tools/bosai_notify.py` の `check_flood_forecasts`。氾濫危険=danger（レベル4）・氾濫発生=special（レベル5）として気象警報と同じトピックに流し、キー `<pref>:flood<band>:<riverCode>` を active_special に同居させる
- 洪水予報4段階・予報円・暴風警戒域・強風域・熱帯低気圧の各言語訳は気象庁 多言語辞書（`https://www.data.jma.go.jp/developer/jma_multilingual.xlsx`、シート「多言語辞書（本体）」、openpyxl で引ける）の公式訳に揃えた（2026-09-16）。「台風第N号」「強い/非常に強い/猛烈な」「降雪量」は辞書に無いので独自訳

## ルート沿いカメラの知見（2026-09-16追記）

- 地図の「ルート」ボタン → 出発地・目的地（国土地理院 AddressSearch で座標化。出発地は現在地も可）→ openrouteservice（`app/lib/data/route_corridor.dart`、自動車経路）→ 経路から 1/3/5km 以内のカメラだけを地図に表示し、一覧（`route_cameras_screen.dart`）は出発地からの経路上距離順。照合は Douglas–Peucker で間引いた線分との距離（外接矩形で前処理）
- **ORS の API キーはアプリに埋め込まず、配信 manifest の `route_ors_key` で渡す**（site/build.py が環境変数 ORS_API_KEY を読み、publish.yml が GitHub Secret から注入）。キーが空なら地図のルートボタン自体を出さない。無料枠は 1日2,000回・40回/分（キー単位）。openrouteservice.org でアカウントを作りキーを Secret に登録すれば、アプリ更新なしで有効になる
- 経路データの出典表記「経路: openrouteservice / © OpenStreetMap contributors」をシートと一覧に表示。運転中の操作禁止の注意も併記
- **地名の座標化は国土地理院 AddressSearch だけでは不十分**（住所専用で「赤レンガ倉庫」が福岡県赤村に部分一致した。2026-09-16）。ルート検索は 台帳のカメラ名 → ORS の Geocoding API（`geocode/search`、`lang=ja`、無料枠 1日1,000回。表示名は「名称（地域 市区町村）」）→ 地理院住所検索 の順で候補を集め、複数あれば選択ダイアログを出す（`RouteCorridor.geocode` / map_screen の candidates()）

## 「いま起きていること」カードの知見（2026-09-16追記）

- 地図の左上に重ねるカード（`app/lib/ui/situation_card.dart`、要約は `app/lib/data/situation.dart`）。特別警報・危険警報の県、台風、指定河川洪水予報、直近24時間の震度4以上があるときだけ出す（平時は何も出ない）。起動時と10分ごとに気象庁の4系統（r8 map.json / 台風 / 洪水予報 / 地震一覧）を並列取得し、失敗した系統は空として扱う
- カードの見出しタップで折りたたみ（見出し＋件数だけ）。左下の凡例もタイトルタップで折りたたみ（**隠すのは出典行だけ**。色と段階の文字は常に表示）。冠水状況の出典は10行並べず、`site/underpass_sources.html`（`tools/underpass.py` の `render_sources_html` が sync_site で生成）へリンクする1行にまとめた（2026-09-21 要望）。各地点の詳細シートには個別の出典を出す。どちらも SharedPreferences（`situation_collapsed` / `map_legend_collapsed`）に記憶（2026-09-21 要望「画面の大半が埋まる」）
- 閉じたカードは内容の識別子（`Situation.signature`）が同じあいだ再表示しない（SharedPreferences `situation_dismissed`）。内容が変われば再び出る
- 行タップは `navigationRequest`（'bosai/warning' / 'bosai/quake'）と台風レイヤー切替。Analytics イベント `situation_open`（kind）で何が開かれたかを取る
- ホーム画面（ダッシュボード）は新タブを増やさず、この「災害時にだけ現れるカード」方式にした（2026-09-16 ユーザー決定。案1）


## ストア用スクリーンショットの知見（2026-09-17追記）

- **撮影用のコードはアプリ本体に残さない**（2026-09-17 ユーザー指示。リリースに影響させない）。`tools/screenshot_capture/` の patch（`screenshotMode`＝`--dart-define=SCREENSHOT_MODE=true` でデバッグリボン・広告・ATT・起動時の位置情報許可要求を止める）と integration_test / test_driver を、撮るときだけ `app/` に当てて終わったら `git checkout` で戻す。手順は [docs/store_screenshots.md](docs/store_screenshots.md)
- **iOS で起動時に OS の許可ダイアログ（位置情報）が出ると Flutter の初回フレームが描画されず、25枚全部が起動画面（LaunchScreen）になる**。`xcrun simctl privacy grant` は drive の再インストールで消えるので、撮影モードでは一覧タブの起動時 `requestPermission` を止めて対処した
- `integration_test_driver_extended` の `onScreenshot` は **テスト終了後にまとめて呼ばれる**。そこで `simctl io screenshot` を撮っても全部同じ画面になる。画像はアプリ側 `binding.takeScreenshot()` のバイト列（1206×2622 の実解像度）を使う
- **ユーザーはデザインの素案を Codex に作らせる方針**（`/Applications/ChatGPT.app/Contents/Resources/codex exec`）。文言・配置を自前で決めず、素案→書き出し→目視確認の順で回す
- Android は25枚を1回で返すと VM Service ごと落ちる（`Service has disappeared`）ので `--dart-define=CAPTURE_SET=maps|details|tabs` で分割して撮る
- 編集・書き出しは `store_screenshots/`（ParthJadhav/app-store-screenshots のテンプレート。`npm install --legacy-peer-deps` → `npm run dev` → http://localhost:3000）。文言と構成は `app-store-screenshots.json`、フォントは Noto Sans JP、テーマ `livecam-sky`（ブランド色 #1E6FD9）。デザイン素案は `store_screenshots/DESIGN.md`（Codex 作成。強調語は textElements で重ねているので文言変更時は位置も直す）。ヘッドレス書き出しは `store_screenshots/tools/export.mjs`（Playwright）。書き出し済み PNG は `app/store_assets/ios/screenshots/<WxH>/ja/`・`app/store_assets/android/screenshots/`

## App Store の新素材と iPhone Duo（2026-10-07追記）

- **ヘッダ／検索結果**（iOS 27 の App Store。ASC「プロダクトページ情報 → ヘッダと検索結果」）は任意素材。汎用 5244×2950（16:9・PNG・アルファ不可）1枚でヘッダ（21:9 にトリミング）と検索結果（3:2）を兼ねられる。制作物は `app/store_assets/ios/product_page/`、原稿と再生成は `store_screenshots/header_assets/`（手順は docs/store_screenshots.md）。価格・「無料」・URL・©・受賞・他ストアロゴ・Apple バッジは禁止、4+ 相当の内容、言語ごとに別素材可。Asset Library から単独提出でき、承認後は再審査なしで差し替え可
- **iPhone Duo**（折りたたみ iPhone、2026-10-23 発売、iOS 27.1）のスクリーンショットは内側 2007×2853・外側 1398×2034（横向きも可）、**2027年4月から新規・更新の提出で必須**。シミュレータは Xcode 27.1 以降（Device Hub で追加、`xcrun simctl list devicetypes | grep Duo`）。**2026-10-13 に Xcode 27.1 RC で撮影・書き出し済み**（`app/store_assets/ios/screenshots/2007x2853/ja` と `1398x2034/ja`）。手順は docs/store_screenshots.md の Duo 節: 内側ディスプレイへの切替は Device Hub の Pose「Open」を手で押す（コマンドは無い）、撮影は `SIM_DISPLAY=3`（内側は display id 3）。内側ディスプレイの表示監査（4サイズ×11画面）で崩れは無し、ただし広い画面を活かす分岐（最大幅・2カラム）は未実装
- Codex exec は **git 管理下のディレクトリで動かす**（`-C` にリポジトリ内のフォルダ。scratchpad では「Not inside a trusted directory」で止まる）。プロンプトは標準入力（`cat PROMPT.md | codex exec … -`）で渡す（引数に渡すと stdin 待ちで止まった）

## YouTube 全国点検の知見（2026-09-23追記）

- **点検手順**: ①watch ページの `playabilityStatus.status`（OK / UNPLAYABLE / LOGIN_REQUIRED / LIVE_STREAM_OFFLINE / ERROR）・`isLiveNow`・`playableInEmbed` を取り、②NG のものはチャンネル `/streams` の ytInitialData（lockupViewModel＋THUMBNAIL_OVERLAY_BADGE_STYLE_LIVE）で現行ライブ一覧を取り、③各ライブの oEmbed でタイトル（401＝埋め込み不可）を取る。watch は2〜3秒間隔（429 対策）。3,251台で約2時間。スクリプトは scratchpad の yt_health_all.py / yt_follow_all.py / apply_yt_all.py（消えたらこの手順で再作成）。**`requests` は Homebrew の python3 に無いので `/Library/Frameworks/Python.framework/Versions/3.10/bin/python3` を使う**
- **判断規則（2026-09-23 適用）**: チャンネルの現行ライブが1本 → 追従（タイトルが明らかに別地点なら追従しない）。タイトルに日付が入る日替わり枠は youtube_channel に変更（**1チャンネル1配信のときだけ**。複数配信チャンネルの日替わり枠は動画IDで追従し要定期追従）。新枠が oEmbed 401 なら誘導型（web_page）。複数ライブはタイトルで該当カメラを人手で選ぶ（特定できなければ据え置き）。追従先が既登録カメラと同じ動画になるときは重複なので退役。現行ライブが無く動画も再生不可/削除/ログイン必須なら退役、`ok_notlive`（動画は生きているが配信休止）と LIVE_STREAM_OFFLINE は据え置き（営業時間・季節限定が多い）
- **台帳を直したら curated_youtube.yaml / curated_world.yaml / curated_still.yaml を必ず同期する**。週次 crawl.yml の `refresh_approved_feeds` が YAML の video_id で台帳の youtube_video を上書きするため、YAML が古いと追従が戻る。退役は YAML 側をコメントアウト（`# 2026-09-23 退役: 理由`）、追従は `# 2026-09-23 配信枠更新: 旧 → 新` の見出し付きで video_id を差し替える。台帳は review.status=rejected のまま残す（decided_ids に入るので候補に再登場しない）
- curated_world.yaml も `channel_id` / `embed: false` が使える（2026-09-23 に curated_youtube と同じ規則をパーサに追加）
- **YouTube への誘導型（web_page の watch リンク）は監視が HTTP 200 しか見ておらず、配信枠が終わっても地図に残っていた**（2026-10-01 敦賀駅西口・山田農園ドッグランのユーザー報告）。monitor の `_check_page` が watch リンクも `_youtube_watch_alive` で判定するよう修正。同日の一斉点検で 353 台中 52 台が終わった枠 → 現行ライブが1本のチャンネルは `channel/<UC>/live` へ切替（以後の枠替えに自動追従。サムネイルは出なくなる）、複数ライブはタイトルで選んで watch 更新、現行なし・非公開は退役
- **youtube_video の監視は GitHub Actions で watch ページが取れない回（429・同意画面）が混ざる**。以前はその回に oEmbed 200 で「正常」へ戻しており、終わった枠が error⇄ok を往復して地図に出続けた（2026-10-03 釜山 海雲台。抜き取り60台中4台が同じ状態）。失敗歴のあるカメラは判定材料の無い回に `_hold` で前回の判定を保つよう修正済み
- **チャンネルのライブへの誘導型（`channel/<UC>/live`、266台）も、以前は HTTP 200 だけで正常扱いだった**（2026-10-03 保護猫カフェキズナ: 最後の配信が2年前）。`_check_page` が /live の canonical で配信中かを見る（`_youtube_channel_live_page_alive`。チャンネル自身なら配信なし＝失敗、判定材料なしは `_hold`）。3回続けて配信なしで非表示、配信が戻れば自動復帰。同日の日中確認で配信なしは8台（星空・野鳥など時間帯限定を含む）
- **curated_*.yaml は項目の間に空行が無い所が多い**（約3,000か所）。スクリプトで1項目を書き換えるときは「次の空行まで」ではなく、次の `  - id: `・見出しコメント・空行のいずれかまでを1項目とする（退役のコメントアウトが隣の項目まで巻き込みかけた）
- 結果（2026-09-23）: 追従311・誘導型40・チャンネル登録21・退役198。据え置き141台（複数ライブで特定できず94、配信休止32、別映像化9、休止中同一3、オフライン3）は次回点検で再確認する。日中に配信が始まる施設カメラが多いので**点検は日中に行う**
- **2026-10-14 の点検**: 監視が ok の youtube_video 2,404 台を watch ページで確認したら 193 台（8%）が配信終了だった（監視の「失敗歴の無いカメラは watch ページが読めなくても ok」の穴。同日修正）。規則どおり 追従113・チャンネル化3・退役20、据え置き57（複数ライブで特定できず17・対応枠なし31・季節休止1・追従先が再生不可6・要目視2）。追従先が watch で isLiveNow=false でも /streams にライブ印がある15本は追従して監視に任せた。向日町操車場は日替わり ID で要定期追従。点検・適用スクリプトは scratchpad `/tmp/claude-501/ytcheck/`（check.py / streams.py / decide.py / apply.py。消えたら本節の手順で再作成）
- **固定の動画ID（youtube_video）は、配信が終わっても監視が気づけなかった（2026-11-25 江陵 江門海岸）**: ランナーからは watch ページが読めない回が大半で、そのたびに前回の判定を保つため、約 870 台が unknown のまま地図に出ていた。**終わって記録を見られない枠は oEmbed が 200 のまま title・author_url を落とす**ので、それを失敗として数える（`check.oembed_has_no_metadata` → `main.apply_oembed_empty`。3 回続くと error。1 回の監視で題名なしが 15% かつ 10 台を超えたら YouTube 側の変化とみなして見送る）。手元で 180 台を watch の判定と突き合わせ、終了 6 台は全部検知、配信中 174 台での該当は開始待ちの 1 台だけ。**チャンネルの /streams に ID があるかで判定する案は不採用**（限定公開の配信が一覧に出ず、配信中の 5 台を終了と誤判定した）。記録が公開のまま残る終了枠（oEmbed に題名が入る）は今も検知できない
- **youtube_channel 型の埋め込み（`embed/live_stream?channel=`）は、チャンネルが配信中でも「この動画は再生できません」になることがある**（2026-09-23 湯島「猫島」。同じ配信を動画IDで埋め込むと再生できた）。不具合報告があったら同チャンネルの動画ID登録に切り替える。点検スクリプトは /live の解決で判定するためこの失敗は検知できない。**2026-09-29 恒久対策**: monitor が毎回全 youtube_channel の `/channel/<id>/live` の canonical（`watch?v=<ID>`）から現在の配信IDを解決し status.json の `video_id` で配信、アプリ（1.6.1〜）はそれがあれば動画IDで埋め込む（無ければ従来の live_stream）。**2026-09-30**: 足寄町のチャンネルで `/live` が 2024-02 の「配信予定」のまま放置された枠を指し、アプリに2年前の待機画面が出た。解決は `/streams` のライブ印（lockupViewModel の THUMBNAIL_OVERLAY_BADGE_STYLE_LIVE）を優先し、`/live` は status OK かつ isUpcoming でないときだけ採用。配信が無ければ status.json に `live: false` を書き、アプリは埋め込まず「配信休止中」を出す。**lockupViewModel の JSON はライブ印・タイトル→contentId の順**なので、項目は `"lockupViewModel":{` で区切って contentId より前を見る（contentId から次の contentId までを見ると隣の項目の印・タイトルを拾い、富士見台で獣医師ライブの枠を選んでしまった。2026-09-30）。同時に複数配信するチャンネルは `pick_live_stream`（前回の枠→「24時間/ライブカメラ」等の目印→カメラ名の語）で選ぶ
- **youtube_channel の解決は「一度も解決していない → 解決が古い順」で回す（2026-11-02）**。898 チャンネルを台帳順に毎回先頭から解決していたため時間予算で毎回同じ約300台で打ち切られ、後ろの約600台は video_id が永久に付かず、アプリが `live_stream?channel=` にフォールバックして「この動画は再生できません」になっていた（富士見台どうぶつ病院の報告。配信自体は正常で埋め込み可）。解決時刻は `monitor/.state/hashes.json` の `live_resolved_at`（配信しない）、2 本並列、予算は `CHANNEL_EXTRA_SEC`（死活監視の予算後 180 秒）。全台の一巡は 2〜3 回（1〜1.5 時間）。ログの「youtube_channel の解決を打ち切り（n/898 台）」で進み具合が判る

## 積雪タブ（冬季の熱中症タブ入れ替え）の知見（2026-09-23追記）

- 災害速報タブの3番目は、熱中症警戒情報の運用期間（4/22〜10/21）は「熱中症」、それ以外（10/22〜4/21）は「積雪」に入れ替わる（`AmedasSnow.isSeason` ＝ `!HeatAlerts.isInSeason`。判定は JST の月日）。両方が同時に出ることはない。`_loadHeat` が運用期間外なら `_loadSnow` を呼ぶ
- 積雪は気象庁アメダスの10分値 `bosai/amedas/data/map/<yyyyMMddHHmm00>.json`（最新時刻は `latest_time.txt`。`+09:00` 付きなので `toJstWallClock` で壁時計に戻してファイル名を組む）。**積雪のある地点にだけ `snow`（積雪深cm）・`snow1h/6h/12h/24h`（降雪量cm）のキーが現れ、無雪期はキー自体が無い**。値は `[値, 品質フラグ]` で欠測は値が null。同じ観測時刻のあいだは再取得しない（`app/lib/data/amedas_snow.dart`）
- 観測点表は同梱アセット `app/assets/data/amedas_snow_stations.json`（`tools/amedas_snow_stations.py` 生成）。`amedastable.json` の `elems` 6文字目が '1' の地点が積雪深観測点（2026-09 時点 336地点。宮崎・鹿児島にもある）。座標は度分→十進、市区町村（JIS 5桁、政令市は区）は国土地理院逆ジオコーダ（控えは `data/municipality_geocache.json`、fill_municipality と共用）。観測点の追加・移設は年に数回なので冬前に一度回せば足りる
- 画面は 都道府県（最深の深い順。最深の観測点名と観測点数）→ `SnowPrefectureScreen`（市区町村ごとに観測点と積雪深・24時間降雪。市区町村行からその市区町村のカメラ一覧 `PrefCamerasScreen(municipality:)`）。市区町村名は `wardNames`（政令市の区）→ `MunicipalityNames`（じゃらん導線と共用の municipalities.json）の順で引く。近くの観測点カードは WBGT と同じく最終既知位置から最寄り3地点。色は地図の積雪深レイヤーの凡例（5/20/50/100/150/200cm）に揃えた
- **2026-09 時点では無雪期のため実データでの表示確認ができていない**（フィクスチャによる単体テストのみ）。初雪のあと、都道府県の並び・市区町村名・24時間降雪の表示を実機で確認すること。10/22〜初雪までは「現在、積雪を観測している地点はありません」と出る

## 昔の地図レイヤー（今昔マップ）の知見（2026-09-25追記）

- 地図レイヤー「昔の地図（今昔マップ）」は「今昔マップ on the web」（埼玉大学 谷謙二氏。2022年8月逝去、現在は今昔マップ運営委員会が更新）の旧版地形図タイル `https://ktgis.net/kjmapw/kjtilemap/<地域>/<時期>/{z}/{x}/{y}.png` を配信元から直接読む（**複製配信は禁止**）。**TMS（y は南西始点）なので flutter_map の `tms: true`**。ズーム 8〜16（東北地方太平洋岸・関東は 15）
- 地域・時期・範囲の表は `app/assets/data/kjmap_regions.json`（`tools/kjmap_regions.py` が配信元の `kjmapdata.js` の kjmapDataSet[地域].age[].mapList[] の図郭から生成。59地域・318時期）。アプリは地図の中心を含む地域（狭い順）を選び、地図を動かすたびに `_updateKjRegion` で選び直す。範囲外は凡例に「未収録」
- **利用条件**: 画面に「今昔マップ on the web」の文字を入れる（`_KjmapAttribution` を常時表示、折りたたみ対象外）。使用上の注意ページに「条件を守れば許諾のメール連絡は不要」、タイルサービスのページに「アプリで一般公開する場合は連絡いただけると幸い」→ **公開時に kjmap@ktgis.net へ一報する**（運営委員会宛と添える）
- 比較は3方式（`_KjCompare`）: 縦線スワイプ（既定、2026-09-25 ユーザー決定）・横線スワイプ・透過スライダー。スワイプは昔の地図の TileLayer を `ClipRect(_SplitClipper)` で切り抜き、境界の取っ手（`_KjDivider`。線に沿った36pxの帯だけがドラッグを受ける）で `_kjSplit` を動かす。透過は Opacity
- 初回ONの注意ダイアログ（位置ずれ・目安であること）は SharedPreferences `kjmap_notice_seen`
- 実タイルでの見た目確認はウィジェットテストで可能: `HttpOverrides.global` を素の HttpOverrides 派生に差し替え、`NetworkTileProvider(cachingProvider: const DisabledMapCachingProvider())`（ディスクキャッシュが path_provider を呼んで MissingPluginException になる）、`tester.runAsync` 内で待ってから `matchesGoldenFile` を `--update-goldens` で書く
- **設定画面のバージョン表示は `AppState.runtimeVersion`（PackageInfo）を使う**。`config.dart` の `appVersion` 定数は UA 文字列などの控えで、`test/app_version_test.dart` が pubspec の version と一致するか照合する（1.5.2・1.5.3 で定数の更新が漏れ、設定画面に 1.5.1 と出ていた。2026-09-25）。バージョンを上げるときは pubspec・config.dart の両方を変え、`flutter build ios --config-only` を実行する

## 地図画面の操作UI（2026-09-26 再設計）

- 設計書は `design/map_ui/PROPOSAL.md`（**design/ は .gitignore 対象でローカルのみ**。Codex 素案を5回改訂。`mockup.html` / `mockup_sheets.html` は HTML モック）。FAB 8個を撤去し、**下部固定パネル**（`app/lib/ui/map_bottom_panel.dart`: 検索48＋ボタン行44「レイヤー／絞り込み／…」）＋**出典帯**（パネル上端の半透明帯。左に出典、右に台数）＋**地図上は＋／−ピルと現在地だけ**（`_zoomAndLocation`。操作板の上端に追従）。「…」は `_showMoreSheet`（ルート沿い・お気に入り一覧）。`_mapStackSized` の下部は `_bottomArea` の Column（下から パネル→出典帯→操作板→ズーム/現在地）
- **レイヤー操作板**は `_controlPanel()` の1枚カード。既定は圧縮（タイトル行48＋雨雲だけ細い時刻スライダー24）、タイトル行タップで展開（詳しいスライダー・チップ・凡例）。展開状態は SharedPreferences `map_controller_expanded`。旧 `map_legend_collapsed`（出典行の折りたたみ）は廃止
- **「いま起きていること」は右上の「！」丸ボタン**（`SituationButton` / `SituationOverlay` in situation_card.dart。件数バッジ・最上位段階の色）。タップでボタン中心を起点に 250ms `Cubic(.05,.7,.1,1)` で scale 0.6→1.025→1 のカード展開、×／外側タップで 200ms で閉じてボタンに戻る。**新しい signature のときだけ自動で開き**（`_situationExpanded = signature != _dismissedSituation`）、閉じると `_dismissSituation()` が signature を保存。新着時はリング脈動2回（`_pendingPulse` を didChangeDependencies で起動。initState で MediaQuery を触ると assert）。`MediaQuery.disableAnimationsOf` で即時切替
- レイヤー選択シートは2列タイルのグリッド（`_layerGridTile`。サブタイトルは長押し Tooltip）、絞り込みシートは見出し「カメラの絞り込み」＋「地図に戻る」ボタン。**タイル名は折り返して全文を出す**（最大4行、高さは内容に合わせ `_tileGrid` が同じ段の2枚を IntrinsicHeight で揃える。1行＋「…」では英語・やさしい日本語・ベトナム語で切れていた。2026-10-08 利用者報告）。避難場所のタイルだけ短い名 `mapShelterTitle`（正式名は長押し）。道路の通行止め・昔の地図は出典が違うので「そのほか」節（`mapLayerSectionOther`）に分けた。**文言を増やしたら7言語で 390px 幅の描画を確認する**（一時的な golden テストで `FontLoader('Roboto')` に `/Library/Fonts/Arial Unicode.ttf` を読ませ、`map_panel_layers` をタップして `matchesGoldenFile`。ThemeData の既定フォントが Roboto なので指定不要）
- ピンは `CameraPin`（見た目26px・Marker のタップ領域44px）にカテゴリ記号（`CategoryGlyph`。河川=蛇行線・ダム=堤体＋水は Material Icons に無いので CustomPainter で自前描画、火山=volcano・海岸=waves・癒し=pets・景観=photo_camera（山→双眼鏡→カメラと変更。2026-09-27 ユーザー選定）・道路=signpost・港湾=anchor・その他=location_city（ビル群）。2026-09-27 ユーザー選定。景観の橙は白記号が読めるよう `0xFFE07B00`）。絞り込みボタンは条件数「絞り込み 2」（`AppState.activeFilterCount`）、出典帯の台数は ARB の `decimalPattern` で桁区切り、0件なら「条件に一致するカメラはありません」＋「解除」（`clearFilters()`）、地図ドラッグ中はパネルを `AnimatedSize` で沈める（`_mapDragging`。onPositionChanged の hasGesture で1回だけ setState）
- ウィジェットテストは Key（`map_panel_search/layers/filter/more`・`map_zoom_in/out`・`map_my_location`・`map_control_panel_title`・`situation_button`・`map_clear_filters`）で操作する
- **シミュレータでの見た目確認**は `tools/screenshot_capture/` のパッチ＋自前の integration_test（Key でタップして `binding.takeScreenshot`）で撮る。`CAPTURE_VIA=simctl` は使えない（onScreenshot はテスト終了後にまとめて呼ばれる）。**一度 ATT ダイアログを出したシミュレータは Flutter の初回フレームが描画されず全部起動画面になる**ので、`flutter run` で起動したことのない別のシミュレータを使う。`git apply` が失敗したら `git apply -3`（ad_banner.dart は「ours」＝広告を出したままで可）

## Google マップ化の知見（2026-09-27 追記）

- 地図は `google_maps_flutter`（iOS は SwiftPM 対応の `google_maps_flutter_ios_sdk10`。既定の `google_maps_flutter_ios` は SwiftPM 非対応）。移行計画・対応表は [docs/google_maps_migration.md](docs/google_maps_migration.md)。`flutter_map` は廃止（`latlong2` の `LatLng` は data 層で継続使用、矩形は `lib/data/geo.dart`）
- **API キーはリポジトリに置かない**: 控え `app/secrets/google_maps.env`、iOS は `app/ios/Flutter/Secrets.xcconfig`（Debug/Release.xcconfig から `#include?`、Info.plist の `GMSApiKey`、AppDelegate で `GMSServices.provideAPIKey`）、Android は `app/android/secrets.properties` → `manifestPlaceholders["googleMapsApiKey"]`。いずれも gitignore。キーはバンドルID / パッケージ名＋SHA-1（Play 署名鍵・アップロード鍵・デバッグ鍵）で制限済み。Maps SDK の地図表示は無料・無制限（請求先アカウントは必須）。Places/Geocoding 等の従量課金 API は使わない
- タイル系レイヤーは `lib/data/gmaps_tile_provider.dart` の `UrlTileProvider`（`{z}/{x}/{y}`、`tms`、`minZoom/maxZoom` 外は noTile、`evenZoomOnly` で奇数ズームは親タイルの 1/4 を切り出して拡大、URL キャッシュ100枚）。時刻更新は TileOverlayId を変えず template 差し替え＋`clearTileCache`。今昔マップの縦線/横線スワイプは **GoogleMap を2枚重ね**（上は `ClipRect(_SplitClipper)`＋`IgnorePointer`、下の `onCameraMove` で `moveCamera` 同期）、透過モードは1枚で `transparency`
- ピンとレイヤーの点はウィジェットではなく画像（`lib/ui/pin_bitmaps.dart`。Canvas で描いて PNG → `BitmapDescriptor.bytes(imagePixelRatio: dpr)`。**`canvas.scale(dpr)` を忘れると実機で左上に小さく描かれる**。キーでメモ化し、未生成は defaultMarker を仮置きして `onReady` で差し替え）。ラベル付きマーカーは文字列ごとに画像が増えるので低ズームでは出さない
- **iOS の `PatternItem.dash/gap`（破線）は長い線で即ジェットサム**（台風の予報進路 2,000km を z14 で描いた瞬間にメモリ爆発。2026-09-27 実測、円は無関係）。破線は `_dashSegments` で短い実線に分割して描く。**`patterns:` は使わない**
- `onCameraMoveStarted` はジェスチャーとプログラム移動を区別しないので、`_moveCamera`/`_fitBounds`/`_zoomBy` で `_programmaticMove = true` を立て、`onCameraIdle` で戻す（追従中の自動移動で追従が解除される・起動時の位置復元でパネルが沈む/状況カードが閉じる、を防ぐ）。GoogleMap の `padding.bottom` は下部オーバーレイの高さ（`_bottomAreaKey`）で Google ロゴを押し上げる
- ウィジェットテストは `test/fake_google_maps_platform.dart` の `FakeGoogleMapsFlutterPlatform` を `setUp` で注入（`buildViewWithConfiguration` は `SizedBox.expand()`。shrink だと Stack が潰れてボタンが画面外に出る）
- **シミュレータでの確認手順**: 撮影パッチ＋自前 integration_test（`debugPrint('SNAP <名前>')` を合図に外から `xcrun simctl io <udid> screenshot`）。`binding.takeScreenshot` は platform view を含まない／onScreenshot はテスト終了後にまとめて呼ばれるので使わない。**OS の許可ダイアログ（ATT・位置情報）は SpringBoard に残り続け、出た時点で Flutter の初回フレームが描画されない**ので、出してしまったら `xcrun simctl erase` で初期化し、パッチ済み（SCREENSHOT_MODE=true）の版だけを起動する（`simctl privacy grant` は効かない）。`flutter build ios --simulator` は Flutter ツールのアーキテクチャ判定バグで失敗するので `flutter run`/`flutter drive` を使う。ジェットサムは `log show --predicate 'process == "SpringBoard"'` の `RBSProcessExitStatus domain:jetsam` で判る。RSS は integration_test 内で `ProcessInfo.currentRss`
- 「いま起きていること」展開中は透明バリアで地図を塞がない（1.6.0 開発版で「カード表示中に地図が触れない」報告）。地図を動かしたらボタンに戻す
- **ルート検索は Google Routes API、地名検索は Google Places API (New)**（2026-09-27 ユーザー決定。無料枠超過も許容）。キーは Maps 用のネイティブ側キーを流用し、`lib/data/native_config.dart` の MethodChannel `livecam/native_config` で Info.plist の `GMSApiKey` / AndroidManifest の meta-data とアプリ制限ヘッダ（`X-Ios-Bundle-Identifier` / `X-Android-Package`＋`X-Android-Cert`=署名証明書 SHA-1）を取る。Cloud 側でキーの API 制限に Routes API と Places API (New) を追加済み。失敗時は従来（ルート: openrouteservice、地名: 国土地理院 AddressSearch）にフォールバック（`RouteResult.source` で出典表記を切替）。**2026-10-02 料金区分の見直し（1.6.3〜）**: 地名検索（Text Search Pro、無料枠 月5,000・超過 $32/1,000）は使わず、検索画面の確定もルート欄の候補も Autocomplete（同一セッションで Place Details まで行えば無料）にし、座標は選ばれた1件だけ Place Details で取る。Place Details の FieldMask は `location,formattedAddress`（`displayName` を入れると Pro 区分になる。名前は候補の表示名を使う）で Essentials 区分（無料枠 月1万・超過 $5/1,000）。ルート（Compute Routes Essentials、無料枠 月1万）はそのまま。Cloud コンソールで API ごとの1日上限と予算アラートを設定すること（上限で止まっても国土地理院・openrouteservice へ自動で切り替わる）。料金の目安: Routes Essentials 月1万回まで無料・超過 $5/1,000、Places Text Search Essentials 月1万回まで無料・超過 $32/1,000
- **iOS の Google Maps SDK はマーカー追加のたびに全マーカーのアクセシビリティ要素を作り直す**（`-[GMSMapView updateOverlay:]` → `-[GMSVectorMapView buildVisibleAccessibilityItems]` → 全 `-[GMSMarker accessibilityFrame]`）。一度に数百個足すと O(n²) で主スレッドが10秒超止まり、ウォッチドッグ（0x8BADF00D、scene-update watchdog）で強制終了される。シミュレータでは出ず実機だけで出た（2026-09-27、台風→他レイヤー切替・起動直後）。`_capMarkers` で画面付近・中心に近い順にカメラ120個・レイヤー120個までに制限している。**マーカーを増やす変更をしたら実機で確認する**。実機ログは USB 接続で `xcrun devicectl device copy from --device <UDID> --domain-type systemCrashLogs --source / --destination <dir>`（`Retired/Runner-*.ips`）、シンボル化はアーカイブの dSYM に対し `atos -arch arm64 -o <dSYM>/Contents/Resources/DWARF/Runner -l <base>`
- **実機にテストビルド（integration_test）を入れると、Mac と接続できないあいだ起動画面のまま止まり「アプリが起動しない」状態になる**（無線接続で発生）。実機での検証は事前にユーザーの了解を取り、終わったら TestFlight 版へ戻してもらう
- **iOS のアーカイブは `cd app && flutter build ipa --release` を使う**（2026-09-27）。Xcode の Product → Archive は、Xcode が以前に解決したパッケージ設定（FlutterGeneratedPluginSwiftPackage の iOS 15.0）を覚えていて「google-maps-flutter-ios-sdk10-product requires minimum platform version 16.0」で失敗することがある（ディスク上は 17.0）。`flutter build ipa` は毎回通り、`build/ios/ipa/livecam_jp.ipa` を Transporter でアップロードするか `build/ios/archive/Runner.xcarchive` を Organizer から配信する


## 積雪観測点の集約配信（2026-10-30追記）

- アメダスの積雪深観測点（336）だけでは関東南部などで「近くの3地点目が50km先」になる（2026-10-30 利用者報告）。気象庁の解析積雪深は PNG タイルだけで数値の経路が無いため、**国交省と県の道路管理者が公開する積雪深センサーの値を `tools/snow_points.py` が monitor.yml（30分ごと）で集約し `data/snow_points.json` → `site/v1/snow_points.json` で配信**する。アプリ（1.6.9〜）は `app/lib/data/snow_points.dart` がアメダスと合算し、積雪タブの「近くの観測点」と都道府県一覧に出典の短い名（国交省・鳥取県…）を添えて出す。情報源は 10（国交省 道路情報提供システム 692・鳥取 223・広島 129・兵庫 101・石川 74・島根 58・岐阜 43・福井 38・富山 32・岡山 20。取得経路は同ツールの docstring）。数値があり観測から24時間以内の地点だけ配信し、「欠測」はアプリに持ち込まない。季節ゲートは JST 10/15〜5/15（`--force` で無視）
- **センサーの誤計測を気象庁の解析積雪深で弾く（2026-10-31）**。無雪期に石川 花園 166cm・京丹波 瑞穂 136cm・中津川 一本松 71cm などが観測時刻は当日のまま配信され、TestFlight で利用者（ユーザー本人）が「去年の値では」と指摘。配信元 API の生の値で、各県サイトも生のまま表示する作り（超音波積雪計が草や路面を拾う）。`snow_points.py` は全情報源から気温 `t` も取り、気象庁 `bosai/jmatile/data/snow/<basetime>/none/<basetime>/surf/snowd/8/{x}/{y}.png`（targetTimes の最新実況、z8・偶数ズーム限定、透明＝積雪なし）をその点と四方 5km の計 5 点で読んで、**全部透明なのに 10cm 以上、または 1cm 以上で気温 3℃ 以上の地点は配信しない**（`is_implausible` / `drop_implausible`。0cm はタイルを見ずに残す。タイルが取れない回は気温 8℃ 以上だけ弾く）。初回で 28 地点を除外。春の残雪は解析にも出るので季節によらず使える。降り始めの 1〜2 時間は解析が追いつかず 10cm 以上の実測を隠しうる（許容）
- **センサーの気温欄は回によって空になる（2026-11-02 国交省 552 地点中 140 地点が空の回があり、山形の 6 地点が 1〜3cm の誤計測のまま配信された）**。気温が無い点は最寄り 30km 以内のアメダス（`bosai/amedas/data/map/<最新時刻>.json` の temp、品質フラグ 0 のみ）の気温で照合する（`AmedasTemps`。使った値は `ta` に持つが配信しない）。除外ログには「気温7.5℃(アメダス)」と出る。**解析積雪深が周囲 0 の点は、気温に関係なく除外する（2026-11-02 ユーザー決定）**。例外は 50km 以内のアメダスが 1cm 以上の積雪を観測しているとき（解析が追いついていない降り始め）だけ。アメダスが取れない回は従来の気温 3℃ 規則。解析が周囲に積雪を描いている点は残す（11/2 のカルシュナイ 3cm・奥霧立 2cm は、石北峠・三国峠のカメラに路肩の雪が写っており本物とみられる）
- **周囲に積雪があっても桁違いの値は弾く（2026-11-21）**。花巻 赤部トンネル坑口（釜石道）が 355cm で配信され利用者（ユーザー本人）が指摘。周囲の解析積雪深は 5〜20cm で「周囲に積雪なし」の規則に掛からなかった。`SnowAnalysis.max_around` がその点と四方 5km の解析積雪深の階級上限（タイルの色 → 5/20/50/100/150/200cm、`ANALYSIS_BAND_MAX_CM`）の最大を返し、センサー値が **上限×3＋30cm** を超えたら除外する（`exceeds_analysis`。峠のセンサーは解析より深く出るので緩め。上限 20cm なら 90cm まで残る）。同じ規則で中津川 一本松 57cm（周囲 5cm 未満）も落ちる
- **道路情報提供システムの積雪深の数値はカメラ静止画と同じ扱い**（2026-10-30 ユーザー決定。出典明記で直接利用、国交省から連絡があれば見直す）。県サイトは一般的な著作権条項のみ（福井・広島は無断転載禁止文言があるがカメラと同じ扱い）
- 無雪期（10/30）の確認では広島は値が空、岡山は全点休止、兵庫は「--」ばかりで、冬の実値の形は未確認。**初雪のあと、広島・兵庫・岡山の値が入るか、政令市の市区町村名・24時間降雪の表示を実機で確認**すること。国交省の `cities_cd` は政令市だと市コード（下3桁 100）なので区単位に逆ジオコーダで引き直している
- **岐阜（douro.pref.gifu.lg.jp）は GitHub Actions のランナーから接続がタイムアウトする**（高知水防・高島市・三重道路と同じく海外 IP を通さないとみられる。手元の Mac からは取れる）。失敗した情報源は前回の点のうち24時間以内のものだけ残すので、取れないあいだは配信から自然に消える。monitor.yml の timeout-minutes は死活監視 22 分＋通行規制 2 分＋積雪 1 分で 25 分を超えたため 30 に上げた（2026-10-30）
- **川の防災情報の積雪観測所（テレメータ 125、山間・ダム中心）はサーバーで集約せず、端末が積雪タブを開いたときに「近くの観測点」に入った分（最大3件）だけ直接取る**（規約でツールによる定期収集を控えるよう求めているため。水位グラフと同じ扱い）。観測所の表は `tools/kawabou_snow_stations.py` が `app/assets/data/kawabou_snow_stations.json` に生成（twnarea.json の snwExistFlg → twnlist の obsSnow → `master/obs/snw/<obsFcd>.json`。冬前に一度回せば足りる）。値は `tmlist/snw/YYYYMMDD/HHmm/<obsFcd>.json` の obsValue.snwdp（`snwdpCcd≠0` は欠測、hrValues は時間値）を `app/lib/data/kawabou_snow.dart` が 10 分スロットを3つさかのぼって読む。都道府県一覧には入れない（全観測所を取りに行くことになる）
- 使えなかった情報源: 新潟（robots で全面禁止）、長野（県サイトがメンテ中）、青森（座標なし・リンク事前連絡）、福島（日次・停止）、栃木（セッション型）、群馬（自動観測3地点のみ・座標なし）、NEXCO 3社、ウェザーニュース（有料）。照会すれば使える候補: 京都府 道路情報提供システム（滋賀・福井・国交省近畿のセンサー 214 地点、規約の記載なし）、防災科研 SW-Net（山地 16 地点）。照会文は docs/inquiries_2026-10-30.md（回答があるまで組み込まない）

## カメラ詳細「この地点の天気」カード（1.7.0、2026-11-02追記）

- `app/lib/ui/point_weather_card.dart`（表示）と `app/lib/data/point_weather.dart`（取得）。国内カメラ全部に出す。構成はウェザーニュースのウィジェットに倣い、大きな現在気温（最寄り 30km 以内のアメダス。観測点表は同梱 `assets/data/amedas_stations.json`、`tools/amedas_stations.py` 生成）→ 3 時間ごとの気温の折れ線＋天気マーク＋降水量/降雪量/降水確率（自サイト `v1/wdist/<lat0>_<lng0>.json` の 5km メッシュ）→ 週間（府県予報 [1]＋[0]。**11時・17時発表の週間は翌日から始まるので、今日の列は [0] の日別天気・6 時間降水確率の最大・今日明日の最高最低気温で作る**（2026-11-03 利用者指摘）。11時発表の今日の最低は 09 時の後ろに最高と同じ値で入るので使わない。**気温の地点は週間が府県に 1 地点（横浜・札幌・静岡）だけ**なので、今日明日は [0] の地点（横浜・小田原・三島…）からカメラに最も近いもの（`amedas_stations.json` の座標で `_nearestArea`）、3 日目からは週間の地点。注記は「気温は今日明日が 小田原、それ以降は 横浜」。気象庁の 2週間気温予報（data.jma.go.jp/cpd/twoweek、`data/<fuk>/data_<No>.json`）は全国 155 の気象官署だけで週間より細かくならないため不採用）→ 出典行
- **風は 3 時間予報に出さない**（2026-11-02 ユーザー決定。気象庁に点単位の風予報が無く、地域時系列予報の区域値は沿岸に引っ張られて内陸で過大だった）。VPFD（`jmatile/data/wdist/VPFD/<class10>.json`）の風の解析はデータ層に残してあり、点単位の風を入れるなら Apple WeatherKit（iOS はネイティブ、Android は署名鍵のサーバーが要る）か Open-Meteo 有料プランが候補
- 天気マークは Meteocons（Bas Milius, MIT。npm `@meteocons/svg-static` の fill 版）を `tools/weather_icons.mjs` で 144px PNG にして `assets/weather/` に同梱（LICENSE.txt をライセンス画面に登録）。**2026-11-03 ウェザーニュース風に刷新**: 元画像は種別ごとの 1 枚（clear-day / overcast / rain / extreme-rain / sleet）だけ使い、アプリが白一色（`colorBlendMode: srcIn`）で不透明の色タイルに描く。雪だるまは Meteocons のを白くすると形だけで判別できないため Tabler Icons（MIT、LICENSE_tabler.txt）の形を白塗り・目とボタン抜きにした `snowman-white`、雷雨は元 SVG の雲と雨粒だけ白にして稲妻の黄色を残した `thunderstorms-rain-white`（SVG は `tools/weather_icons/`、rsvg-convert で生成。この 2 つは実行時に塗らない `isPrecolored`）。気象庁の天気コードとの対応は `weatherIconSpec`（TELOPS 表で照合済み）。**組み合わせの表し方はウェザーニュースに倣う（2026-11-03 ユーザー要望。マークは Meteocons のまま）**: 「のち」は正方形タイルを斜線で 2 分割し左上＝前半・右下＝後半（`_SplitTilePainter`。矢印は廃止）、「時々・一時」は主のマークに右下の三角で副のマーク（`_CornerPainter`。composite 名は `WeatherIcon.kindsOf` で主・副に分ける）。下地は種別の色（晴＝橙・くもり＝灰・雨＝青・雪＝水色・みぞれ＝青灰・雷雨＝濃青、`tileColor`）で、**太陽は橙に黄色だと埋もれるので白一色のシルエット（`colorBlendMode: srcIn`）にする**。半透明の面は、半透明なので面は重ねずに塗る（重ねると混ざる）。2026-11-02 に気象庁アイコンから差し替え（ユーザー判断: 見た目が AI っぽい）。**雪は必ず雪だるま**: 「雪」は snowman、「くもり時々雪」「晴れ時々雪」（overcast-snow / partly-cloudy-day-snow）は雲・晴れのマークの右下に小さな雪だるまを重ねる（`WeatherIcon.snowBase`。2026-11-03 利用者指摘: 標準の雲＋結晶は雪に見えない）。みぞれ（sleet）はそのまま
- 現在気温の右に市区町村の警報・注意報バッジ（`lib/data/muni_warnings.dart`。気象庁 r8 の官署別 JSON を官署×報種別で合算、5 分控え。最上位の段階を「注意報 (Lv.2)」形式で 1 つ、タップで一覧シート）。段階の色・順位・コード群は `lib/data/warning_levels.dart` に切り出して bosai_screen と共用

## 天気分布予報の配信（2026-11-02追記）

- カメラ詳細「この地点の天気」用に、気象庁の天気分布予報（5km メッシュ・3時間ごと・約2日分）を `tools/wdist_grid.py` が `site/v1/wdist/` に生成する。一覧 `bosai/jmatile/data/wdist/targetTimes.json`（basetime/validtime は UTC。要素は validtime ごとに違う）、気温は `surf/temp_point/data.geojson`（生 gzip のことあり。32,496点、格子 lat=0.025+0.05i・lng=0.03125+0.0625j）、天気 wm・降水 r3・降雪 s3 は PNG タイル（偶数ズーム。z6 で格子点の画素を読む）
- 色→コード（±8 許容、透明=0）: wm 晴(255,170,0)=1 / くもり(170,170,170)=2 / 雨(0,65,255)=3 / 雨or雪(160,210,255)=4 / 雪(242,242,255)=5。r3 は 1–5・5–10・10–15・15–20・20以上=1〜5、s3 は 1–3・3–6・6以上=1〜3。表は wdist_grid.py の docstring
- 出力は 2° ブロック（`<lat0>_<lng0>.json`、約55本・計32,496点・合計4MB 強）と `index.json`（basetime・validtimes・blocks）。形式はアプリ側（別担当 `app/lib/data/point_weather.dart`）と合意済みなので変えるときは両方直す
- publish は30分ごとだが気象庁の発表は1日3回なので、`sync_site()` は公開中 `https://kotopapa.github.io/livecam-jp/v1/wdist/index.json` と basetime が同じならブロック一式をダウンロードして再利用し、違うときだけ気象庁から生成する（約1,000タイル・0.2秒間隔で約2分）。どちらも取れなければ何も置かない（アプリは無い前提で動く）。publish.yml に `pip install -r requirements.txt` を足した（requests・Pillow が要る。build.py は無ければ wdist をスキップ）

## アプリサイズの削減（2026-11-09追記）

- 配信サイズの実測は `bundletool build-apks --device-spec=<arm64/420dpi/ja の json> --mode=default` → `bundletool get-size total`（AAB 78MB のうち利用者に届くのは約 14MB。BUNDLE-METADATA のデバッグシンボル 91MB・proguard.map 62MB は Play が保管するだけ）。1.7.3 で 18.8MB → 14.3MB
- **起動画面の元画像は `assets/splash_src/splash.png`**（pubspec の assets に含めない。以前は `assets/images/` にあり Flutter の assets として 2.3MB 同梱されていたが、アプリ内では一度も表示していない）。ネイティブ側は Android `res/drawable*/background.webp`（q90、約 300KB）、iOS `LaunchBackground.imageset/background.jpg`（q85、約 500KB）に手で変換して置いてある。**`dart run flutter_native_splash:create` を再実行すると PNG（1.7MB/2.3MB）に戻る**ので、再生成したら cwebp / sips で変換し直す。Android 12 以降は OS のアイコン起動画面が出るだけで、この画像が全面表示されるのは Android 11 以前
- オンボーディングの挿絵は WebP（q92、各 40KB。PNG は各 280KB だった）。Flutter は WebP を標準で表示できる
- 未使用の依存を外した: cupertino_icons（フォント 257KB が同梱されていた）、youtube_player_iframe（埋め込みは自前の WebView）。`image` パッケージは `lib/util/png_encoder.dart`（RGBA→PNG の最小エンコーダ、zlib は dart:io）で置き換えた（タイルの切り出しで iOS の Google Maps SDK が Flutter 標準の PNG を受け付けない問題の回避に使っていた）
- 残りの内訳（arm64）: libflutter.so 11.8MB（エンジン。削れない）・libapp.so 11.1MB（Dart コード）・classes.dex 7.4MB（Firebase 3 種・AdMob・Maps・Billing。R8 の minify/shrink は有効）。**`--split-debug-info` を付けると libapp.so は 9.4MB（−1.6MB）になるが、Crashlytics の Dart スタックトレースが読めなくなるため、採用するなら `firebase crashlytics:symbols:upload` をリリース手順に組み込む必要がある**（未採用）

## カテゴリ「空」とウェザーニュースのカメラ（2026-12-20追記）

- **カテゴリ `sky`（空）を 1.7.12 で追加**。上空を映すお天気カメラ用で、ウェザーニュースのライブカメラ（ID `curated-wni-<camid小文字>`、curated_still.yaml、個別ページへの誘導型）に付けている。名前で海岸・港湾・道路と分かるものはその種類のまま
- **アプリは知らないカテゴリのカメラを地図に出さない**（`AppState.enabledCategories` に含まれるものだけ表示）。1.7.11 以前では `sky` のカメラが見えない。今後カテゴリを足すときは、先にアプリを公開してから台帳を切り替える。公式サイト（site/build.py の LP_CATS）は知らないカテゴリを other に数えるので落ちない
- ウェザーニュースは規約で転載・転用に事前許諾が要るため、画像は載せず誘導型だけ（2026-12-20 ユーザー判断で全件採用。既存カメラと 500m 以内で同名のものは重複として外した）。座標は配信元の値が小数 3 桁なので approx、municipality は配信元の市区町村コード
- **応答の遅い誘導先ページは 1 回の監視で古い順に 40 台まで**（`monitor/main.py` の `SLOW_PAGE_HOSTS` / `limit_slow_pages`）。ウェザーニュースの個別ページは初回の応答に数秒かかり約 3,000 台あるので、全部を毎回確認すると時間予算を食う。1 台あたり 1〜2 日に 1 回の確認になる
- 地図の検索窓の下に種類のチップ（`MapCategoryChips`、順は `categoryChipOrder`）。何も選んでいなければ全種類、押すとその種類だけ、続けて押すと足す・外す（`AppState.tapCategoryChip`）。下部の「絞り込み」と同じ `enabledCategories` を共有する
- 地図のピンは、画面付近が 120 個以内なら全部を個別に、超えるなら 120 個に収まるいちばん細かい束にする（`finestItemsWithin`）。120 個の上限は iOS の Google Maps SDK の制約で変えていない。密な地域で全部を個別に出すには、ピンをタイルに描き込む方式が要る（未着手）
- 手動のお知らせ Push は `push-test.yml` に `collapse`（複数トピックを購読している人にも 1 件にまとめる）を付けて送る。2026-12-20 に関東の雪予報で初めて実施。毎回ユーザーの明示の指示で送る

## 道路カメラの再調査（2026-12-20追記）

- 利用者の指摘「道路のカメラが少ない地域がある」を受けて 8 班で調べ、ユーザー判断で採用した分を追加した。ID は `mlit-roadinfo-8[345]c*`（道路情報提供システムの関東・北陸・中部）、`curated-still-ihighway-*`（SA・PA）、`curated-rd-s-*`（静止画）、`curated-rd-w-*`（誘導型）、`curated-rd-y-*` と `curated-vo-lc24-*`（YouTube）
- **道路情報提供システムの関東(83)・北陸(84)・中部(85)は、事務所サイト直のパーサが拾っていない地点が約 250 あった**（新潟 107・静岡 50・三重 46・岐阜 33 など）。既存の道路カメラから 300m 以内に無く、名前も一致しない 238 台を `mlit_roadinfo` 型で台帳に直接入れた。`crawler/sources/mlit_roadinfo.py` の BUREAUS は変えていない（週次クロールの対象外のまま。monitor は feed.url ごとに解決するので動く）。この 3 局を調べ直すときは、管理 ID と 300m・名前の照合で差分を出す
- **近畿地方整備局の事務所ページ（`https://www.seishiga.kkr.mlit.go.jp/<事務所>/pic/C<5桁>.jpg`、固定 URL・10 分更新）には、道路情報提供システムに無い地点がある**（大阪国道は全部。C 番号は同システムの管理 ID `86C<5桁>` と同じ）。座標は公開が無く、名前からの推定
- **画像ファイル名だけで台帳との重複を判定しない**。`C00200.jpg` のような番号は、和歌山県の河川カメラや関東地整と偶然一致する。重複は画像 URL の完全一致か、ホストまで含めて見る
- **iHighway の誘導型の座標を IC 名で引くと同名の地名に飛ぶ**（名神 大津IC が熊本県大津町、九州道 広川IC が和歌山県広川町に置かれていた。2026-10-04 の見直しで exact にしていた 2 台）。SA・PA は OpenStreetMap の `highway=services|rest_area` を名前で引き、上り・下りを見分けて置いた
- 県・市の静止画の出どころ: 岡山県 冬期道路気象 `road-camera.pref.okayama.jp/img/current_poNN.jpg`（20）、熊本県 `asoroadlive.jp/www/cameraimg/camera_<ID>.jpg`（http のみ、17）、大田市 `iot-dataview.ginzan-tv.jp/cam/odacity/camNNN/cam_photo.jpg`（15）、浜松河川国道 国道 474 号 `live_view_road/pc/img/PCR10NNL.jpg`（13。位置はキロポストから IC 間を按分）、山形県 鍋越峠 `pref.yamagata.jp/r347/cmN.jpg`、福島県 大峠 `absv1.f-road.info/ca/cam940Nb.jpg`
- 県の道路カメラが無い県: 香川・徳島・鹿児島・宮崎・沖縄。徳島県は公開システムを整備中（2027 年に再確認）
- **都度解決型の追加（2026-12-20）: 掲載ページに毎回変わる画像 URL が埋まっているサイトは `crawler/sources/page_latest.py`**。feed.type は `camidx_latest` を流用し（アプリの更新なしで出る）、feed.url が掲載ページ、feed.camera_ref がページ内の目印。monitor はホスト名（`page_latest.HOSTS`）で見分け、ページごとに 1 回だけ取って全台を解決する。広島市「道守人」29 台（`kouiki-nw.jp/<区>/`、camera_ref は `CA-012` の形、約 10 分ごと、座標は区ページの地図の値）。滋賀県道路公社 琵琶湖大橋（トップページの `img#live_picture`、約 1 分ごと）は解決の分岐だけ残してあるが、**古い画像が 40 分以内に消える**（30 分おきの監視では配信した URL が切れる）ので誘導型にした。この型に載せられるのは、古い画像が数時間残るサイトだけ（道守人は 2 時間前の画像が残っていた）。同じ型のサイトを足すときは HOSTS と `resolve_all` に分岐を足す

## みんなの天気（天気投票）（2026-12-26追記）

- 地図の下部シートに「現在地の気象情報＋みんなの天気」を出す（`app/lib/ui/weather_vote_panel.dart`、データ層 `app/lib/data/weather_votes.dart`）。下部シートは起動直後は畳んでおく（それまでは開いた状態で始めていた）。現在地が分からない（位置情報が未許可・国外）ときは何も出ない
- **単位は気象庁の一次細分区域**（ユーザー決定。市区町村は票が集まらず、都道府県は天気が合わない）。市区町村ごとの数も同じ文書に持ち「うち藤沢市 3人」と添える。送るのは区域コード・市区町村コード・天気の種類だけ（座標と端末の識別子は送らない）
- Firestore `wvotes/{JST日付}_{区域コード6桁}` の 1 文書に 30 分枠ごとの数（`a.t27.r` = 区域の 13:30 枠の雨、`m14205.t27.r` = 藤沢市の同じ枠。種類は s 晴れ / c くもり / r 雨 / n 雪 / t 雷）。**この機能だけアプリが Firestore を読む**（REST の get。一覧は不可）。規則の控えは `firestore.rules`
- 「いま」は現在の 30 分枠＋前の 2 枠（`VoteTally.nowSlotCount = 3`。票は 60〜90 分残る。2026-12-27 に 2 枠から広げた: 利用者が少ないうちは 0 の時間が大半で、自分の票の印（1 時間）より先に数が消えていた。票が集まるようになったら 2 に戻すと正確）、移り変わりは 1 時間ごとの最多を 6 時間ぶん（同数は荒れているほう）。1 台 1 時間 1 票で、1 時間以内に別の天気を押すと前の票を引いて足す（端末側の制限。サーバーでは強制していない）
- App Check は入れていない（強制すると、トークンを送らない旧版の閲覧カウント送信が止まる）。古い文書の掃除は未実装（1 日あたり最大約 140 文書）
- **見るだけの表示（1.7.13）**: 地図を別の区域へ動かすと、その区域の票に替わる（`nearestMunicipality` ＝ 地図の中心から 30km 以内でいちばん近い国内カメラの市区町村。逆ジオコーダは呼ばない。ズーム 9 未満は現在地のまま。止めて 1 秒後に読む）。1 行目の「現在地」で戻る。カメラ詳細の天気カードの下にもその区域の票を出す（`AreaVotesSection`。直近 6 時間に票があるときだけ）。**投票できるのは現在地の区域だけ**（ユーザー決定）。読んだ文書は 4 分控える（`WeatherVotes.cacheTtl`。現在地の定期更新と復帰は控えを使わない）。位置情報が未許可でも、見ている区域の票は出る
- **5 分ごとの更新（`_refreshEvery`）と復帰では、現在地に加えて、地図で見ている別の区域の票も読み直す**（`_reload` → `_refreshView`。2026-12-27。それまでは地図を動かすまで古い票のままだった）。通信節約中は定期更新しない。カメラ詳細の票は開いたときに読むだけ
- **移り変わりの時刻を押すと、マークの行がその時間帯の内訳に替わる（1.7.14、2026-12-27 利用者の質問「下の時間のマークは自分の履歴か」から）**。見出しの右は「8時台 5人」（`wvHourCount`）。「いま」のコマ・同じコマ・マークのどれかを押すと戻る。過去を見ているあいだにマークを押しても投票はしない。状態は `VoteBody`（`_VoteBodyState._hour`）が持ち、地図の下とカメラ詳細の両方で効く。Key は `weather_vote_hour_<0〜5>` と `weather_vote_hour_count`
- **区域の「いま」に票が無いときは、全国の直近 6 時間を出す（1.7.15、2026-12-29）**。30 分あたりの利用者が 10〜20 人では、約 140 の区域ごとの票がほとんど重ならず、大半の時間が「投票はまだありません」だった。「全国ではこの6時間に 8件」（人数ではなく票の数。同じ人が別の時間に入れた票もそれぞれ数える。2026-12-30 ユーザー決定）と、新しい順に 3 件の市区町村（マーク・名前・時刻。Key `weather_vote_nation`）。「いま」でなく 6 時間なのはユーザー決定（数が増える）。全国ぶんは `wvotes/{JST日付}_000000` に区域の文書と同じ形で持ち（`m06201.t27.n`）、投票のとき区域の文書と一緒に足す（`WeatherVotes.nationArea`、`fetchNation` → `NationNow`）。文書名が既存の規則の形に収まるので Firestore の規則は変えていない。1.7.14 以前の票は全国に入らない（端末の控えの `nation` が無い票は、移し替えで全国から引かない）。地図の下のパネルだけに出し、カメラ詳細には出さない。全国の文書は市区町村×枠×種類だけ項目が増えるので、1 日の票が数万になったら文書の上限（1MB）に注意
- **全国の行は、区域に票があっても出す（1.7.16、2027-01-02 利用者指摘: 投票したとたんに全国の行が消えていた）**。出さないのは過去の時間帯の内訳を見ているあいだだけ。投票の直後は控えを使わずに読み直し、自分の票を件数に入れる。**市区町村を押すと地図がその市区町村へ動く**（`WeatherVotePanel.onOpenMunicipality` → `map_screen` の `_openVoteMunicipality`。行き先は `municipalityCenter` ＝ その市区町村のカメラのうち、緯度・経度の中央値にいちばん近い 1 台の位置。カメラの位置そのものなので `nearestMunicipality` が同じ市区町村を返し、票がその区域に替わる。カメラが無い市区町村は動かない。ズームは 11 未満なら 11）。Key は `weather_vote_nation_<JIS5桁>`、Analytics は `weather_vote_nation_open`
- **1 行目（場所・気温・警報）は地図で見ている市区町村に合わせる**（2026-12-26 利用者指摘: 座間を見ているのに藤沢市の気温と注意報が出ていた）。同じ区域の別の市区町村を見ているあいだは、票は現在地の区域のままで投票もできる。気温は地図の中心から最寄りのアメダス。畳む矢印は、開いているとき下向き・畳んでいるとき上向き（上のシートの矢印と同じ向き）。**矢印は「押すと動く向き」を指す**: 画面の下に固定されて上へ開くもの（下部シートの取っ手・レイヤー操作板・天気の行）は開いているとき下向き、上から下へ開くもの（備えの説明・「いま起きていること」・ExpansionTile）は開いているとき上向き。レイヤー操作板だけ逆だったので 2026-12-30 に直した（1.7.15+80）。移り変わりの最後のコマ「いま」は、上の「いま」の数と同じ範囲も見る
