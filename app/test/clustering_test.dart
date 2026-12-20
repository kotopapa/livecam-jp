import 'package:flutter_test/flutter_test.dart';

import 'package:livecam_jp/models/camera.dart';
import 'package:livecam_jp/util/clustering.dart';

Camera cam(String id, double lat, double lng) => Camera(
      id: id,
      name: id,
      category: 'river',
      prefecture: '13',
      feed: const Feed(type: FeedType.stillImage, url: 'https://example.jp/x.jpg'),
      operator: 'x',
      attribution: 'x',
      lat: lat,
      lng: lng,
      coordAccuracy: CoordAccuracy.exact,
    );

void main() {
  test('低ズームでは近接カメラがクラスタにまとまり件数が保存される', () {
    final cams = [
      cam('a', 35.60, 139.60),
      cam('b', 35.61, 139.61),
      cam('c', 35.605, 139.605),
      cam('d', 43.0, 141.35), // 札幌（別クラスタ or 単独）
    ];
    final items = clusterCameras(cams, 5);
    final total = items.fold<int>(0, (sum, i) => sum + i.count);
    expect(total, 4, reason: 'クラスタリングで台数が失われない');
    expect(items.any((i) => i.isCluster && i.count == 3), isTrue,
        reason: '東京の3台は1クラスタになる');
  });

  test('高ズームでは全て個別ピンになる', () {
    final cams = [cam('a', 35.60, 139.60), cam('b', 35.6001, 139.6001)];
    final items = clusterCameras(cams, 14);
    expect(items.length, 2);
    expect(items.every((i) => !i.isCluster), isTrue);
  });

  test('座標のないカメラは対象外', () {
    final noLoc = Camera(
      id: 'x', name: 'x', category: 'road', prefecture: '11',
      feed: const Feed(type: FeedType.stillImage, url: 'u'),
      operator: 'x', attribution: 'x',
    );
    expect(clusterCameras([noLoc], 5), isEmpty);
  });

  test('クラスタ中心は所属カメラの重心になる', () {
    final items = clusterCameras([cam('a', 35.0, 139.0), cam('b', 35.01, 139.01)], 6);
    final c = items.single;
    expect(c.latitude, closeTo(35.005, 1e-9));
    expect(c.longitude, closeTo(139.005, 1e-9));
  });

  group('finestItemsWithin', () {
    // 0.5度四方の範囲に、0.01度刻みで n 台を並べる
    List<Camera> grid(int n) => [
          for (var i = 0; i < n; i++)
            cam('c$i', 35.0 + (i ~/ 40) * 0.01, 139.0 + (i % 40) * 0.01)
        ];

    test('上限以内なら低ズームでも全部を個別に出す', () {
      final items = finestItemsWithin(grid(100), 10,
          south: 34.9, north: 35.4, west: 138.9, east: 139.5, max: 120)!;
      expect(items.length, 100);
      expect(items.every((i) => !i.isCluster), isTrue);
    });

    test('上限を超えたら細かい束にして、台数は失わない', () {
      final cams = grid(400);
      final items = finestItemsWithin(cams, 10,
          south: 34.9, north: 35.4, west: 138.9, east: 139.5, max: 120)!;
      expect(items.length, lessThanOrEqualTo(120));
      expect(items.fold<int>(0, (s, i) => s + i.count), 400);
      // 従来の束より細かい
      expect(items.length, greaterThan(clusterCameras(cams, 10).length));
    });

    test('どの細かさでも収まらなければ null', () {
      expect(
          finestItemsWithin(grid(400), 10,
              south: 34.9, north: 35.4, west: 138.9, east: 139.5, max: 3),
          isNull);
    });

    test('範囲から離れたカメラは含めない', () {
      final items = finestItemsWithin([cam('a', 35.1, 139.1), cam('far', 43.0, 141.3)], 10,
          south: 34.9, north: 35.4, west: 138.9, east: 139.5, max: 120)!;
      expect(items.map((i) => i.camera!.id), ['a']);
    });
  });
}
