/// みんなの天気（利用者の天気投票。2026-12-26）。
///
/// - 単位は気象庁の一次細分区域（「神奈川県東部」など約 140）。市区町村では票が
///   集まらず、都道府県では天気が合わないため（ユーザー決定）。市区町村ごとの数も
///   同じ文書に持ち、「うち藤沢市 3人」のように添える
/// - 送るのは区域コード・市区町村コード・天気の種類だけ（座標・端末の識別子は送らない）
/// - Firestore `wvotes/{JST日付}_{区域コード}` の 1 文書に、30 分枠ごとの数を持つ
///   （`a.t27.r` = 区域の 13:30 枠の雨、`m14205.t27.r` = 藤沢市の同じ枠）。
///   読むのは 1 文書（6 時間の窓が日付をまたぐときだけ 2 文書）
/// - 「いま」は直近 30〜60 分（現在の枠＋1 つ前の枠）。6 時間ぶんは 1 時間ごとの最多
/// - 1 台 1 時間 1 票。1 時間以内に別の天気を押すと票が移る（前の票を引いて足す）。
///   端末側の制限で、サーバーでは強制していない
library;

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../util/jst.dart';

/// 投票できる天気。[code] は Firestore の項目名
enum VoteKind {
  sun('s'),
  cloud('c'),
  rain('r'),
  snow('n'),
  thunder('t');

  const VoteKind(this.code);
  final String code;

  static VoteKind? ofCode(String c) {
    for (final k in values) {
      if (k.code == c) return k;
    }
    return null;
  }
}

/// 30 分枠（JST の日付と、その日の 0〜47 番目）
class VoteSlot {
  const VoteSlot(this.day, this.index);
  final String day;
  final int index;

  factory VoteSlot.of(DateTime wall) =>
      VoteSlot(jstDayKey(wall), wall.hour * 2 + (wall.minute >= 30 ? 1 : 0));

  String get field => 't$index';

  @override
  bool operator ==(Object other) =>
      other is VoteSlot && other.day == day && other.index == index;
  @override
  int get hashCode => Object.hash(day, index);
}

/// 自分の直近の票（端末内だけに持つ）
class MyVote {
  const MyVote(
      {required this.at,
      required this.slot,
      required this.area,
      required this.muni,
      required this.kind});

  /// 投票した instant
  final DateTime at;
  final VoteSlot slot;
  final String area;
  final String muni;
  final VoteKind kind;

  Map<String, dynamic> toJson() => {
        'at': at.toUtc().millisecondsSinceEpoch,
        'day': slot.day,
        'slot': slot.index,
        'area': area,
        'muni': muni,
        'kind': kind.code,
      };

  static MyVote? fromJson(Object? j) {
    if (j is! Map) return null;
    final kind = VoteKind.ofCode('${j['kind']}');
    final at = j['at'], day = j['day'], slot = j['slot'];
    if (kind == null || at is! int || day is! String || slot is! int) return null;
    return MyVote(
      at: DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
      slot: VoteSlot(day, slot),
      area: '${j['area']}',
      muni: '${j['muni']}',
      kind: kind,
    );
  }
}

/// 区域の集計（枠 → 種類 → 数）
class VoteTally {
  VoteTally({Map<VoteSlot, Map<VoteKind, int>>? area, Map<VoteSlot, Map<VoteKind, int>>? muni})
      : area = area ?? {},
        muni = muni ?? {};

  final Map<VoteSlot, Map<VoteKind, int>> area;

  /// 自分の市区町村ぶん
  final Map<VoteSlot, Map<VoteKind, int>> muni;

  static Map<VoteKind, int> _sum(
      Map<VoteSlot, Map<VoteKind, int>> src, Iterable<VoteSlot> slots) {
    final out = <VoteKind, int>{};
    for (final s in slots) {
      for (final e in (src[s] ?? const <VoteKind, int>{}).entries) {
        // 票の移し替えの行き違いで負になった数は 0 とみなす
        if (e.value > 0) out[e.key] = (out[e.key] ?? 0) + e.value;
      }
    }
    return out;
  }

  /// 「いま」に数える 30 分枠の数（現在の枠を含む）。3 なら票は 60〜90 分残る。
  /// 2（30〜60 分）では利用者が少ないうちは 0 の時間が大半で、自分の票の印（1 時間）
  /// より先に数が消えていた（2026-12-27）。票が集まるようになったら 2 に戻すと正確
  static const nowSlotCount = 3;

  /// 「いま」の枠（現在の 30 分枠と、その前の枠）
  static List<VoteSlot> nowSlots(DateTime wall) => [
        for (var i = 0; i < nowSlotCount; i++)
          VoteSlot.of(wall.subtract(Duration(minutes: 30 * i))),
      ];

