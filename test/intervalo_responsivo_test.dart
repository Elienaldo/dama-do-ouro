import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';

void main() {
  for (final tela in ['periodo', 'saida']) {
    for (final largura in [320.0, 730.0]) {
      testWidgets('$tela: datas inteiras e layout adaptado em $largura px', (
        tester,
      ) async {
        await bomba(tester, size: Size(largura, 900));
        await tester.tap(
          find.byKey(Key(tela == 'periodo' ? 'tab-Lucro' : 'tab-Movimentação')),
        );
        await tester.pumpAndSettle();
        final de = find.byKey(Key('$tela-de'));
        final ate = find.byKey(Key('$tela-ate'));
        for (final campo in [de, ate]) {
          final field = tester.widget<TextField>(campo);
          final editableFinder = find.descendant(
            of: campo,
            matching: find.byType(EditableText),
          );
          final render = tester
              .state<EditableTextState>(editableFinder)
              .renderEditable;
          final context = tester.element(campo);
          final painter = TextPainter(
            text: TextSpan(text: field.controller!.text, style: field.style),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          expect(
            render.size.width,
            greaterThanOrEqualTo(painter.width),
            reason: 'A data ${field.controller!.text} deve caber no campo.',
          );
          painter.dispose();
        }
        final posDe = tester.getTopLeft(de);
        final posAte = tester.getTopLeft(ate);
        if (largura == 320) {
          expect(posAte.dy, greaterThan(posDe.dy));
        } else {
          expect(posAte.dy, posDe.dy);
          expect(posAte.dx, greaterThan(posDe.dx));
        }
      });
    }
  }
}
