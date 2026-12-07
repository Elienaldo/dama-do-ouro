import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/dinheiro.dart';
import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/domain/ledger_rules.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';

void main() {
  testWidgets('critério 25: quinzenas e mês de 20 dez 2026', (tester) async {
    await bomba(tester, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Período')));
    await tester.pump();
    await _preset(tester, '1ª quinzena', '2026-12-01', '2026-12-15');
    await _preset(tester, '2ª quinzena', '2026-12-16', '2026-12-31');
    await _preset(tester, 'Mês inteiro', '2026-12-01', '2026-12-31');
  });

  testWidgets('critério 26: fevereiro de 2026 termina no dia 28', (tester) async {
    await bomba(tester, agora: () => DateTime(2026, 2, 10, 12));
    await tester.tap(find.byKey(const Key('tab-Período')));
    await tester.pump();
    await _preset(tester, '2ª quinzena', '2026-02-16', '2026-02-28');
  });

  testWidgets('critério 27: De posterior a Até avisa e não troca o intervalo', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(_venda(const DataCivil(2026, 12, 10), 5000, 'dentro'));
    await loja.salvar(_venda(const DataCivil(2026, 12, 20), 9000, 'fora'));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Período')));
    await tester.pump();
    await tester.tap(find.text('1ª quinzena'));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('periodo-de')), '2026-12-20');
    await tester.enterText(find.byKey(const Key('periodo-ate')), '2026-12-01');
    await tester.pump();
    expect(find.text('Confira a ordem das datas.'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('total-vendas'))).data, reais(5000));
    expect(tester.widget<TextField>(find.byKey(const Key('periodo-de'))).controller!.text, '2026-12-20');
    expect(tester.widget<TextField>(find.byKey(const Key('periodo-ate'))).controller!.text, '2026-12-01');
  });

  testWidgets('critério 28: o intervalo soma o líquido e deixa a venda de fora', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(_venda(const DataCivil(2026, 12, 1), 100000, 'de'));
    await loja.salvar(_venda(const DataCivil(2026, 12, 15), 200000, 'ate'));
    await loja.salvar(_venda(const DataCivil(2026, 11, 30), 700000, 'antes'));
    await loja.salvar(
      Lancamento.custo(
        id: 'custo',
        data: const DataCivil(2026, 12, 10),
        tipoDespesaId: 'frete',
        valorCentavos: 40000,
      ),
    );
    await loja.salvar(
      Lancamento.compra(
        id: 'lote',
        data: const DataCivil(2026, 12, 4),
        linhas: const [
          LinhaCompra(categoriaId: 'brincos', valorCentavos: 160000, dourado: 1, prateado: 0),
        ],
      ),
    );
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Período')));
    await tester.pump();
    await tester.tap(find.text('1ª quinzena'));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('total-vendas'))).data, 'R\$ 3.000,00');
    expect(tester.widget<Text>(find.byKey(const Key('total-despesas'))).data, '$menosConta R\$ 400,00');
    expect(tester.widget<Text>(find.byKey(const Key('total-compras'))).data, '$menosConta R\$ 1.600,00');
    expect(tester.widget<Text>(find.byKey(const Key('total-lucro'))).data, 'R\$ 1.000,00');
  });

  testWidgets('critério 29: lucro zero ou negativo zera a repartição', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(
      Lancamento.custo(
        id: 'custo',
        data: const DataCivil(2026, 12, 20),
        tipoDespesaId: 'frete',
        valorCentavos: 100,
      ),
    );
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Período')));
    await tester.pump();
    expect(find.text('Investir R\$ 0,00'), findsOneWidget);
    expect(find.text('Reservar R\$ 0,00'), findsOneWidget);
    expect(find.text('Retirar R\$ 0,00'), findsOneWidget);
    expect(find.text('Sem lucro disponível para distribuir.'), findsOneWidget);
  });

  testWidgets('critério 30: 50, 30 e 20 de R\$ 100,00', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(_venda(const DataCivil(2026, 12, 20), 10000, 'cem'));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Período')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('repartir-investir')), '50');
    await tester.enterText(find.byKey(const Key('repartir-reservar')), '30');
    await tester.enterText(find.byKey(const Key('repartir-retirar')), '20');
    await tester.ensureVisible(find.byKey(const Key('gravar-reparticao')));
    await tester.tap(find.byKey(const Key('gravar-reparticao')));
    await tester.pump();
    expect(find.text('Investir R\$ 50,00'), findsOneWidget);
    expect(find.text('Reservar R\$ 30,00'), findsOneWidget);
    expect(find.text('Retirar R\$ 20,00'), findsOneWidget);
  });

  testWidgets('critério 31: percentuais que não somam 100 não substituem os gravados', (tester) async {
    final loja = MemoriaLivro(
      jaHouveDescarga: true,
      reparticao: const Reparticao(investir: 50, reservar: 30, retirar: 20),
    );
    await loja.salvar(_venda(const DataCivil(2026, 12, 20), 10000, 'cem'));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Período')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('repartir-investir')), '10');
    await tester.enterText(find.byKey(const Key('repartir-reservar')), '10');
    await tester.enterText(find.byKey(const Key('repartir-retirar')), '10');
    await tester.ensureVisible(find.byKey(const Key('gravar-reparticao')));
    await tester.tap(find.byKey(const Key('gravar-reparticao')));
    await tester.pump();
    expect(find.text('Os três percentuais precisam somar 100.'), findsOneWidget);
    expect(loja.reparticao!.investir, 50);
    expect(loja.reparticao!.reservar, 30);
    expect(loja.reparticao!.retirar, 20);
    expect(find.text('Investir R\$ 50,00'), findsOneWidget);
  });

  testWidgets('critério 32: intervalo vazio mostra os quatro totais em zero', (tester) async {
    await bomba(tester, store: MemoriaLivro(jaHouveDescarga: true), agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Período')));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('total-vendas'))).data, 'R\$ 0,00');
    expect(tester.widget<Text>(find.byKey(const Key('total-despesas'))).data, '$menosConta R\$ 0,00');
    expect(tester.widget<Text>(find.byKey(const Key('total-compras'))).data, '$menosConta R\$ 0,00');
    expect(tester.widget<Text>(find.byKey(const Key('total-lucro'))).data, 'R\$ 0,00');
    expect(find.text('Sem lucro disponível para distribuir.'), findsOneWidget);
  });

  testWidgets('critério 54: sem repartição a tela avisa e não faz get', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Período')));
    await tester.pump();
    expect(find.text('Defina investir, reservar e tirar.'), findsOneWidget);
    expect(find.text('Período'), findsWidgets);
    expect(loja.gets, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('critério 64: os três campos começam vazios, sem 50, 30 ou 20', (tester) async {
    await bomba(tester, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Período')));
    await tester.pump();
    expect(find.text('Investir'), findsOneWidget);
    expect(find.text('Reservar'), findsOneWidget);
    expect(find.text('Retirar'), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('repartir-investir'))).controller!.text, isEmpty);
    expect(tester.widget<TextField>(find.byKey(const Key('repartir-reservar'))).controller!.text, isEmpty);
    expect(tester.widget<TextField>(find.byKey(const Key('repartir-retirar'))).controller!.text, isEmpty);
    expect(find.text('50'), findsNothing);
    expect(find.text('30'), findsNothing);
    expect(find.text('20'), findsNothing);
  });

  test('a regra do período inclui as pontas e exclui o dia anterior', () {
    final intervalo = intervaloDoPreset(const DataCivil(2026, 12, 20), PresetPeriodo.primeira);
    final vendas = [
      _venda(const DataCivil(2026, 11, 30), 1, 'antes'),
      _venda(const DataCivil(2026, 12, 1), 2, 'de'),
      _venda(const DataCivil(2026, 12, 15), 4, 'ate'),
    ];
    final totais = LedgerRules.totaisDoPeriodo(vendas, intervalo);
    expect(totais.vendasLiquidasCentavos, 6);
  });
}

Future<void> _preset(WidgetTester tester, String rotulo, String de, String ate) async {
  await tester.ensureVisible(find.text(rotulo));
  await tester.tap(find.text(rotulo));
  await tester.pump();
  expect(tester.widget<TextField>(find.byKey(const Key('periodo-de'))).controller!.text, de);
  expect(tester.widget<TextField>(find.byKey(const Key('periodo-ate'))).controller!.text, ate);
}

Lancamento _venda(DataCivil data, int liquido, String id) {
  return Lancamento.venda(
    id: id,
    data: data,
    brutoCentavos: liquido,
    descontoCentavos: 0,
    taxaBps: 0,
    taxaCentavos: 0,
    liquidoCentavos: liquido,
    forma: 'Dinheiro',
    itens: const [ItemVenda(categoriaId: 'brincos', acabamento: 'dourado', quantidade: 1)],
  );
}
