import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';

void main() {
  testWidgets('critério 2: 390 px usa a barra inferior em uma coluna', (tester) async {
    await bomba(tester, size: const Size(390, 844));
    final barra = tester.getRect(find.byKey(const Key('barra')));
    expect(barra.bottom, closeTo(844, 1));
    expect(barra.top, greaterThan(400));
    final pecas = tester.getTopLeft(find.text('Peças da venda'));
    final fechamento = tester.getTopLeft(find.text('Fechamento'));
    expect(fechamento.dy, greaterThan(pecas.dy + 20));
    final decor = tester.widget<DecoratedBox>(find.byKey(const Key('tab-decor-Venda'))).decoration as BoxDecoration;
    expect(decor.color, const Color(0xFFF6EFF4));
    final borda = decor.border! as Border;
    expect(borda.top.width, 3);
    expect(borda.top.color, const Color(0xFF502A41));
  });

  testWidgets('critério 3: 1080 px usa a barra superior em duas colunas', (tester) async {
    await bomba(tester, size: const Size(1080, 800));
    final barra = tester.getRect(find.byKey(const Key('barra')));
    expect(barra.top, closeTo(69, 1));
    expect(barra.bottom, lessThan(200));
    final pecas = tester.getTopLeft(find.text('Peças da venda'));
    final fechamento = tester.getTopLeft(find.text('Fechamento'));
    expect(fechamento.dx, greaterThan(pecas.dx + 40));
    expect((fechamento.dy - pecas.dy).abs(), lessThan(30));
    final decor = tester.widget<DecoratedBox>(find.byKey(const Key('tab-decor-Venda'))).decoration as BoxDecoration;
    final borda = decor.border! as Border;
    expect(borda.bottom.width, 3);
    expect(borda.bottom.color, const Color(0xFF502A41));
  });

  testWidgets('critério 50: a página rola, a barra inferior fica, o + desligado é cinza', (tester) async {
    await bomba(tester, size: const Size(390, 640));
    final mais = tester.widget<Text>(
      find.descendant(of: find.byKey(const Key('mais-brincos-dourado')), matching: find.byType(Text)),
    );
    expect(mais.style!.color, const Color(0xFFC9C3C5));
    final campo = tester.widget<TextField>(find.byKey(const Key('valor-cliente')));
    final foco = campo.decoration!.focusedBorder! as OutlineInputBorder;
    expect(foco.borderSide.width, 3);
    expect(foco.borderSide.color, const Color(0xFFAD8745));
    final antes = tester.getTopLeft(find.text('Nova venda')).dy;
    await tester.drag(find.byKey(const Key('miolo')), const Offset(0, -280));
    await tester.pump();
    expect(tester.getTopLeft(find.text('Nova venda')).dy, lessThan(antes));
    final barra = tester.getRect(find.byKey(const Key('barra')));
    expect(barra.bottom, closeTo(640, 1));
  });
}
