// 検索ピルの下のカメラ種類チップ（横スクロール）
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livecam_jp/l10n/gen/app_localizations.dart';
import 'package:livecam_jp/ui/map_bottom_panel.dart';
import 'package:livecam_jp/ui/pin_style.dart';

void main() {
  test('チップの順は全種類を1回ずつ含む', () {
    expect(categoryChipOrder.toSet(), categoryKeys.toSet());
    expect(categoryChipOrder.length, categoryKeys.length);
    expect(categoryChipOrder.take(4), ['river', 'road', 'scenic', 'sky']);
  });

  for (final locale in const [Locale('ja'), Locale('en'), Locale('vi')]) {
    testWidgets('全種類のチップが並び、押すとキーが返る（$locale）', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final tapped = <String>[];
      await tester.pumpWidget(MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MapCategoryChips(selected: const {'sky'}, onTap: tapped.add),
        ),
      ));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('map_cat_chip_river')));
      // 右端の種類は横スクロールで出す
      final last = find.byKey(Key('map_cat_chip_${categoryChipOrder.last}'));
      await tester.dragUntilVisible(last, find.byKey(const Key('map_category_chips')), const Offset(-150, 0));
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();
      await tester.tap(last);
      expect(tapped, ['river', categoryChipOrder.last]);
      expect(tester.takeException(), isNull);
    });
  }
}
