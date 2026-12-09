import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';

void main() {
  testWidgets('calendário atualiza a data da compra', (tester) async {
    await bomba(tester);
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pumpAndSettle();
    final campo = find.byKey(const Key('data-compra'));
    await tester.ensureVisible(campo);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Escolher data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('21').last);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(campo).controller!.text, '2026-12-21');
  });
}
