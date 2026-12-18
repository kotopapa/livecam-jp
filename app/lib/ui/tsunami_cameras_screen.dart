import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../app_state.dart';
import '../data/tsunami_areas.dart';
import '../l10n/l10n.dart';
import '../models/camera.dart';
import 'ad_banner.dart';
import 'camera_thumb.dart';
import 'detail_screen.dart';

/// 津波警報・注意報・予報の対象区域ごとに、その海岸に近いカメラを並べる。
///
/// 災害速報タブの津波の行から開く。以前は震源から 50km 以内のカメラを出していたが、
/// 震源は沖合なので何も出なかった（2026-12-19 利用者報告）。
/// 対象区域は本文（`bosai/tsunami/data/<json>`）から取り、取れなければ一覧の
/// `kind[]` で代える。区域の海岸線と名前は同梱アセット（[TsunamiAreas]）
class TsunamiCamerasScreen extends StatefulWidget {
  const TsunamiCamerasScreen({
    super.key,
    required this.app,
    required this.entry,
    this.areas,
    this.targets,
  });

  final AppState app;

  /// 気象庁 `bosai/tsunami/data/list.json` の 1 報
  final Map<String, dynamic> entry;

  /// テスト用: 同梱アセットの代わりに使う海岸線
  final TsunamiAreas? areas;

  /// テスト用: 本文を取りに行かずに使う対象区域
  final List<TsunamiTarget>? targets;

  @override
  State<TsunamiCamerasScreen> createState() => _TsunamiCamerasScreenState();
}

class _Loaded {
  const _Loaded(this.areas, this.targets, this.cameras);
  final TsunamiAreas areas;
  final List<TsunamiTarget> targets;
  final Map<String, List<(Camera, double)>> cameras;
}

class _TsunamiCamerasScreenState extends State<TsunamiCamerasScreen> {
  late final Future<_Loaded> _future = _load();

  Future<_Loaded> _load() async {
    final areas = widget.areas ?? await TsunamiAreas.load();
    var targets = widget.targets ?? await _fetchTargets();
    if (targets.isEmpty) targets = tsunamiTargetsOfListEntry(widget.entry);
    final cams = areas.camerasFor(targets, widget.app.repository.displayableCameras());
    return _Loaded(areas, targets, cams);
  }

