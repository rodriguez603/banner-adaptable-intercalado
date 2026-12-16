import 'package:banner_adaptable_anclado/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('El espacio del anuncio se desplaza junto con la lista', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 440));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const BannerDemoApp());

    final banner = find.text('Anuncio de prueba');
    final before = find.text('Aplicaciones móviles');
    final after = find.text('Sincronización');
    final bannerY = tester.getTopLeft(banner).dy;
    final afterY = tester.getTopLeft(after).dy;

    expect(bannerY, greaterThan(tester.getTopLeft(before).dy));
    expect(bannerY, lessThan(afterY));

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -160),
    );
    await tester.pumpAndSettle();

    final distance = bannerY - tester.getTopLeft(banner).dy;
    expect(distance, greaterThan(0));
    expect(afterY - tester.getTopLeft(after).dy, closeTo(distance, 0.01));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
