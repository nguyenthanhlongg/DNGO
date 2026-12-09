import 'dart:convert';

import 'package:dngo/core/widgets/buyer_catalog_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final landscape = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAwAAAAECAIAAAA1REndAAAAGklEQVR4nGPgl8uDoK+v'
    '76Ah3R4tCGKgryIA97VTiTSDUQgAAAAASUVORK5CYII=',
  );

  testWidgets('Shows the full photo in a narrow frame and in the viewer', (
    tester,
  ) async {
    const originalSize = Size(12, 4);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 75,
            height: 104,
            child: CatalogPhoto.memory(
              landscape,
              placeholder: Icons.restaurant_outlined,
              canExpand: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final tile = find.byType(Image);
    final fit = tester.widget<Image>(tile).fit;
    expect(fit, BoxFit.contain);
    expect(
      applyBoxFit(fit!, originalSize, tester.getSize(tile)).source,
      originalSize,
    );

    await tester.tap(find.byTooltip('Xem ảnh toàn màn hình'));
    await tester.pumpAndSettle();
    final viewer = find.byType(InteractiveViewer);
    final enlarged = find.descendant(of: viewer, matching: find.byType(Image));
    expect(tester.widget<Image>(enlarged).fit, BoxFit.contain);
    expect(tester.widget<InteractiveViewer>(viewer).maxScale, greaterThan(1));

    await tester.tap(find.byTooltip('Đóng ảnh'));
    await tester.pumpAndSettle();
    expect(viewer, findsNothing);
  });
}
