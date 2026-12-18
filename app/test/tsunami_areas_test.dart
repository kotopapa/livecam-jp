import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n_test_app.dart';
import 'package:livecam_jp/app_state.dart';
import 'package:livecam_jp/data/api_client.dart';
import 'package:livecam_jp/data/cache_store.dart';
import 'package:livecam_jp/data/camera_repository.dart';
import 'package:livecam_jp/data/tsunami_areas.dart';
import 'package:livecam_jp/models/camera.dart';
import 'package:livecam_jp/ui/tsunami_cameras_screen.dart';

Camera cam(String id, String category, double lat, double lng, {String pref = '01'}) => Camera(
      id: id, name: id, category: category, prefecture: pref,
      feed: const Feed(type: FeedType.mlitRoadinfo, url: 'u', cameraRef: 'r'),
      operator: 'o', attribution: 'x',
      lat: lat, lng: lng, coordAccuracy: CoordAccuracy.exact,
    );

/// 東西にまっすぐな海岸線 2 区域（緯度 43.0、経度 145.0〜145.5 と 145.5〜146.0）
TsunamiAreas straightCoast() => TsunamiAreas.parse({
      'areas': [
        {
          'c': '100',
          'n': {'ja': '北海道太平洋沿岸東部', 'en': 'Eastern part of Pacific Coast of Hokkaido'},
          'l': [
            [43.0, 145.5, 43.0, 146.0]
          ]
        },
        {
          'c': '101',
          'n': {'ja': '北海道太平洋沿岸中部', 'en': 'Central part of Pacific Coast of Hokkaido'},
          'l': [
            [43.0, 145.0, 43.0, 145.5]
          ]
        },
      ]
    });

