import 'package:dama_do_ouro/ui/venda_tela.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> abrirTotal(
    WidgetTester tester, {
    required double largura,
    required double escala,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(escala)),
          child: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                key: const Key('area-total'),
                width: largura,
                child: const TotalLiquidoVenda(valor: 'R\$ 4.832,00'),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  }

  testWidgets('total permanece visível em tela estreita com texto ampliado', (
    tester,
  ) async {
    await abrirTotal(tester, largura: 254, escala: 2);
    final area = tester.getRect(find.byKey(const Key('area-total')));
    final rotulo = tester.getRect(find.text('Você recebe'));
    final valor = tester.getRect(find.text('R\$ 4.832,00'));
    expect(valor.left, greaterThanOrEqualTo(area.left));
    expect(valor.right, lessThanOrEqualTo(area.right));
    expect(valor.top, greaterThanOrEqualTo(rotulo.bottom));
  });

  testWidgets('total e rótulo ficam na mesma linha quando há espaço', (
    tester,
  ) async {
    await abrirTotal(tester, largura: 700, escala: 1);
    final rotulo = tester.getRect(find.text('Você recebe'));
    final valor = tester.getRect(find.text('R\$ 4.832,00'));
    expect(valor.left, greaterThanOrEqualTo(rotulo.right));
    expect((valor.center.dy - rotulo.center.dy).abs(), lessThan(1));
  });
}
