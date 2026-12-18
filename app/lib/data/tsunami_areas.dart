/// 津波警報・注意報・予報の対象区域（津波予報区）と、その海岸に近いカメラ。
///
/// 津波の行をタップしたとき、震源（沖合）の周辺ではなく、津波が来ると発表された
/// 海岸のカメラを出すために使う（2026-12-19 利用者報告: 北海道東方沖の津波予報で
/// 「50km以内にカメラがありません」と出た）。
/// - 対象区域は本文 `bosai/tsunami/data/<json>` の `Body.Tsunami.Forecast.Item[]`
///   （区域コード・日本語名・英語名・種別・予想される高さ）。取れないときは
///   list.json の `kind[]`（コードと種別だけ）で代える
/// - 区域の海岸線は同梱アセット `assets/data/tsunami_areas.json`
///   （`tools/tsunami_areas.py` が気象庁の GeoJSON と多言語辞書から生成。66 区域。
///   区域名は辞書の公式訳 ja / en / zh / zh_Hant / ko / vi）
/// - カメラは、海岸・港湾のカメラなら海岸線から 3km 以内、それ以外は 1km 以内
///   （河口や海沿いの道路）。海岸線は簡略化されていて、海岸・港湾のカメラの 95% が
///   3km 以内に収まる
library;

import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;

import '../models/camera.dart';

/// 種別の重さ。4=大津波警報 / 3=津波警報 / 2=津波注意報 / 1=津波予報 / 0=解除・津波なし
int tsunamiKindRank(String kindName) {
  if (kindName.contains('解除') || kindName.contains('なし')) return 0;
  if (kindName.contains('大津波警報')) return 4;
  if (kindName.contains('津波警報')) return 3;
  if (kindName.contains('津波注意報')) return 2;
  if (kindName.contains('津波予報')) return 1;
  return 0;
}

/// 発表の対象になっている 1 区域
class TsunamiTarget {
  const TsunamiTarget({
    required this.code,
    required this.kindName,
    this.name = '',
    this.enName = '',
    this.kindEnName = '',
    this.maxHeight,
    this.heightCondition,
  });

  /// 津波予報区のコード（例 100＝北海道太平洋沿岸東部）
  final String code;
  final String name;
  final String enName;

  /// 種別（例: 津波注意報、津波予報（若干の海面変動））
  final String kindName;
  final String kindEnName;

  /// 予想される高さ（本文の値のまま。"1"・"<0.2"・"10+" など。単位 m）
  final String? maxHeight;

  /// 高さを数値で出さないときの表現（「巨大」「高い」）
  final String? heightCondition;

  int get rank => tsunamiKindRank(kindName);
}

/// 本文から対象区域を取り出す（解除・津波なしは除く）。重い種別が先、同じなら区域コード順
List<TsunamiTarget> tsunamiTargetsOf(Map<String, dynamic> body) {
  final items = (((body['Body'] as Map?)?['Tsunami'] as Map?)?['Forecast'] as Map?)?['Item'];
  final out = <TsunamiTarget>[];
  if (items is List) {
    for (final it in items) {
      if (it is! Map) continue;
      final area = it['Area'], kind = (it['Category'] as Map?)?['Kind'];
      if (area is! Map || kind is! Map) continue;
      final code = '${area['Code'] ?? ''}';
      final kindName = kind['Name'] as String? ?? '';
      if (code.isEmpty || tsunamiKindRank(kindName) == 0) continue;
      final mh = it['MaxHeight'];
      out.add(TsunamiTarget(
        code: code,
        name: area['Name'] as String? ?? '',
        enName: area['enName'] as String? ?? '',
        kindName: kindName,
        kindEnName: kind['enName'] as String? ?? '',
        maxHeight: mh is Map ? mh['TsunamiHeight'] as String? : null,
        heightCondition: mh is Map ? mh['Condition'] as String? : null,
      ));
    }
  }
  return _sorted(out);
}

/// list.json の 1 報（`kind[]`）から対象区域を取り出す（本文が取れないときの代わり。名前は無い）
List<TsunamiTarget> tsunamiTargetsOfListEntry(Map<String, dynamic> entry) {
  final out = <TsunamiTarget>[];
  for (final k in (entry['kind'] as List? ?? const [])) {
    if (k is! Map) continue;
    final code = '${k['code'] ?? ''}';
    final kindName = k['kind'] as String? ?? '';
    if (code.isEmpty || tsunamiKindRank(kindName) == 0) continue;
    out.add(TsunamiTarget(code: code, kindName: kindName));
  }
  return _sorted(out);
}

List<TsunamiTarget> _sorted(List<TsunamiTarget> list) => list
  ..sort((a, b) {
    final r = b.rank.compareTo(a.rank);
    return r != 0 ? r : a.code.compareTo(b.code);
  });

/// 予想される高さの数値部分と種類。"<0.2" → (0.2, under)、"10+" → (10, over)、"3" → (3, exact)
enum TsunamiHeightKind { exact, under, over }

