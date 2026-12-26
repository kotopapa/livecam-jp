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
  test('枠は JST の 30 分刻み', () {
    expect(VoteSlot.of(DateTime(2026, 12, 26, 13, 29)), const VoteSlot('20261226', 26));
    expect(VoteSlot.of(DateTime(2026, 12, 26, 13, 30)), const VoteSlot('20261226', 27));
    expect(VoteSlot.of(DateTime(2026, 12, 26, 0, 0)).field, 't0');
  });

  test('窓が日付をまたぐときだけ 2 日ぶん読む', () {
    expect(WeatherVotes.daysOf(DateTime(2026, 12, 26, 13)), ['20261226']);
    expect(WeatherVotes.daysOf(DateTime(2026, 12, 26, 3)), ['20261225', '20261226']);
  });

  test('いまの数は現在の枠と 1 つ前、移り変わりは 1 時間ごとの最多', () {
    final t = VoteTally()
      ..addDocument(
          '20261226',
          _doc({
            't27': {'n': 4, 'c': 1}, // 13:30
            't26': {'n': 3}, // 13:00
            't25': {'r': 9}, // 12:30（いまには入らない）
            't20': {'c': 2, 'r': 2}, // 10:00（同数は荒れているほう）
            't19': {'s': -1}, // 負は 0 とみなす
          }, muni: {
            't27': {'n': 2}
          }),
          '14205');
    final now = DateTime(2026, 12, 26, 13, 40);
    expect(t.nowCounts(now), {VoteKind.snow: 7, VoteKind.cloud: 1});
    expect(t.nowMuniTotal(now), 2);
    final tl = t.timeline(now);
    expect(tl.length, 6);
    expect(tl.map((e) => e.$1.hour), [8, 9, 10, 11, 12, 13]);
    expect(tl.map((e) => e.$2),
        [null, null, VoteKind.rain, null, VoteKind.rain, VoteKind.snow]);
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
    expect((bodies[0]['writes'] as List).length, 1);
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
    expect(w.length, 2);
    expect(w[0]['transform']['fieldTransforms'][0],
        {'fieldPath': 'a.t26.r', 'increment': {'integerValue': '-1'}});
    expect(w[1]['transform']['fieldTransforms'][0],
        {'fieldPath': 'a.t27.n', 'increment': {'integerValue': '1'}});
    expect(b!.at, t0);

    // 1 時間たてば新しい票
    await v.vote('140010', '14205', VoteKind.sun, now: t0.add(const Duration(minutes: 61)));
    expect((bodies[2]['writes'] as List).length, 1);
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

    // 行を押すと畳む
    await tester.tap(find.byKey(const Key('weather_vote_toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('weather_vote_snow')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