  /// 「いま」の種類ごとの数（区域）
  Map<VoteKind, int> nowCounts(DateTime wall) => _sum(area, nowSlots(wall));

  /// [hour]（正時）から 1 時間ぶんの種類ごとの数（区域）
  Map<VoteKind, int> hourCounts(DateTime hour) =>
      _sum(area, [VoteSlot.of(hour), VoteSlot.of(hour.add(const Duration(minutes: 30)))]);

  /// 「いま」の自分の市区町村の票数
  int nowMuniTotal(DateTime wall) =>
      _sum(muni, nowSlots(wall)).values.fold(0, (a, b) => a + b);

  /// 1 時間ごとの最多（古い順に [hours] 個。最後が現在の時。票の無い時は null）。
  /// 同数なら雷・雪・雨・くもり・晴れの順（荒れているほうを出す）
  List<(DateTime, VoteKind?)> timeline(DateTime wall, {int hours = WeatherVotes.windowHours}) {
    final top = DateTime(wall.year, wall.month, wall.day, wall.hour);
    final out = <(DateTime, VoteKind?)>[];
    for (var i = hours - 1; i >= 0; i--) {
      final h = top.subtract(Duration(hours: i));
      // 最後のコマ「いま」は、上に出す「いま」の数（[nowSlots]）と同じ範囲も含める
      // （17:00 ちょうどに、16:30 の票が「いま 1人」なのにコマが空になっていた）
      final counts = _sum(area, {
        VoteSlot.of(h),
        VoteSlot.of(h.add(const Duration(minutes: 30))),
        if (i == 0) ...nowSlots(wall),
      });
      VoteKind? best;
      for (final k in VoteKind.values.reversed) {
        final n = counts[k] ?? 0;
        if (n > 0 && (best == null || n > (counts[best] ?? 0))) best = k;
      }
      out.add((h, best));
    }
    return out;
  }

  /// 手元の集計に足す（投票の直後、読み直しを待たずに表示へ反映する）
  void add(VoteSlot slot, VoteKind kind, int delta, {bool alsoMuni = true}) {
    for (final m in [area, if (alsoMuni) muni]) {
      final s = m.putIfAbsent(slot, () => {});
      s[kind] = (s[kind] ?? 0) + delta;
    }
  }

  /// Firestore REST の文書（`fields`）から、区域と [muni] の数を足し込む
  void addDocument(String day, Object? doc, String muni) {
    if (doc is! Map) return;
    final fields = doc['fields'];
    if (fields is! Map) return;
    void read(Object? v, Map<VoteSlot, Map<VoteKind, int>> into) {
      final slots = _mapFields(v);
      for (final e in slots.entries) {
        if (!e.key.startsWith('t')) continue;
        final idx = int.tryParse(e.key.substring(1));
        if (idx == null || idx < 0 || idx > 47) continue;
        for (final k in _mapFields(e.value).entries) {
          final kind = VoteKind.ofCode(k.key);
          final v = k.value;
          final n = v is Map ? int.tryParse('${v['integerValue']}') : null;
          if (kind == null || n == null) continue;
          final s = into.putIfAbsent(VoteSlot(day, idx), () => {});
          s[kind] = (s[kind] ?? 0) + n;
        }
      }
    }

    read(fields['a'], area);
    read(fields['m$muni'], this.muni);
  }

  static Map<String, dynamic> _mapFields(Object? v) {
    if (v is! Map) return const {};
    final mv = v['mapValue'];
    if (mv is! Map) return const {};
    final f = mv['fields'];
    return f is Map<String, dynamic> ? f : const {};
  }
}

class WeatherVotes {
  WeatherVotes({http.Client? client, SharedPreferences? prefs}) : _client = client, _prefs = prefs; // ignore: prefer_initializing_formals

  final http.Client? _client;
  SharedPreferences? _prefs;

  /// 移り変わりを出す時間数
  static const windowHours = 6;

  /// 同じ票とみなして移し替える時間（1 台 1 時間 1 票）
  static const revoteWindow = Duration(hours: 1);

  static const _myVoteKey = 'weather_vote_last';
  static const _collection = 'wvotes';

  static bool get enabled => firebaseProjectId.isNotEmpty;

  static String get _base =>
      'projects/$firebaseProjectId/databases/(default)/documents';

  static String docId(String day, String area) => '${day}_$area';

  /// 区域コードと市区町村コードの形（Firestore の項目名に入れるので数字だけ）
  static bool validCodes(String area, String muni) =>
      RegExp(r'^[0-9]{6}$').hasMatch(area) && RegExp(r'^[0-9]{5}$').hasMatch(muni);

  Future<SharedPreferences> _p() async => _prefs ??= await SharedPreferences.getInstance();

