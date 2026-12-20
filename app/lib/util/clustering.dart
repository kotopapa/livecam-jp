import '../models/camera.dart';

/// 地図用の軽量グリッドクラスタリング。
///
/// ズームレベルに応じた格子にカメラを割り当て、同一セルの複数台を
/// 1つのクラスタにまとめる（SPEC 9.2②の件数バッジ）。外部依存なし。
class MapItem {
  const MapItem.single(Camera this.camera)
      : cameras = const [],
        lat = 0,
        lng = 0;
  const MapItem.cluster(this.cameras, this.lat, this.lng) : camera = null;

  final Camera? camera;
  final List<Camera> cameras;
  final double lat;
  final double lng;

  bool get isCluster => camera == null;
  int get count => isCluster ? cameras.length : 1;
  double get latitude => isCluster ? lat : camera!.lat!;
  double get longitude => isCluster ? lng : camera!.lng!;
}

/// [zoom] における1セルの大きさ（度）。約96px相当のセルで区切る。
double cellSizeForZoom(double zoom, {double cellPx = 96.0}) {
  // タイル1枚=256px=360/2^z 度 → 96px セル
  return 360.0 / (1 << zoom.clamp(0, 22).round()) * (cellPx / 256.0);
}

/// カメラ群をズームに応じてクラスタリングする。
/// [maxSingleZoom] 以上のズームではクラスタリングを行わない（全て個別ピン）。
List<MapItem> clusterCameras(List<Camera> cameras, double zoom,
    {double maxSingleZoom = 13, double cellPx = 96.0}) {
  final located = cameras.where((c) => c.hasLocation).toList();
  if (zoom >= maxSingleZoom) {
    return [for (final c in located) MapItem.single(c)];
  }
  return [
    for (final g in clusterPoints(located, zoom, (c) => c.lat!, (c) => c.lng!, cellPx: cellPx))
      g.items.length == 1
          ? MapItem.single(g.items.first)
          : MapItem.cluster(g.items, g.lat, g.lng)
  ];
}

/// 表示範囲に、[max] 個以内でできるだけ細かく出す。範囲付近の台数が [max] 以下なら
/// 全部を個別に、超えるなら束の格子（通常 96px）を 24px から順に粗くして試す。
/// どれも収まらなければ null（呼び出し側が従来の束で出す）。
/// 返すのは範囲の上下左右 5 割の余白までの分。[max] の判定は 2 割の余白で数える
List<MapItem>? finestItemsWithin(List<Camera> cameras, double zoom,
    {required double south,
    required double north,
    required double west,
    required double east,
    required int max}) {
  final latSpan = north - south, lngSpan = east - west;
  bool within(double lat, double lng, double margin) =>
      lat >= south - latSpan * margin &&
      lat <= north + latSpan * margin &&
      lng >= west - lngSpan * margin &&
      lng <= east + lngSpan * margin;
  final near = [
    for (final c in cameras)
      if (c.hasLocation && within(c.lat!, c.lng!, 0.5)) c
  ];
  for (final px in const [0.0, 24.0, 34.0, 48.0, 68.0, 80.0]) {
    final items = px == 0
        ? [for (final c in near) MapItem.single(c)]
        : clusterCameras(near, zoom, cellPx: px);
    var n = 0;
    var fits = true;
    for (final it in items) {
      if (within(it.latitude, it.longitude, 0.2) && ++n > max) {
        fits = false;
        break;
      }
    }
    if (fits) return items;
  }
  return null;
}

/// 任意の点群のグリッドクラスタ（避難場所レイヤー等でも流用する）。
/// 1件だけのセルも [PointCluster] として返す（items.length == 1）
class PointCluster<T> {
  const PointCluster(this.items, this.lat, this.lng);
  final List<T> items;
  final double lat;
  final double lng;
  int get count => items.length;
}

List<PointCluster<T>> clusterPoints<T>(List<T> points, double zoom,
    double Function(T) latOf, double Function(T) lngOf, {double cellPx = 96.0}) {
  final cell = cellSizeForZoom(zoom, cellPx: cellPx);
  final buckets = <(int, int), List<T>>{};
  for (final p in points) {
    final key = ((latOf(p) / cell).floor(), (lngOf(p) / cell).floor());
    (buckets[key] ??= []).add(p);
  }
  return [
    for (final group in buckets.values)
      if (group.length == 1)
        PointCluster(group, latOf(group.first), lngOf(group.first))
      else
        PointCluster(
          group,
          group.map(latOf).reduce((a, b) => a + b) / group.length,
          group.map(lngOf).reduce((a, b) => a + b) / group.length,
        )
  ];
}
