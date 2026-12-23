import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/dinheiro.dart';
import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';
import 'support/livro.dart';

void main() {
  testWidgets('critério 49: o Lucro mostra as duas visões e a repartição', (tester) async {
    await bomba(tester, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    expect(find.text('Lucro por período'), findsOneWidget);
    expect(find.text('Fluxo de caixa'), findsOneWidget);
    expect(find.text('Lucro real por venda'), findsOneWidget);
    expect(find.text('Distribuição do lucro'), findsOneWidget);
    final caixa = tester.getTopLeft(find.text('Fluxo de caixa'));
    final real = tester.getTopLeft(find.text('Lucro real por venda'));
    final dist = tester.getTopLeft(find.text('Distribuição do lucro'));
    expect(real.dy, greaterThan(caixa.dy));
    expect(dist.dy, greaterThan(real.dy));
  });

  testWidgets('critério 41 no Lucro: quinzenas de 20 dez 2026', (tester) async {
    await bomba(tester, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    await tester.tap(find.text('1ª quinzena'));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('periodo-de'))).controller!.text, '2026-12-01');
    expect(tester.widget<TextField>(find.byKey(const Key('periodo-ate'))).controller!.text, '2026-12-15');
  });

  testWidgets('critério 50: caixa 1.000,00 e compra 200 peças a 3,00 vale 600,00', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(vendaDe(id: 'v', bruto: 300000, liquido: 300000, vendaUnitario: 300000, quantidade: 1));
    await loja.salvar(compraDe(id: 'c', unitario: 300, dourado: 200, prateado: 0));
    await loja.salvar(
      Lancamento.custo(
        id: 'k',
        data: const DataCivil(2026, 12, 20),
        tipoDespesaId: 'frete',
        valorCentavos: 40000,
      ),
    );
    await loja.salvar(vendaDe(id: 'vx', bruto: 5000, liquido: 5000, cancelada: true, motivo: 'saiu'));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('total-vendas'))).data, 'R\$ 3.000,00');
    expect(tester.widget<Text>(find.byKey(const Key('total-compras'))).data, '$menosConta R\$ 600,00');
    expect(tester.widget<Text>(find.byKey(const Key('total-caixa'))).data, 'R\$ 2.000,00');
  });

  testWidgets('critério 50 exemplo do plano: líquidas 3000, compras 1600, custos 400, caixa 1000', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(vendaDe(id: 'v', bruto: 300000, liquido: 300000, vendaUnitario: 300000));
    await loja.salvar(compraDe(id: 'c', unitario: 160000, dourado: 1, prateado: 0));
    await loja.salvar(
      Lancamento.custo(
        id: 'k',
        data: const DataCivil(2026, 12, 20),
        tipoDespesaId: 'frete',
        valorCentavos: 40000,
      ),
    );
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('total-vendas'))).data, 'R\$ 3.000,00');
    expect(tester.widget<Text>(find.byKey(const Key('total-compras'))).data, '$menosConta R\$ 1.600,00');
    expect(tester.widget<Text>(find.byKey(const Key('total-despesas'))).data, '$menosConta R\$ 400,00');
    expect(tester.widget<Text>(find.byKey(const Key('total-caixa'))).data, 'R\$ 1.000,00');
  });

  testWidgets('critério 51: lucro real 1.800,00 com a frase da repartição', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(
      vendaDe(
        id: 'v',
        bruto: 300000,
        liquido: 300000,
        itens: const [
          ItemVenda(
            categoriaId: 'brincos',
            valorCompraUnitarioCentavos: 80000,
            acabamento: 'dourado',
            quantidade: 1,
            valorVendaUnitarioCentavos: 300000,
          ),
        ],
      ),
    );
    await loja.salvar(
      Lancamento.custo(
        id: 'k',
        data: const DataCivil(2026, 12, 20),
        tipoDespesaId: 'frete',
        valorCentavos: 40000,
      ),
    );
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('lucro-custo-pecas'))).data, '$menosConta R\$ 800,00');
    expect(tester.widget<Text>(find.byKey(const Key('lucro-custos'))).data, '$menosConta R\$ 400,00');
    expect(tester.widget<Text>(find.byKey(const Key('total-lucro'))).data, 'R\$ 1.800,00');
    expect(
      find.text(
        'Investir, reservar e tirar usam o lucro real. Esse número não é o dinheiro que sobrou depois de pagar o lote.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('critério 52: 50, 30 e 20 de R\$ 100,00 de lucro real', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(vendaDe(id: 'cem', bruto: 10000, liquido: 10000, compraUnitario: 0, vendaUnitario: 10000));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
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

  testWidgets('critério 52: lucro real zero zera a repartição', (tester) async {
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
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    expect(find.text('Investir R\$ 0,00'), findsOneWidget);
    expect(find.text('Sem lucro disponível para distribuir.'), findsOneWidget);
  });

  testWidgets('critérios 53, 54 e 55: cancelar pede motivo e a venda fica marcada', (tester) async {
    final loja = await lojaComGrupo(dourado: 5, prateado: 0);
    await loja.salvar(vendaDe(id: 'venda', quantidade: 2, compraUnitario: 300, bruto: 1600, liquido: 1600));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    await tester.ensureVisible(find.text('Cancelar'));
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Cancelar venda'), findsOneWidget);
    expect(find.text('Motivo'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirmar-cancelamento')));
    await tester.pump();
    expect(find.text('Informe o motivo do cancelamento.'), findsWidgets);
    expect(loja.vendas.single.cancelada, isFalse);
    await tester.enterText(find.byKey(const Key('motivo-cancelamento')), 'Cliente desistiu');
    await tester.tap(find.byKey(const Key('confirmar-cancelamento')));
    await tester.pumpAndSettle();
    expect(loja.vendas.single.cancelada, isTrue);
    expect(loja.vendas.single.motivoCancelamento, 'Cliente desistiu');
    expect(loja.vendas.single.observacaoCancelamento, '');
    expect(find.textContaining('Cancelada'), findsWidgets);
    expect(find.textContaining('Cliente desistiu'), findsWidgets);
    expect(find.byKey(const Key('corrigir-venda')), findsNothing);
    expect(find.byKey(const Key('cancelar-venda')), findsNothing);
    expect(find.byKey(const Key('apagar-venda')), findsOneWidget);
  });

  testWidgets('critério 57: a lista junta venda, compra e custo com as ações', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(vendaDe(id: 'v'));
    await loja.salvar(compraDe(id: 'c', dourado: 1));
    await loja.salvar(
      Lancamento.custo(
        id: 'k',
        data: const DataCivil(2026, 12, 20),
        tipoDespesaId: 'frete',
        valorCentavos: 100,
      ),
    );
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    expect(find.textContaining('venda'), findsWidgets);
    expect(find.textContaining('compra'), findsWidgets);
    expect(find.textContaining('custo'), findsWidgets);
    expect(find.text('Corrigir'), findsNWidgets(3));
    expect(find.text('Cancelar'), findsOneWidget);
    expect(find.text('Apagar'), findsNWidgets(3));
  });

  testWidgets('critério 58: percentuais que não somam 100 não substituem os gravados', (tester) async {
    final loja = MemoriaLivro(
      jaHouveDescarga: true,
      reparticao: const Reparticao(investir: 50, reservar: 30, retirar: 20),
    );
    await loja.salvar(vendaDe(id: 'cem', bruto: 10000, liquido: 10000, compraUnitario: 0, vendaUnitario: 10000));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('repartir-investir')), '10');
    await tester.enterText(find.byKey(const Key('repartir-reservar')), '10');
    await tester.enterText(find.byKey(const Key('repartir-retirar')), '10');
    await tester.ensureVisible(find.byKey(const Key('gravar-reparticao')));
    await tester.tap(find.byKey(const Key('gravar-reparticao')));
    await tester.pump();
    expect(find.text('Os três percentuais precisam somar 100.'), findsWidgets);
    expect(loja.reparticao!.investir, 50);
  });

  testWidgets('critério 59: os três campos começam vazios', (tester) async {
    await bomba(tester, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('repartir-investir'))).controller!.text, isEmpty);
    expect(find.text('50'), findsNothing);
    expect(find.text('Defina investir, reservar e tirar.'), findsOneWidget);
  });

  testWidgets('critério 60: intervalo vazio mostra caixa e lucro real em zero', (tester) async {
    await bomba(tester, store: MemoriaLivro(jaHouveDescarga: true), agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('total-caixa'))).data, 'R\$ 0,00');
    expect(tester.widget<Text>(find.byKey(const Key('total-lucro'))).data, 'R\$ 0,00');
  });

  testWidgets('critério 27 no Lucro: De posterior a Até avisa', (tester) async {
    await bomba(tester, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('periodo-de')), '2026-12-20');
    await tester.enterText(find.byKey(const Key('periodo-ate')), '2026-12-01');
    await tester.pump();
    expect(find.text('Confira a ordem das datas.'), findsOneWidget);
  });
}