  /// 自分の直近の票（[now] から 1 時間以内で、同じ区域のものだけ）
  Future<MyVote?> myVote(String area, {DateTime? now}) async {
    try {
      final raw = (await _p()).getString(_myVoteKey);
      if (raw == null) return null;
      final v = MyVote.fromJson(jsonDecode(raw));
      if (v == null || v.area != area) return null;
      final age = (now ?? DateTime.now()).difference(v.at);
      return age.isNegative || age >= revoteWindow ? null : v;
    } catch (_) {
      return null;
    }
  }

  /// 窓に掛かる日付（今日と、6 時間前が前日ならその日）
  static List<String> daysOf(DateTime wall) {
    final first = jstDayKey(wall.subtract(const Duration(hours: windowHours)));
    final today = jstDayKey(wall);
    return first == today ? [today] : [first, today];
  }

  /// 読んだ文書の控え（文書名 → 取得時刻と中身。無い文書は null を控える）。
  /// カメラ詳細や地図の移動先で同じ区域を続けて見ても、[cacheTtl] の間は読み直さない
  static final Map<String, (DateTime, Object?)> _docs = {};
  static const cacheTtl = Duration(minutes: 4);

  static void resetCache() => _docs.clear();

  /// 区域の集計を読む。取得できなければ null（文書が無いのは票が無いだけなので空の集計）。
  /// [maxAge] より新しい控えがあれば通信しない
  Future<VoteTally?> fetch(String area, String muni,
      {DateTime? nowJst, Duration maxAge = cacheTtl}) async {
    if (!enabled || !validCodes(area, muni)) return null;
    final wall = nowJst ?? jstNow();
    http.Client? opened;
    try {
      final tally = VoteTally();
      for (final day in daysOf(wall)) {
        final id = docId(day, area);
        final hit = _docs[id];
        Object? doc;
        if (hit != null && DateTime.now().difference(hit.$1) < maxAge) {
          doc = hit.$2;
        } else {
          final cl = _client ?? (opened ??= http.Client());
          final uri = Uri.parse('https://firestore.googleapis.com/v1/$_base/$_collection/'
              '$id?key=$firebaseApiKey');
          final r = await cl.get(uri).timeout(const Duration(seconds: 10));
          if (r.statusCode == 404) {
            doc = null;
          } else if (r.statusCode == 200) {
            doc = jsonDecode(utf8.decode(r.bodyBytes));
          } else {
            return null;
          }
          _docs[id] = (DateTime.now(), doc);
        }
        tally.addDocument(day, doc, muni);
      }
      return tally;
    } catch (_) {
      return null;
    } finally {
      opened?.close();
    }
  }

  static Map<String, dynamic> _write(String area, String muni, VoteSlot slot, VoteKind kind, int delta) => {
        'transform': {
          'document': '$_base/$_collection/${docId(slot.day, area)}',
          'fieldTransforms': [
            for (final path in ['a.${slot.field}.${kind.code}', 'm$muni.${slot.field}.${kind.code}'])
              {
                'fieldPath': path,
                'increment': {'integerValue': '$delta'},
              },
          ],
        },
      };

  /// 送る書き込み。[prev]（1 時間以内の自分の票）があれば引いてから足す
  static List<Map<String, dynamic>> buildWrites(
          String area, String muni, VoteSlot slot, VoteKind kind, MyVote? prev) =>
      [
        if (prev != null) _write(prev.area, prev.muni, prev.slot, prev.kind, -1),
        _write(area, muni, slot, kind, 1),
      ];

  /// 投票する。成功したら新しい自分の票を返す（同じ天気を押し直したときは前の票のまま）。
  /// 失敗は null
  Future<MyVote?> vote(String area, String muni, VoteKind kind, {DateTime? now}) async {
    if (!enabled || !validCodes(area, muni)) return null;
    final at = now ?? DateTime.now();
    final prev = await myVote(area, now: at);
    if (prev != null && prev.kind == kind) return prev;
    final slot = VoteSlot.of(toJstWallClock(at));
    final cl = _client ?? http.Client();
    try {
      final r = await cl
          .post(Uri.parse('https://firestore.googleapis.com/v1/$_base:commit?key=$firebaseApiKey'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'writes': buildWrites(area, muni, slot, kind, prev)}))
          .timeout(const Duration(seconds: 10));
      if (r.statusCode != 200) return null;
      // 移し替えでも「1 時間 1 票」の起点は最初の票のまま（押し直しで延ばさない）
      // 控えには自分の票が入っていないので、次は読み直す
      _docs.remove(docId(slot.day, area));
      if (prev != null) _docs.remove(docId(prev.slot.day, prev.area));
      final mine = MyVote(at: prev?.at ?? at, slot: slot, area: area, muni: muni, kind: kind);
      await (await _p()).setString(_myVoteKey, jsonEncode(mine.toJson()));
      return mine;
    } catch (_) {
      return null;
    } finally {
      if (_client == null) cl.close();
    }
  }
}