(String, TsunamiHeightKind)? parseTsunamiHeight(String? raw) {
  final s = (raw ?? '').trim();
  if (s.isEmpty) return null;
  if (s.startsWith('<')) return (s.substring(1), TsunamiHeightKind.under);
  if (s.startsWith('>')) return (s.substring(1), TsunamiHeightKind.over);
  if (s.endsWith('+')) return (s.substring(0, s.length - 1), TsunamiHeightKind.over);
  return (s, TsunamiHeightKind.exact);
}

/// 津波予報区の海岸線（同梱アセット）
class TsunamiAreas {
  TsunamiAreas._(this._lines, this._names);

  /// 区域コード → 言語（ja / en / zh / zh_Hant / ko / vi）→ 名前
  final Map<String, Map<String, String>> _names;

  /// 区域の名前。[localeName] は AppLocalizations.localeName（ja_Hira は日本語名）。
  /// その言語の名前が無ければ英語、それも無ければ日本語
  String? nameOf(String code, String localeName) {
    final n = _names[code];
    if (n == null) return null;
    final key = localeName.startsWith('ja') ? 'ja' : localeName;
    return n[key] ?? n['en'] ?? n['ja'];
  }

  /// 区域コード → 線（[緯度, 経度, 緯度, 経度, …]）の配列
  final Map<String, List<List<double>>> _lines;

  /// 海岸・港湾のカメラを拾う距離
  static const coastRadiusMeters = 3000.0;

  /// それ以外のカメラ（河口・海沿いの道路）を拾う距離
  static const otherRadiusMeters = 1000.0;

  static TsunamiAreas? _cached;

  static Future<TsunamiAreas> load() async =>
      _cached ??= parse(jsonDecode(await rootBundle.loadString('assets/data/tsunami_areas.json'))
          as Map<String, dynamic>);

  static TsunamiAreas parse(Map<String, dynamic> json) {
    final lines = <String, List<List<double>>>{};
    final names = <String, Map<String, String>>{};
    for (final a in (json['areas'] as List? ?? const [])) {
      if (a is! Map) continue;
      final code = '${a['c'] ?? ''}';
      if (code.isEmpty) continue;
      final n = a['n'];
      if (n is Map) {
        names[code] = {
          for (final e in n.entries)
            if (e.value is String) '${e.key}': e.value as String,
        };
      }
      lines[code] = [
        for (final l in (a['l'] as List? ?? const []))
          if (l is List && l.length >= 4) [for (final v in l) (v as num).toDouble()],
      ];
    }
    return TsunamiAreas._(lines, names);
  }

  bool has(String code) => _lines[code]?.isNotEmpty ?? false;

  /// カメラから区域の海岸線までの距離（m）。[within] より遠いと分かった線は飛ばす。無ければ null
  double? distanceTo(String code, double lat, double lng, {double within = coastRadiusMeters}) {
    final lines = _lines[code];
    if (lines == null) return null;
    // 緯度 1 度 ≒ 110.6km、経度 1 度 ≒ 111.3km × cos(緯度)
    const ky = 110574.0;
    final kx = 111320.0 * cos(lat * pi / 180);
    final dLat = within / ky, dLng = within / max(kx, 1);
    double? best;
    for (final l in lines) {
      for (var i = 0; i + 3 < l.length; i += 2) {
        final aLat = l[i], aLng = l[i + 1], bLat = l[i + 2], bLng = l[i + 3];
        if ((aLat < lat - dLat && bLat < lat - dLat) ||
            (aLat > lat + dLat && bLat > lat + dLat) ||
            (aLng < lng - dLng && bLng < lng - dLng) ||
            (aLng > lng + dLng && bLng > lng + dLng)) {
          continue;
        }
        final ax = (aLng - lng) * kx, ay = (aLat - lat) * ky;
        final bx = (bLng - lng) * kx, by = (bLat - lat) * ky;
        final dx = bx - ax, dy = by - ay;
        final len2 = dx * dx + dy * dy;
        final t = len2 == 0 ? 0.0 : (-(ax * dx + ay * dy) / len2).clamp(0.0, 1.0);
        final px = ax + t * dx, py = ay + t * dy;
        final d = sqrt(px * px + py * py);
        if (best == null || d < best) best = d;
      }
    }
    return best;
  }

  /// 対象区域ごとの、海岸に近いカメラ（海岸に近い順）。
  /// 2 つの区域の境目にあるカメラは、近いほうの区域にだけ入れる
  Map<String, List<(Camera, double)>> camerasFor(
      Iterable<TsunamiTarget> targets, Iterable<Camera> cameras) {
    final codes = [for (final t in targets) if (has(t.code)) t.code];
    final out = {for (final c in codes) c: <(Camera, double)>[]};
    if (codes.isEmpty) return out;
    for (final cam in cameras) {
      if (!cam.hasLocation || cam.isWorld) continue;
      final limit = (cam.category == 'coast' || cam.category == 'port')
          ? coastRadiusMeters
          : otherRadiusMeters;
      String? bestCode;
      double? best;
      for (final code in codes) {
        final d = distanceTo(code, cam.lat!, cam.lng!, within: limit);
        if (d != null && d <= limit && (best == null || d < best)) {
          best = d;
          bestCode = code;
        }
      }
      if (bestCode != null) out[bestCode]!.add((cam, best!));
    }
    for (final l in out.values) {
      l.sort((a, b) => a.$2.compareTo(b.$2));
    }
    return out;
  }
}