  /// 本文から対象区域（予想される高さ付き）を取る。失敗したら空
  Future<List<TsunamiTarget>> _fetchTargets() async {
    final name = widget.entry['json'] as String? ?? '';
    if (name.isEmpty) return const [];
    try {
      final r = await http
          .get(Uri.parse('https://www.jma.go.jp/bosai/tsunami/data/$name'))
          .timeout(const Duration(seconds: 10));
      if (r.statusCode != 200) return const [];
      return tsunamiTargetsOf(jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);
    } catch (_) {
      return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tsunamiCamerasTitle, overflow: TextOverflow.ellipsis)),
      bottomNavigationBar: AdFooter(app: widget.app),
      body: FutureBuilder<_Loaded>(
        future: _future,
        builder: (context, snap) {
          final data = snap.data;
          if (data == null) {
            return snap.hasError
                ? Center(child: Text(l10n.tsunamiNoTargets))
                : const Center(child: CircularProgressIndicator());
          }
          if (data.targets.isEmpty) return Center(child: Text(l10n.tsunamiNoTargets));
          return _list(context, data);
        },
      ),
    );
  }

  Widget _list(BuildContext context, _Loaded data) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final rows = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Text(
          '${_headline()}\n${l10n.tsunamiCamerasNote}',
          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant, height: 1.5),
        ),
      ),
    ];
    for (final t in data.targets) {
      final cams = data.cameras[t.code] ?? const <(Camera, double)>[];
      rows.add(_header(context, data.areas, t));
      if (cams.isEmpty) {
        rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Text(l10n.tsunamiAreaNoCameras,
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
        ));
        continue;
      }
      for (final (camera, dist) in cams) {
        rows.add(_cameraTile(context, camera, dist));
        rows.add(const Divider(height: 1));
      }
    }
    return ListView(children: rows);
  }

  /// 「【津波予報】北海道東方沖」（一覧の行と同じ見出し）
  String _headline() {
    final e = widget.entry;
    final ja = context.l10n.localeName.startsWith('ja');
    final ttl = (ja ? e['ttl'] : e['en_ttl'] ?? e['ttl']) as String? ?? context.l10n.bosaiTsunamiInfo;
    final anm = (ja ? e['anm'] : e['en_anm'] ?? e['anm']) as String? ?? '';
    return '【$ttl】$anm';
  }

  Widget _header(BuildContext context, TsunamiAreas areas, TsunamiTarget t) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final name = areas.nameOf(t.code, l10n.localeName) ?? (t.name.isNotEmpty ? t.name : t.code);
    final height = tsunamiHeightLabel(l10n, t);
    return Container(
      key: Key('tsunami_area_${t.code}'),
      color: scheme.surfaceContainerHighest,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                    color: tsunamiKindColor(t.rank), borderRadius: BorderRadius.circular(4)),
                child: Text(tsunamiKindLabel(l10n, t),
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        // 注意報の黄色だけ黒文字（白では読めない）
                        color: t.rank == 2 ? Colors.black : Colors.white)),
              ),
              if (height != null)
                Text(l10n.tsunamiExpectedHeight(height), style: const TextStyle(fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cameraTile(BuildContext context, Camera camera, double dist) {
    final l10n = context.l10n;
    final app = widget.app;
    final url = app.thumbUrlFor(camera);
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          width: 72,
          height: 48,
          child: url != null
              ? CameraThumb(url: url)
              : Container(
                  color: scheme.surfaceContainerHighest,
                  child: Icon(Icons.videocam, size: 20, color: scheme.onSurfaceVariant)),
        ),
      ),
      title: Text(camera.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        [
          if (camera.isVideo) 'LIVE',
          l10n.tsunamiFromCoast((dist / 1000).toStringAsFixed(1)),
          camera.operator,
        ].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12),
      ),
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => DetailScreen(camera: camera, app: app))),
    );
  }
}

/// 種別の色（気象庁の津波の地図の配色。大津波警報＝紫・津波警報＝赤・津波注意報＝黄・津波予報＝水色）
Color tsunamiKindColor(int rank) => switch (rank) {
      4 => const Color(0xFFC800FF),
      3 => const Color(0xFFFF2800),
      2 => const Color(0xFFFAF500),
      _ => const Color(0xFF1E6FD9),
    };

/// 種別の表示名。知らない種別は気象庁の文言のまま出す
String tsunamiKindLabel(AppLocalizations l10n, TsunamiTarget t) => switch (t.rank) {
      4 => l10n.tsunamiKindMajor,
      3 => l10n.tsunamiKindWarning,
      2 => l10n.tsunamiKindAdvisory,
      1 => l10n.tsunamiKindForecast,
      _ => t.kindName,
    };

/// 予想される高さの表示（「3m」「0.2m未満」「10m超」「巨大」）。値が無ければ null
String? tsunamiHeightLabel(AppLocalizations l10n, TsunamiTarget t) {
  final cond = t.heightCondition ?? '';
  if (cond.contains('巨大')) return l10n.tsunamiHeightHuge;
  if (cond.contains('高い')) return l10n.tsunamiHeightHigh;
  final h = parseTsunamiHeight(t.maxHeight);
  if (h == null) return null;
  return switch (h.$2) {
    TsunamiHeightKind.under => l10n.tsunamiHeightUnder(h.$1),
    TsunamiHeightKind.over => l10n.tsunamiHeightOver(h.$1),
    TsunamiHeightKind.exact => l10n.tsunamiHeightM(h.$1),
  };
}
