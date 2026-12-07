import 'package:dama_do_ouro/domain/catalogo.dart';
import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/domain/ledger_rules.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';

void main() {
  testWidgets('critério 33: Brincos abre e os outros tipos ficam fechados', (tester) async {
    await _abrirSaida(tester, MemoriaLivro(jaHouveDescarga: true));
    expect(find.text('Dour.'), findsOneWidget);
    expect(find.text('Prat.'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Vendas'), findsOneWidget);
    expect(find.text('Compras'), findsOneWidget);
    expect(find.text('Saldo final'), findsOneWidget);
    expect(find.text('Saldo hoje'), findsOneWidget);
    expect(find.byKey(const Key('saldo-final-brincos-dourado')), findsOneWidget);
    expect(find.byKey(const Key('saldo-final-braceletes-dourado')), findsNothing);
    expect(find.byKey(const Key('saldo-final-correntes-dourado')), findsNothing);
    expect(find.byKey(const Key('saldo-final-aneis-dourado')), findsNothing);
  });

  testWidgets('critério 34: saldo final até a data e saldo hoje, com o total acima', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(_compra(const DataCivil(2026, 12, 4), 12, 0, 0, 'c'));
    await loja.salvar(_venda(const DataCivil(2026, 12, 10), 10, 'v10'));
    await loja.salvar(_venda(const DataCivil(2026, 12, 20), 1, 'v1'));
    await _abrirSaida(tester, loja);
    await tester.enterText(find.byKey(const Key('saida-de')), '2026-12-01');
    await tester.enterText(find.byKey(const Key('saida-ate')), '2026-12-15');
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('saldo-final-brincos-dourado'))).data, '2');
    expect(tester.widget<Text>(find.byKey(const Key('saldo-hoje-brincos-dourado'))).data, '1');
    final total = tester.getTopLeft(find.text('10 vendidas · 12 compradas'));
    final saldo = tester.getTopLeft(find.text('Saldo final'));
    expect(total.dy, lessThan(saldo.dy));
  });

  testWidgets('critério 35: pouca saída só abaixo de 20 por cento', (tester) async {
    final pouca = MemoriaLivro(jaHouveDescarga: true);
    await pouca.salvar(_compra(const DataCivil(2026, 12, 20), 10, 0, 0, 'c'));
    await pouca.salvar(_venda(const DataCivil(2026, 12, 20), 1, 'v'));
    await _abrirSaida(tester, pouca, agora: () => DateTime(2026, 12, 20, 12));
    expect(find.text('Pouca saída no intervalo.'), findsOneWidget);

    final bastante = MemoriaLivro(jaHouveDescarga: true);
    await bastante.salvar(_compra(const DataCivil(2026, 12, 20), 10, 0, 0, 'c'));
    await bastante.salvar(_venda(const DataCivil(2026, 12, 20), 2, 'v'));
    await _abrirSaida(tester, bastante, agora: () => DateTime(2026, 12, 20, 12));
    expect(find.text('Pouca saída no intervalo.'), findsNothing);
  });

  testWidgets('critério 36: o valor da compra aparece uma vez e não há rendimento', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(_compra(const DataCivil(2026, 12, 20), 4, 2, 40000, 'c'));
    await _abrirSaida(tester, loja);
    expect(find.text('Valor das compras R\$ 400,00'), findsOneWidget);
    expect(find.textContaining('rendeu'), findsNothing);
    expect(find.textContaining('Dourado R\$'), findsNothing);
    expect(find.textContaining('Prateado R\$'), findsNothing);
  });

  test('critério 35 na regra: 1 em 10 avisa e 2 em 10 não', () {
    final pouca = LedgerRules.movimento(
      lancamentos: [
        _compra(const DataCivil(2026, 12, 20), 10, 0, 0, 'c'),
        _venda(const DataCivil(2026, 12, 20), 1, 'v'),
      ],
      categoriaId: 'brincos',
      intervalo: const Intervalo(DataCivil(2026, 12, 16), DataCivil(2026, 12, 31)),
      hoje: const DataCivil(2026, 12, 20),
    );
    expect(pouca.poucaSaida, isTrue);
    final bastante = LedgerRules.movimento(
      lancamentos: [
        _compra(const DataCivil(2026, 12, 20), 10, 0, 0, 'c'),
        _venda(const DataCivil(2026, 12, 20), 2, 'v'),
      ],
      categoriaId: 'brincos',
      intervalo: const Intervalo(DataCivil(2026, 12, 16), DataCivil(2026, 12, 31)),
      hoje: const DataCivil(2026, 12, 20),
    );
    expect(bastante.poucaSaida, isFalse);
  });

  testWidgets('critério 62: editar lista renomeia e acrescenta, sem apagar o que já tem lançamento', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(_compra(const DataCivil(2026, 12, 20), 1, 0, 100, 'c'));
    await _abrirSaida(tester, loja);
    await tester.ensureVisible(find.text('Editar lista'));
    await tester.tap(find.text('Editar lista'));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('nome-brincos')), 'Argolas');
    await tester.pump();
    expect(loja.catalogo.categorias.first.nome, 'Argolas');
    expect(loja.catalogo.categorias.first.id, 'brincos');
    expect(find.byKey(const Key('apagar-brincos')), findsNothing);
    await tester.enterText(find.byKey(const Key('nova-categoria')), 'Pulseiras');
    await tester.tap(find.text('Acrescentar'));
    await tester.pump();
    expect(loja.catalogo.categorias.map((categoria) => categoria.nome), contains('Pulseiras'));
    final nova = loja.catalogo.categorias.last;
    expect(find.byKey(Key('apagar-${nova.id}')), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab-Custo')));
    await tester.pump();
    await tester.ensureVisible(find.text('Editar lista'));
    await tester.tap(find.text('Editar lista'));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('nome-tipo-frete')), 'Carreto');
    await tester.pump();
    expect(loja.catalogo.tipos.first.nome, 'Carreto');
    expect(loja.catalogo.tipos.first.id, 'frete');
    await tester.enterText(find.byKey(const Key('novo-tipo')), 'Feira extra');
    await tester.ensureVisible(find.text('Acrescentar'));
    await tester.tap(find.text('Acrescentar'));
    await tester.pump();
    expect(loja.catalogo.tipos.map((tipo) => tipo.nome), contains('Feira extra'));
    await loja.salvar(
      Lancamento.custo(
        id: 'gasto',
        data: const DataCivil(2026, 12, 20),
        tipoDespesaId: 'frete',
        valorCentavos: 100,
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('apagar-tipo-frete')), findsNothing);
  });
}

Future<void> _abrirSaida(
  WidgetTester tester,
  MemoriaLivro loja, {
  DateTime Function()? agora,
}) async {
  await bomba(tester, store: loja, agora: agora ?? () => DateTime(2026, 12, 20, 12));
  await tester.tap(find.byKey(const Key('tab-Saída')));
  await tester.pump();
}

Lancamento _compra(DataCivil data, int dourado, int prateado, int valor, String id) {
  return Lancamento.compra(
    id: id,
    data: data,
    linhas: [
      LinhaCompra(categoriaId: 'brincos', valorCentavos: valor, dourado: dourado, prateado: prateado),
    ],
  );
}

Lancamento _venda(DataCivil data, int quantidade, String id) {
  return Lancamento.venda(
    id: id,
    data: data,
    brutoCentavos: 1000,
    descontoCentavos: 0,
    taxaBps: 0,
    taxaCentavos: 0,
    liquidoCentavos: 1000,
    forma: 'Dinheiro',
    itens: [
      ItemVenda(categoriaId: 'brincos', acabamento: 'dourado', quantidade: quantidade),
    ],
  );
}
