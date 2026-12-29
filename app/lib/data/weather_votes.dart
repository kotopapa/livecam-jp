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
/// - 全国ぶんは区域コード `000000` の文書に同じ形で持つ（`m06201.t27.n` = 山形市の
///   13:30 枠の雪）。区域の「いま」に票が無いとき「全国ではこの6時間に 8人」と、
///   新しい順の市区町村を出す（2026-12-29。利用者が少ないうちは区域ごとの票が
///   ほとんど重ならないため。「いま」でなく 6 時間なのはユーザー決定: 数が増える）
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
      required this.kind,
      this.nation = true});

  /// 全国の文書にも足した票か（1.7.14 以前の票は足していないので、移し替えで引かない）
  final bool nation;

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
        'nation': nation,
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
      nation: j['nation'] == true,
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
    readSlots(day, fields['a'], area);
    readSlots(day, fields['m$muni'], this.muni);
  }

  /// 文書の 1 項目（枠 → 種類 → 数の入れ子）を [into] に足し込む
  static void readSlots(String day, Object? v, Map<VoteSlot, Map<VoteKind, int>> into) {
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

  static Map<String, dynamic> _mapFields(Object? v) {
    if (v is! Map) return const {};
    final mv = v['mapValue'];
    if (mv is! Map) return const {};
    final f = mv['fields'];
    return f is Map<String, dynamic> ? f : const {};
  }
}

/// 全国の直近 6 時間の 1 市区町村ぶん
class NationVote {
  const NationVote(this.muni, this.kind, this.count, this.age, this.slot);

  /// JIS 5桁
  final String muni;

  /// いちばん多い天気（同数なら荒れているほう）
  final VoteKind kind;
  final int count;

  /// いちばん新しい票の枠が、現在の枠から何枠前か（0 が最新）
  final int age;

  /// いちばん新しい票の枠
  final VoteSlot slot;

  /// その枠の始まりの時刻（「14:30」）
  String get timeLabel => '${slot.index ~/ 2}:${slot.index.isEven ? '00' : '30'}';
}

/// 全国の直近 [WeatherVotes.windowHours] 時間。新しい順、同じ枠なら票の多い順
class NationNow {
  NationNow(this.recent);
  final List<NationVote> recent;

  int get total => recent.fold(0, (a, b) => a + b.count);

  /// 全国の文書（日付 → Firestore REST の文書）から作る
  factory NationNow.of(Map<String, Object?> docs, DateTime wall) {
    final slots = [
      for (var i = 0; i <= WeatherVotes.windowHours * 2; i++)
        VoteSlot.of(wall.subtract(Duration(minutes: 30 * i))),
    ];
    final byMuni = <String, Map<VoteSlot, Map<VoteKind, int>>>{};
    for (final e in docs.entries) {
      final doc = e.value;
      final fields = doc is Map ? doc['fields'] : null;
      if (fields is! Map) continue;
      for (final f in fields.entries) {
        final key = '${f.key}';
        if (!RegExp(r'^m[0-9]{5}$').hasMatch(key)) continue;
        VoteTally.readSlots(e.key, f.value, byMuni.putIfAbsent(key.substring(1), () => {}));
      }
    }
    final out = <NationVote>[];
    for (final e in byMuni.entries) {
      final counts = <VoteKind, int>{};
      int? age;
      for (var i = 0; i < slots.length; i++) {
        for (final c in (e.value[slots[i]] ?? const <VoteKind, int>{}).entries) {
          if (c.value <= 0) continue;
          counts[c.key] = (counts[c.key] ?? 0) + c.value;
          age ??= i;
        }
      }
      if (age == null) continue;
      var best = counts.keys.first;
      for (final k in VoteKind.values.reversed) {
        if ((counts[k] ?? 0) > (counts[best] ?? 0)) best = k;
      }
      // 同数は荒れているほう（values の後ろ）を採る
      for (final k in VoteKind.values) {
        if ((counts[k] ?? 0) == counts[best] && k.index > best.index) best = k;
      }
      out.add(NationVote(e.key, best, counts.values.fold(0, (a, b) => a + b), age, slots[age]));
    }
    out.sort((a, b) {
      final c = a.age.compareTo(b.age);
      if (c != 0) return c;
      final n = b.count.compareTo(a.count);
      return n != 0 ? n : a.muni.compareTo(b.muni);
    });
    return NationNow(out);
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

  /// 全国ぶんを持つ文書の区域コード（実在の区域コードと重ならない）
  static const nationArea = '000000';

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
    final docs = await _getDocs(area, daysOf(wall), maxAge);
    if (docs == null) return null;
    final tally = VoteTally();
    for (final e in docs.entries) {
      tally.addDocument(e.key, e.value, muni);
    }
    return tally;
  }

  /// 全国の直近 6 時間を読む。取得できなければ null
  Future<NationNow?> fetchNation({DateTime? nowJst, Duration maxAge = cacheTtl}) async {
    if (!enabled) return null;
    final wall = nowJst ?? jstNow();
    final docs = await _getDocs(nationArea, daysOf(wall), maxAge);
    return docs == null ? null : NationNow.of(docs, wall);
  }

  /// [area] の [days] ぶんの文書（日付 → 文書。無い日は null）。取得できなければ null
  Future<Map<String, Object?>?> _getDocs(String area, List<String> days, Duration maxAge) async {
    http.Client? opened;
    try {
      final out = <String, Object?>{};
      for (final day in days) {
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
        out[day] = doc;
      }
      return out;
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
        // 全国ぶん（同じ形の文書。区域コードだけ違う）
        if (prev != null && prev.nation)
          _write(nationArea, prev.muni, prev.slot, prev.kind, -1),
        _write(nationArea, muni, slot, kind, 1),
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
      _docs.remove(docId(slot.day, nationArea));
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
