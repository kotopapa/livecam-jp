import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:livecam_jp/app_state.dart';
import 'package:livecam_jp/data/api_client.dart';
import 'package:livecam_jp/data/cache_store.dart';
import 'package:livecam_jp/data/camera_repository.dart';
import 'package:livecam_jp/data/weather_votes.dart';
import 'package:livecam_jp/l10n/gen/app_localizations.dart';
import 'package:livecam_jp/models/camera.dart';
import 'package:livecam_jp/ui/weather_vote_panel.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

Map<String, dynamic> _slot(Map<String, int> kinds) => {
      'mapValue': {
        'fields': {
          for (final e in kinds.entries) e.key: {'integerValue': '${e.value}'}
        }
      }
    };

Map<String, dynamic> _doc(Map<String, Map<String, int>> area,
        {Map<String, Map<String, int>> muni = const {}}) =>
    {
      'fields': {
        'a': {
          'mapValue': {
            'fields': {for (final e in area.entries) e.key: _slot(e.value)}
          }
        },
        'm14205': {
          'mapValue': {
            'fields': {for (final e in muni.entries) e.key: _slot(e.value)}
          }
        },
      }
    };

void main() {
  setUp(WeatherVotes.resetCache);

  test('枠は JST の 30 分刻み', () {
    expect(VoteSlot.of(DateTime(2026, 12, 26, 13, 29)), const VoteSlot('20261226', 26));
    expect(VoteSlot.of(DateTime(2026, 12, 26, 13, 30)), const VoteSlot('20261226', 27));
    expect(VoteSlot.of(DateTime(2026, 12, 26, 0, 0)).field, 't0');
  });

  test('窓が日付をまたぐときだけ 2 日ぶん読む', () {
    expect(WeatherVotes.daysOf(DateTime(2026, 12, 26, 13)), ['20261226']);
    expect(WeatherVotes.daysOf(DateTime(2026, 12, 26, 3)), ['20261225', '20261226']);
  });

  test('いまの数は現在の枠と前の 2 つ（60〜90 分）、移り変わりは 1 時間ごとの最多', () {
    final t = VoteTally()
      ..addDocument(
          '20261226',
          _doc({
            't27': {'n': 4, 'c': 1}, // 13:30
            't26': {'n': 3}, // 13:00
            't25': {'s': 1}, // 12:30（いまに入る）
            't24': {'r': 9}, // 12:00（いまには入らない）
            't20': {'c': 2, 'r': 2}, // 10:00（同数は荒れているほう）
            't19': {'s': -1}, // 負は 0 とみなす
          }, muni: {
            't27': {'n': 2}
          }),
          '14205');
    final now = DateTime(2026, 12, 26, 13, 40);
    expect(t.nowCounts(now), {VoteKind.snow: 7, VoteKind.cloud: 1, VoteKind.sun: 1});
    // 14:00 になると 13:00 の枠までが「いま」
    expect(t.nowCounts(DateTime(2026, 12, 26, 14, 0)), {VoteKind.snow: 7, VoteKind.cloud: 1});
    expect(t.nowCounts(DateTime(2026, 12, 26, 15, 0)), isEmpty);
    expect(t.nowMuniTotal(now), 2);
    final tl = t.timeline(now);
    expect(tl.length, 6);
    expect(tl.map((e) => e.$1.hour), [8, 9, 10, 11, 12, 13]);
    expect(tl.map((e) => e.$2),
        [null, null, VoteKind.rain, null, VoteKind.rain, VoteKind.snow]);
  });

  test('最後のコマ「いま」は、いまの数と同じ範囲も見る', () {
    final t = VoteTally()
      ..addDocument('20261226', _doc({'t33': {'n': 1}}), '14205'); // 16:30
    final now = DateTime(2026, 12, 26, 17, 0);
    expect(t.nowCounts(now), {VoteKind.snow: 1});
    expect(t.timeline(now).last.$2, VoteKind.snow);
  });

  test('1 時間以内の押し直しは前の票を引いて足す', () async {
    SharedPreferences.setMockInitialValues({});
    final bodies = <Map<String, dynamic>>[];
    final v = WeatherVotes(
        client: MockClient((req) async {
          bodies.add(jsonDecode(req.body) as Map<String, dynamic>);
          return http.Response('{}', 200);
        }),
        prefs: await SharedPreferences.getInstance());
    final t0 = DateTime.utc(2026, 12, 26, 4, 20); // JST 13:20
    final a = await v.vote('140010', '14205', VoteKind.rain, now: t0);
    expect(a!.slot, const VoteSlot('20261226', 26));
    // 区域の文書と、全国の文書（区域コード 000000）の 2 つに足す
    expect((bodies[0]['writes'] as List).length, 2);
    final nation = (bodies[0]['writes'] as List)[1]['transform'] as Map;
    expect(nation['document'], endsWith('/wvotes/20261226_000000'));
    expect((nation['fieldTransforms'] as List).map((f) => f['fieldPath']),
        ['a.t26.r', 'm14205.t26.r']);
    final tr = (bodies[0]['writes'] as List)[0]['transform'] as Map;
    expect(tr['document'], endsWith('/wvotes/20261226_140010'));
    expect((tr['fieldTransforms'] as List).map((f) => f['fieldPath']),
        ['a.t26.r', 'm14205.t26.r']);

    // 同じ天気は送らない
    await v.vote('140010', '14205', VoteKind.rain, now: t0.add(const Duration(minutes: 5)));
    expect(bodies.length, 1);

    // 別の天気は引いて足す。起点は最初の票のまま
    final b = await v.vote('140010', '14205', VoteKind.snow,
        now: t0.add(const Duration(minutes: 20)));
    final w = bodies[1]['writes'] as List;
    expect(w.length, 4);
    expect(w.map((e) => (e['transform']['document'] as String).split('_').last),
        ['140010', '140010', '000000', '000000']);
    expect(w[2]['transform']['fieldTransforms'][1],
        {'fieldPath': 'm14205.t26.r', 'increment': {'integerValue': '-1'}});
    expect(w[0]['transform']['fieldTransforms'][0],
        {'fieldPath': 'a.t26.r', 'increment': {'integerValue': '-1'}});
    expect(w[1]['transform']['fieldTransforms'][0],
        {'fieldPath': 'a.t27.n', 'increment': {'integerValue': '1'}});
    expect(b!.at, t0);

    // 1 時間たてば新しい票
    await v.vote('140010', '14205', VoteKind.sun, now: t0.add(const Duration(minutes: 61)));
    expect((bodies[2]['writes'] as List).length, 2);
  });

  test('1.7.14 以前の票（全国に足していない）を移し替えるとき、全国からは引かない', () async {
    final t0 = DateTime.utc(2026, 12, 26, 4, 20);
    SharedPreferences.setMockInitialValues({
      'weather_vote_last': jsonEncode({
        'at': t0.millisecondsSinceEpoch,
        'day': '20261226',
        'slot': 26,
        'area': '140010',
        'muni': '14205',
        'kind': 'r',
      })
    });
    final bodies = <Map<String, dynamic>>[];
    final v = WeatherVotes(
        client: MockClient((req) async {
          bodies.add(jsonDecode(req.body) as Map<String, dynamic>);
          return http.Response('{}', 200);
        }),
        prefs: await SharedPreferences.getInstance());
    await v.vote('140010', '14205', VoteKind.snow, now: t0.add(const Duration(minutes: 10)));
    final w = bodies[0]['writes'] as List;
    expect(w.map((e) => (e['transform']['document'] as String).split('_').last),
        ['140010', '140010', '000000']);
    expect(w[2]['transform']['fieldTransforms'][0]['increment'], {'integerValue': '1'});
  });

  test('全国の直近 6 時間は新しい順。同じ枠なら多い順、同数は荒れているほう', () {
    Map<String, dynamic> m(Map<String, Map<String, int>> slots) => {
          'mapValue': {
            'fields': {for (final e in slots.entries) e.key: _slot(e.value)}
          }
        };
    final doc = {
      'fields': {
        'a': m({'t20': {'s': 9}}),
        'm06201': m({'t27': {'n': 1}}), // 13:30
        'm35215': m({'t28': {'s': 1, 'c': 1}}), // 14:00
        'm03201': m({'t28': {'n': 2}}),
        'm01100': m({'t15': {'s': 3}}), // 7:30（6 時間より前）
        'm40381': m({'t27': {'r': 1, 'c': -1}}),
        'mxx': m({'t28': {'s': 5}}),
      }
    };
    final n = NationNow.of({'20261226': doc, '20261225': null}, DateTime(2026, 12, 26, 14, 10));
    expect(n.recent.map((e) => (e.muni, e.kind, e.count, e.timeLabel)), [
      ('03201', VoteKind.snow, 2, '14:00'),
      ('35215', VoteKind.cloud, 2, '14:00'),
      ('06201', VoteKind.snow, 1, '13:30'),
      ('40381', VoteKind.rain, 1, '13:30'),
    ]);
    expect(n.total, 6);
  });

  testWidgets('区域に票が無いときは全国の 6 時間を出し、投票すると区域の数に替わる', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> all(String kind) => {
          'mapValue': {
            'fields': {for (var i = 0; i < 48; i++) 't$i': _slot({kind: 1})}
          }
        };
    final votes = WeatherVotes(
        client: MockClient((req) async {
          if (req.method != 'GET') return http.Response('{}', 200);
          if (!req.url.path.contains('_000000')) return http.Response('{}', 404);
          return http.Response(
              jsonEncode({
                'fields': {'m06201': all('n'), 'm35215': all('s')}
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'});
        }),
        prefs: prefs);
    WeatherVotes.resetCache();
    final app = AppState(CameraRepository(
        api: ApiClient(client: MockClient((_) async => http.Response('', 404))),
        cache: CacheStore(Directory.systemTemp)));
    final opened = <String>[];
    HereArea area(String muni, String name) => HereArea(
        muni: muni, muniName: name, area: '${muni.substring(0, 2)}0010', areaName: '区域', areaEnName: '');
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ja'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: WeatherVotePanel(
          app: app,
          votes: votes,
          loadExtras: false,
          onOpenMunicipality: opened.add,
          areaLoader: (m) async =>
              area(m, const {'06201': '山形市', '35215': '周南市'}[m] ?? ''),
          hereLoader: () async => area('14205', '藤沢市'),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('weather_vote_nation')), findsOneWidget);
    // 1 市区町村あたり 13 枠（6 時間＋現在の枠）× 1 票
    expect(find.text('全国ではこの6時間に 26件'), findsOneWidget);
    expect(find.text('山形市'), findsOneWidget);
    expect(find.text('周南市'), findsOneWidget);

    await tester.tap(find.byKey(const Key('weather_vote_snow')));
    await tester.pumpAndSettle();
    expect(find.text('いま 1人'), findsOneWidget);
    // 投票したあとも全国の行は残る（2027-01-02 利用者指摘）
    expect(find.byKey(const Key('weather_vote_nation')), findsOneWidget);
    // 市区町村を押すと、その市区町村へ地図を動かす合図が出る
    await tester.tap(find.byKey(const Key('weather_vote_nation_06201')));
    expect(opened, ['06201']);
  });

  test('区域・市区町村コードが数字でなければ送らない', () async {
    SharedPreferences.setMockInitialValues({});
    final v = WeatherVotes(client: MockClient((_) async => fail('送ってはいけない')));
    expect(await v.vote('14.010', '14205', VoteKind.sun), isNull);
    expect(await v.fetch('140010', 'abcde'), isNull);
  });

  testWidgets('票が無いときは案内だけ、マークを押すと投票されて数が出る', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var posts = 0;
    final votes = WeatherVotes(
        client: MockClient((req) async {
          if (req.method == 'GET') return http.Response('{}', 404);
          posts++;
          return http.Response('{}', 200);
        }),
        prefs: prefs);
    final app = AppState(CameraRepository(
        api: ApiClient(client: MockClient((_) async => http.Response('', 404))),
        cache: CacheStore(Directory.systemTemp)));
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ja'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: WeatherVotePanel(
          app: app,
          votes: votes,
          loadExtras: false,
          hereLoader: () async => const HereArea(
              lat: 35.34,
              lng: 139.49,
              muni: '14205',
              muniName: '藤沢市',
              area: '140010',
              areaName: '東部',
              areaEnName: 'Eastern Region'),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('藤沢市'), findsOneWidget);
    expect(find.text('まだ投票がありません。いまの天気は？'), findsOneWidget);
    expect(find.byKey(const Key('weather_vote_timeline')), findsNothing);

    await tester.tap(find.byKey(const Key('weather_vote_snow')));
    await tester.pumpAndSettle();
    expect(posts, 1);
    expect(find.text('いま 1人'), findsOneWidget);
    expect(find.byKey(const Key('weather_vote_timeline')), findsOneWidget);

    // 移り変わりの時刻を押すと、その時間帯の内訳に替わる（票の無い時は 0人）
    await tester.tap(find.byKey(const Key('weather_vote_hour_0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('weather_vote_hour_count')), findsOneWidget);
    expect(find.textContaining('時台 0人'), findsOneWidget);
    expect(find.text('いま 1人'), findsNothing);
    // 過去を見ているあいだにマークを押しても投票されず、「いま」に戻る
    await tester.tap(find.byKey(const Key('weather_vote_rain')));
    await tester.pumpAndSettle();
    expect(posts, 1);
    expect(find.text('いま 1人'), findsOneWidget);
    // 「いま」のコマでも戻る
    await tester.tap(find.byKey(const Key('weather_vote_hour_1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('weather_vote_hour_count')), findsOneWidget);
    await tester.tap(find.byKey(const Key('weather_vote_hour_5')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('weather_vote_hour_count')), findsNothing);
    expect(find.text('いま 1人'), findsOneWidget);

    // 行を押すと畳む
    await tester.tap(find.byKey(const Key('weather_vote_toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('weather_vote_snow')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  test('時間帯の内訳は、その時の 2 つの枠の合計', () {
    final t = VoteTally();
    final h = DateTime(2026, 12, 27, 8);
    t.add(VoteSlot.of(h), VoteKind.sun, 3);
    t.add(VoteSlot.of(h.add(const Duration(minutes: 30))), VoteKind.rain, 2);
    t.add(VoteSlot.of(h.add(const Duration(hours: 1))), VoteKind.snow, 5);
    expect(t.hourCounts(h), {VoteKind.sun: 3, VoteKind.rain: 2});
    expect(t.hourCounts(DateTime(2026, 12, 27, 7)), isEmpty);
  });

  test('地図の中心に近いカメラの市区町村を選ぶ。遠ければ null', () {
    Camera cam(String id, double lat, double lng, String? muni, {String pref = '14'}) =>
        Camera(
          id: id, name: id, category: 'river', prefecture: pref,
          municipality: muni, lat: lat, lng: lng,
          feed: Feed(type: FeedType.stillImage, url: 'https://example.jp/a.jpg'),
          operator: 'x', attribution: 'x', sourcePageUrl: 'https://example.jp/',
          coordAccuracy: CoordAccuracy.exact,
        );
    final cams = [
      cam('a', 35.34, 139.49, '14205'),
      cam('b', 35.45, 139.64, '14104'),
      cam('w', 35.341, 139.491, null, pref: '99'),
    ];
    expect(nearestMunicipality(cams, 35.35, 139.50), '14205');
    expect(nearestMunicipality(cams, 35.44, 139.63), '14104');
    expect(nearestMunicipality(cams, 33.0, 135.0), isNull);
    expect(municipalityCenter(cams, '14205'), (35.34, 139.49));
    expect(municipalityCenter(cams, '01100'), isNull);
  });

  testWidgets('地図を別の区域へ動かすと見るだけの表示になり、「現在地」で戻る', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var posts = 0;
    var perSlot = 2;
    final gets = <String>[];
    final votes = WeatherVotes(
        client: MockClient((req) async {
          if (req.method == 'GET') {
            gets.add(req.url.pathSegments.last);
            if (req.url.path.contains('_150010')) {
              return http.Response(
                  jsonEncode(_doc({
                    for (var i = 0; i < 48; i++) 't$i': {'n': perSlot}
                  })),
                  200);
            }
            return http.Response('{}', 404);
          }
          posts++;
          return http.Response('{}', 200);
        }),
        prefs: prefs);
    final app = AppState(CameraRepository(
        api: ApiClient(client: MockClient((_) async => http.Response('', 404))),
        cache: CacheStore(Directory.systemTemp)));
    Widget build(String? viewMuni) => MaterialApp(
          locale: const Locale('ja'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: WeatherVotePanel(
              app: app,
              votes: votes,
              loadExtras: false,
              viewMuni: viewMuni,
              areaLoader: (m) async => HereArea(
                  muni: m,
                  muniName: m.startsWith('15') ? '上越市' : '横浜市中区',
                  area: m.startsWith('15') ? '150010' : '140010',
                  areaName: m.startsWith('15') ? '新潟県上越' : '神奈川県東部',
                  areaEnName: ''),
              hereLoader: () async => const HereArea(
                  lat: 35.34,
                  lng: 139.49,
                  muni: '14205',
                  muniName: '藤沢市',
                  area: '140010',
                  areaName: '神奈川県東部',
                  areaEnName: ''),
            ),
          ),
        );
    await tester.pumpWidget(build(null));
    await tester.pumpAndSettle();
    expect(find.text('藤沢市'), findsOneWidget);

    // 同じ区域の中を動かしても現在地のまま
    await tester.pumpWidget(build('14104'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    // 1 行目は見ている市区町村に替わるが、票は現在地の区域のままで投票もできる
    expect(find.text('横浜市中区'), findsOneWidget);
    expect(find.byKey(const Key('weather_vote_back_here')), findsNothing);
    expect(find.text('まだ投票がありません。いまの天気は？'), findsOneWidget);

    // 別の区域へ動かすと、止めて 1 秒後にその区域の票を出す
    await tester.pumpWidget(build('15222'));
    await tester.pump(const Duration(milliseconds: 500));
    // 名前はすぐ替わり、現在地の名前には戻らない。票は読めるまで「まだありません」を出さない
    expect(find.text('上越市'), findsOneWidget);
    expect(find.text('藤沢市'), findsNothing);
    expect(find.text('この区域の投票はまだありません'), findsNothing);
    expect(find.text('みんなの天気（新潟県上越）'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('上越市'), findsOneWidget);
    expect(find.text('みんなの天気（新潟県上越）'), findsOneWidget);
    expect(find.text('いま 6人'), findsOneWidget);
    // 地図を動かさなくても、5 分ごとの更新で見ている区域の票を読み直す
    perSlot = 3;
    await tester.pump(const Duration(minutes: 5));
    await tester.pumpAndSettle();
    expect(find.text('いま 9人'), findsOneWidget);
    // 見るだけ: 押しても投票されない
    await tester.tap(find.byKey(const Key('weather_vote_snow')));
    await tester.pumpAndSettle();
    expect(posts, 0);

    // 「現在地」で戻る。戻した区域を見ているあいだは現在地のまま
    await tester.tap(find.byKey(const Key('weather_vote_back_here')));
    await tester.pumpAndSettle();
    expect(find.text('藤沢市'), findsOneWidget);
    await tester.tap(find.byKey(const Key('weather_vote_snow')));
    await tester.pumpAndSettle();
    expect(posts, 1);

    // 引いて見ると（viewMuni が null）現在地
    await tester.pumpWidget(build(null));
    await tester.pumpAndSettle();
    expect(find.text('藤沢市'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('カメラ詳細用: 票があれば出し、無ければ何も出さない', (tester) async {
    SharedPreferences.setMockInitialValues({});
    Future<void> pump(bool has) async {
      WeatherVotes.resetCache();
      final votes = WeatherVotes(
          client: MockClient((req) async => has
              ? http.Response(
                  jsonEncode(_doc({
                    for (var i = 0; i < 48; i++) 't$i': {'r': 1}
                  })),
                  200)
              : http.Response('{}', 404)));
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('ja'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AreaVotesSection(
            key: ValueKey(has),
            municipality: '14205',
            votes: votes,
            areaLoader: (m) async => HereArea(
                muni: m, muniName: '藤沢市', area: '140010', areaName: '神奈川県東部', areaEnName: ''),
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    await pump(false);
    expect(find.byKey(const Key('area_votes_section')), findsNothing);
    await pump(true);
    expect(find.byKey(const Key('area_votes_section')), findsOneWidget);
    expect(find.text('みんなの天気（神奈川県東部）'), findsOneWidget);
    expect(find.text('いま 3人'), findsOneWidget);
  });
}