void main() {
  final body = jsonDecode(File('test/fixtures/tsunami_vtse41.json').readAsStringSync())
      as Map<String, dynamic>;

  test('本文から対象区域・種別・予想される高さを取り出す', () {
    final t = tsunamiTargetsOf(body);
    expect(t.map((e) => e.code), ['100', '101', '201', '210', '220']);
    expect(t.first.name, '北海道太平洋沿岸東部');
    expect(t.first.kindName, '津波予報（若干の海面変動）');
    expect(t.first.rank, 1);
    expect(parseTsunamiHeight(t.first.maxHeight), ('0.2', TsunamiHeightKind.under));
  });

  test('重い種別が先。解除・津波なしの区域は対象にしない', () {
    final t = tsunamiTargetsOfListEntry({
      'kind': [
        {'code': '210', 'kind': '津波予報（若干の海面変動）'},
        {'code': '220', 'kind': '津波注意報'},
        {'code': '100', 'kind': '大津波警報'},
        {'code': '101', 'kind': '津波警報'},
        {'code': '201', 'kind': '津波注意報解除'},
        {'code': '300', 'kind': '津波なし'},
      ]
    });
    expect(t.map((e) => e.code), ['100', '101', '220', '210']);
    expect(t.map((e) => e.rank), [4, 3, 2, 1]);
  });

  test('予想される高さの書式', () {
    expect(parseTsunamiHeight('3'), ('3', TsunamiHeightKind.exact));
    expect(parseTsunamiHeight('10+'), ('10', TsunamiHeightKind.over));
    expect(parseTsunamiHeight('>10'), ('10', TsunamiHeightKind.over));
    expect(parseTsunamiHeight(''), isNull);
    expect(parseTsunamiHeight(null), isNull);
  });

  test('海岸・港湾は 3km、それ以外は 1km 以内を拾い、近い区域にだけ入れる', () {
    final areas = straightCoast();
    // 緯度 0.01 度 ≒ 1.1km
    final cams = [
      cam('coast_2km', 'coast', 43.018, 145.8), // 約 2.0km → 入る
      cam('coast_4km', 'coast', 43.036, 145.8), // 約 4.0km → 入らない
      cam('port_on', 'port', 43.0, 145.6), // 海岸線上
      cam('river_0_5km', 'river', 43.0045, 145.7), // 約 0.5km → 入る
      cam('road_2km', 'road', 43.018, 145.7), // 約 2.0km → 入らない
      cam('west', 'coast', 43.005, 145.2), // 101 側
      cam('world', 'coast', 43.0, 145.6, pref: '99'), // 海外は対象外
    ];
    final targets = [
      const TsunamiTarget(code: '100', kindName: '津波注意報'),
      const TsunamiTarget(code: '101', kindName: '津波注意報'),
      const TsunamiTarget(code: '999', kindName: '津波注意報'), // 海岸線の無い区域
    ];
    final got = areas.camerasFor(targets, cams);
    expect(got['100']!.map((e) => e.$1.id), ['port_on', 'river_0_5km', 'coast_2km']);
    expect(got['101']!.map((e) => e.$1.id), ['west']);
    expect(got.containsKey('999'), isFalse);
    expect(got['100']!.last.$2, closeTo(1990, 60));
  });

  test('同梱アセットは 66 区域で、今回の発表の区域の名前と海岸線を持つ', () {
    final areas = TsunamiAreas.parse(
        jsonDecode(File('assets/data/tsunami_areas.json').readAsStringSync())
            as Map<String, dynamic>);
    for (final t in tsunamiTargetsOf(body)) {
      expect(areas.has(t.code), isTrue, reason: t.code);
      expect(areas.nameOf(t.code, 'ja'), t.name);
      expect(areas.nameOf(t.code, 'ja_Hira'), t.name);
    }
    expect(areas.nameOf('100', 'en'), 'Eastern part of Pacific Coast of Hokkaido');
    expect(areas.nameOf('100', 'zh_Hant'), '北海道太平洋沿岸東部');
    // 根室港付近（海岸線の近く）は区域 100 から 3km 以内
    expect(areas.distanceTo('100', 43.335, 145.585), lessThan(3000));
    // 震源（沖合 100km）は遠い
    expect(areas.distanceTo('100', 43.7, 147.0), isNull);
  });

  testWidgets('津波の画面は対象区域ごとに海岸のカメラを並べる', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final app = AppState(CameraRepository(
      api: ApiClient(client: MockClient((_) async => http.Response('x', 404))),
      cache: CacheStore(Directory(Directory.systemTemp.path)),
    ));
    app.repository.cameras = [
      cam('根室港', 'port', 43.0, 145.6),
      cam('内陸の道路', 'road', 43.2, 145.7),
    ];
    await tester.pumpWidget(testApp(TsunamiCamerasScreen(
      app: app,
      entry: const {'ttl': '津波予報', 'anm': '北海道東方沖'},
      areas: straightCoast(),
      targets: const [
        TsunamiTarget(code: '100', kindName: '津波注意報', maxHeight: '1'),
        TsunamiTarget(code: '101', kindName: '津波予報（若干の海面変動）', maxHeight: '<0.2'),
      ],
    )));
    await tester.pumpAndSettle();
    expect(find.textContaining('【津波予報】北海道東方沖'), findsOneWidget);
    expect(find.text('北海道太平洋沿岸東部'), findsOneWidget);
    expect(find.text('津波注意報'), findsOneWidget);
    expect(find.text('予想される津波の高さ 1m'), findsOneWidget);
    expect(find.text('根室港'), findsOneWidget);
    expect(find.textContaining('海岸から0.0km'), findsOneWidget);
    expect(find.text('内陸の道路'), findsNothing);
    // カメラの無い区域も見出しは出す
    expect(find.text('北海道太平洋沿岸中部'), findsOneWidget);
    expect(find.text('予想される津波の高さ 0.2m未満'), findsOneWidget);
    expect(find.text('この区域の海岸に近いカメラはありません'), findsOneWidget);
    expect(find.byIcon(Icons.videocam), findsOneWidget);
  });
}
