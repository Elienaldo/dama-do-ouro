import 'dart:async';
import 'dart:io';

import 'package:dama_do_ouro/domain/catalogo.dart';
import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/dinheiro.dart';
import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/domain/ledger_rules.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';

void main() {
  test('critério 8: + e − andam de 1 e não atravessam o estoque', () {
    final sobe = LedgerRules.passo(estoque: 3, quantidade: 1, delta: 1, houveDescarga: true);
    expect(sobe.quantidade, 2);
    final desce = LedgerRules.passo(estoque: 3, quantidade: 1, delta: -1, houveDescarga: true);
    expect(desce.quantidade, 0);
    final chao = LedgerRules.passo(estoque: 3, quantidade: 0, delta: -1, houveDescarga: true);
    expect(chao.quantidade, 0);
    final teto = LedgerRules.passo(estoque: 3, quantidade: 3, delta: 1, houveDescarga: true);
    expect(teto.quantidade, 3);
  });

  testWidgets('critério 8: o toque mexe só naquele acabamento', (tester) async {
    final loja = await _lojaComBrincos(dourado: 3, prateado: 2);
    await bomba(tester, store: loja);
    await tester.ensureVisible(find.byKey(const Key('mais-brincos-dourado')));
    await tester.tap(find.byKey(const Key('mais-brincos-dourado')));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('qtd-brincos-dourado'))).data, '1');
    expect(tester.widget<Text>(find.byKey(const Key('qtd-brincos-prateado'))).data, '0');
    expect(tester.widget<Text>(find.byKey(const Key('qtd-braceletes-dourado'))).data, '0');
    await tester.tap(find.byKey(const Key('menos-brincos-dourado')));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('qtd-brincos-dourado'))).data, '0');
  });

  testWidgets('critério 9: estoque 0 mantém 0, desliga o + e avisa', (tester) async {
    await bomba(tester, store: MemoriaLivro(jaHouveDescarga: true));
    await tester.ensureVisible(find.byKey(const Key('mais-brincos-dourado')));
    await tester.tap(find.byKey(const Key('mais-brincos-dourado')));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('qtd-brincos-dourado'))).data, '0');
    final mais = tester.widget<Text>(
      find.descendant(of: find.byKey(const Key('mais-brincos-dourado')), matching: find.byType(Text)),
    );
    expect(mais.style!.color, const Color(0xFFC9C3C5));
    expect(find.text('Estoque zerado'), findsWidgets);
  });

  testWidgets('critério 10: no último brinco o + avisa e fica em 1', (tester) async {
    final loja = await _lojaComBrincos(dourado: 1, prateado: 0);
    await bomba(tester, store: loja);
    await tester.ensureVisible(find.byKey(const Key('mais-brincos-dourado')));
    await tester.tap(find.byKey(const Key('mais-brincos-dourado')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('mais-brincos-dourado')));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('qtd-brincos-dourado'))).data, '1');
    expect(find.text('Só tem 1 em estoque. Dá para vender até 1.'), findsOneWidget);
  });

  testWidgets('critério 11: o teto de um acabamento não trava o outro', (tester) async {
    final loja = await _lojaComBrincos(dourado: 1, prateado: 2);
    await bomba(tester, store: loja);
    await tester.ensureVisible(find.byKey(const Key('mais-brincos-dourado')));
    await tester.tap(find.byKey(const Key('mais-brincos-dourado')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('mais-brincos-prateado')));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('qtd-brincos-dourado'))).data, '1');
    expect(tester.widget<Text>(find.byKey(const Key('qtd-brincos-prateado'))).data, '1');
  });

  test('critério 12: 90, 90,00 e 90.00 são 9000 centavos', () {
    expect(centavosDeTexto('90,00'), 9000);
    expect(centavosDeTexto('90'), 9000);
    expect(centavosDeTexto('90.00'), 9000);
  });

  testWidgets('critério 12: o valor livre mostra R\$ 90,00 sem setas', (tester) async {
    await bomba(tester);
    await tester.enterText(find.byKey(const Key('valor-cliente')), '90,00');
    await tester.pump();
    expect(find.text('R\$ 90,00'), findsWidgets);
    expect(
      find.descendant(of: find.byKey(const Key('valor-cliente')), matching: find.text('+')),
      findsNothing,
    );
    expect(
      find.descendant(of: find.byKey(const Key('valor-cliente')), matching: find.text(menosConta)),
      findsNothing,
    );
  });

  test('critério 13: a tabela da maquininha e a recusa de outra forma', () {
    expect(formasPagamento.map((forma) => forma.nome).toList(), [
      'Dinheiro',
      'Pix',
      'Débito',
      'Crédito à vista',
      'Crédito 2x',
      'Crédito 3x',
      'Crédito 4x',
    ]);
    expect(formasPagamento.map((forma) => forma.taxaBps).toList(), [0, 49, 143, 336, 738, 897, 963]);
    expect(formaPorNome('Crédito 5x'), isNull);
    final recusa = LedgerRules.contaVenda(
      brutoCentavos: 10000,
      descontoCentavos: 0,
      taxaBps: 0,
      pecas: 1,
      forma: 'Crédito 5x',
    );
    expect(recusa.podeGravar, isFalse);
  });

  testWidgets('critério 13: escolher a forma preenche a taxa e não oferece outra', (tester) async {
    await bomba(tester);
    final menu = tester.widget<DropdownButton<String>>(find.byKey(const Key('forma')));
    expect(menu.items!.map((item) => item.value).toList(), formasPagamento.map((forma) => forma.nome).toList());
    await _escolherForma(tester, 'Pix');
    expect(tester.widget<TextField>(find.byKey(const Key('taxa-aplicada'))).controller!.text, '0,49');
  });

  test('critérios 14, 15, 16, 48 e 49: a taxa incide no bruto, half up', () {
    final vista = LedgerRules.contaVenda(
      brutoCentavos: 10000,
      descontoCentavos: 0,
      taxaBps: 336,
      pecas: 1,
      forma: 'Crédito à vista',
    );
    expect(vista.taxaCentavos, 336);
    expect(vista.liquidoCentavos, 9664);
    final comDesconto = LedgerRules.contaVenda(
      brutoCentavos: 10000,
      descontoCentavos: 1000,
      taxaBps: 336,
      pecas: 1,
      forma: 'Crédito à vista',
    );
    expect(comDesconto.taxaCentavos, 336);
    expect(comDesconto.liquidoCentavos, 8664);
    final pix = LedgerRules.contaVenda(
      brutoCentavos: 1000,
      descontoCentavos: 0,
      taxaBps: 49,
      pecas: 1,
      forma: 'Pix',
    );
    expect(pix.taxaCentavos, 5);
    final oitenta = LedgerRules.contaVenda(
      brutoCentavos: 8000,
      descontoCentavos: 1000,
      taxaBps: 336,
      pecas: 1,
      forma: 'Crédito à vista',
    );
    expect(oitenta.descontoCentavos, 1000);
    expect(oitenta.taxaCentavos, 269);
    expect(oitenta.liquidoCentavos, 6731);
    final semTaxa = LedgerRules.contaVenda(
      brutoCentavos: 10000,
      descontoCentavos: 0,
      taxaBps: 0,
      pecas: 1,
      forma: 'Crédito à vista',
    );
    expect(semTaxa.liquidoCentavos, 10000);
  });

  testWidgets('critérios 14 e 15: a tela mostra taxa e líquido', (tester) async {
    final loja = await _lojaComBrincos(dourado: 2, prateado: 0);
    await bomba(tester, store: loja);
    await tester.enterText(find.byKey(const Key('valor-cliente')), '100,00');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('mais-brincos-dourado')));
    await tester.tap(find.byKey(const Key('mais-brincos-dourado')));
    await tester.pump();
    expect(find.text('$menosConta R\$ 3,36'), findsOneWidget);
    expect(find.text('R\$ 96,64'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('desconto-fixo')), '10,00');
    await tester.pump();
    expect(find.text('$menosConta R\$ 3,36'), findsOneWidget);
    expect(find.text('R\$ 86,64'), findsOneWidget);
  });

  testWidgets('critério 16: Pix de R\$ 10,00 mostra taxa de 5 centavos', (tester) async {
    await bomba(tester);
    await _escolherForma(tester, 'Pix');
    await tester.enterText(find.byKey(const Key('valor-cliente')), '10,00');
    await tester.pump();
    expect(find.text('$menosConta R\$ 0,05'), findsOneWidget);
  });

  testWidgets('critério 17: sem peça, bruto zero ou líquido negativo não grava', (tester) async {
    final loja = await _lojaComBrincos(dourado: 1, prateado: 0);
    await bomba(tester, store: loja);
    await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
    await tester.tap(find.byKey(const Key('salvar-venda')));
    await tester.pump();
    expect(find.text('Confira as peças, o valor e os descontos.'), findsOneWidget);
    expect(loja.lancamentos.where((item) => item.tipo == 'venda'), isEmpty);

    await tester.enterText(find.byKey(const Key('valor-cliente')), '0');
    await tester.ensureVisible(find.byKey(const Key('mais-brincos-dourado')));
    await tester.tap(find.byKey(const Key('mais-brincos-dourado')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
    await tester.tap(find.byKey(const Key('salvar-venda')));
    await tester.pump();
    expect(loja.lancamentos.where((item) => item.tipo == 'venda'), isEmpty);

    await tester.enterText(find.byKey(const Key('valor-cliente')), '5,00');
    await tester.enterText(find.byKey(const Key('desconto-fixo')), '20,00');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
    await tester.tap(find.byKey(const Key('salvar-venda')));
    await tester.pump();
    expect(find.text('Confira as peças, o valor e os descontos.'), findsOneWidget);
    expect(loja.lancamentos.where((item) => item.tipo == 'venda'), isEmpty);
  });

  testWidgets('critério 18: salvar abre outra venda zerada', (tester) async {
    final loja = await _lojaComBrincos(dourado: 2, prateado: 0);
    final ids = SequenciaIds();
    await bomba(tester, store: loja, novoId: ids.proximo);
    await tester.enterText(find.byKey(const Key('valor-cliente')), '90,00');
    await tester.enterText(find.byKey(const Key('desconto-percentual')), '10');
    await _escolherForma(tester, 'Pix');
    await tester.ensureVisible(find.byKey(const Key('mais-brincos-dourado')));
    await tester.tap(find.byKey(const Key('mais-brincos-dourado')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
    await tester.tap(find.byKey(const Key('salvar-venda')));
    await tester.pump();
    expect(find.text('Venda salva. Próxima venda aberta.'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('qtd-brincos-dourado'))).data, '0');
    expect(tester.widget<TextField>(find.byKey(const Key('desconto-percentual'))).controller!.text, '0');
    expect(tester.widget<DropdownButton<String>>(find.byKey(const Key('forma'))).value, 'Crédito à vista');
    expect(tester.widget<TextField>(find.byKey(const Key('taxa-aplicada'))).controller!.text, '3,36');
  });

  test('critério 20: o mesmo id deixa um documento e entra no resumo sem rede', () async {
    final loja = MemoriaLivro(jaHouveDescarga: true, temRede: false);
    final venda = _venda(id: 'mesmo', liquido: 9664);
    await loja.salvar(venda);
    await loja.salvar(venda);
    expect(loja.lancamentos.where((item) => item.id == 'mesmo'), hasLength(1));
    final resumo = LedgerRules.resumoDoDia(loja.lancamentos, const DataCivil(2026, 12, 20));
    expect(resumo.vendas, 1);
    expect(resumo.liquidasCentavos, 9664);
  });

  test('critério 21: salvar não chama transação', () async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(_venda(id: 'v', liquido: 100));
    expect(loja.transacoes, 0);
    expect(loja.sets, 1);
    final fontes = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((arquivo) => arquivo.path.endsWith('.dart'));
    for (final arquivo in fontes) {
      expect(arquivo.readAsStringSync().contains('runTransaction'), isFalse, reason: arquivo.path);
    }
  });

  test('critério 22: a compra soma o saldo e guarda um valor só da categoria', () async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    final compra = Lancamento.compra(
      id: 'c1',
      data: const DataCivil(2026, 12, 20),
      linhas: const [
        LinhaCompra(categoriaId: 'brincos', valorCentavos: 40000, dourado: 12, prateado: 8),
      ],
    );
    await loja.salvar(compra);
    expect(LedgerRules.saldoAcabamento(loja.lancamentos, 'brincos', 'dourado'), 12);
    expect(LedgerRules.saldoAcabamento(loja.lancamentos, 'brincos', 'prateado'), 8);
    final mapa = compra.toMap();
    final categorias = mapa['categorias']! as List<Map<String, Object?>>;
    expect(categorias, hasLength(1));
    expect(categorias.single['valorCentavos'], 40000);
    expect(categorias.single.keys, ['categoriaId', 'valorCentavos', 'dourado', 'prateado']);
    expect(categorias.single.containsKey('valorDourado'), isFalse);
    expect(categorias.single.containsKey('valorPrateado'), isFalse);
  });

  test('critério 23: categoria com quantidade sem valor, ou valor sem quantidade, não grava', () {
    expect(
      LedgerRules.recusaCompra(const [
        LinhaCompra(categoriaId: 'brincos', valorCentavos: 0, dourado: 2, prateado: 0),
      ]),
      'Preencha peças e valor em cada categoria comprada.',
    );
    expect(
      LedgerRules.recusaCompra(const [
        LinhaCompra(categoriaId: 'brincos', valorCentavos: 1000, dourado: 0, prateado: 0),
      ]),
      'Preencha peças e valor em cada categoria comprada.',
    );
    expect(
      LedgerRules.recusaCompra(const [
        LinhaCompra(categoriaId: 'brincos', valorCentavos: 0, dourado: 0, prateado: 0),
      ]),
      'Preencha peças e valor em cada categoria comprada.',
    );
    expect(
      LedgerRules.recusaCompra(const [
        LinhaCompra(categoriaId: 'brincos', valorCentavos: 40000, dourado: 12, prateado: 8),
        LinhaCompra(categoriaId: 'aneis', valorCentavos: 0, dourado: 0, prateado: 0),
      ]),
      isNull,
    );
  });

  testWidgets('critério 24: restantes depois de tirar o único dourado', (tester) async {
    final loja = await _lojaComBrincos(dourado: 1, prateado: 3);
    await bomba(tester, store: loja);
    await tester.ensureVisible(find.byKey(const Key('mais-brincos-dourado')));
    await tester.tap(find.byKey(const Key('mais-brincos-dourado')));
    await tester.pump();
    expect(find.text('3 restantes após a venda'), findsOneWidget);
    expect(find.text('0 rest.'), findsOneWidget);
  });

  testWidgets('critério 48: desconto fixo de R\$ 10 em R\$ 80 no crédito à vista', (tester) async {
    final loja = await _lojaComBrincos(dourado: 1, prateado: 0);
    await bomba(tester, store: loja);
    await tester.enterText(find.byKey(const Key('valor-cliente')), '80,00');
    await tester.enterText(find.byKey(const Key('desconto-fixo')), '10,00');
    await tester.pump();
    expect(find.text('$menosConta R\$ 10,00'), findsOneWidget);
    expect(find.text('$menosConta R\$ 2,69'), findsOneWidget);
    expect(find.text('R\$ 67,31'), findsOneWidget);
    expect(find.text('$menosConta R\$ 8,00'), findsNothing);
  });

  testWidgets('critério 49: taxa editada para 0 devolve o bruto', (tester) async {
    await bomba(tester);
    await tester.enterText(find.byKey(const Key('valor-cliente')), '100,00');
    await tester.enterText(find.byKey(const Key('taxa-aplicada')), '0');
    await tester.pump();
    expect(find.text('R\$ 100,00'), findsWidgets);
    expect(find.text('$menosConta R\$ 0,00'), findsWidgets);
  });

  testWidgets('critério 52: um id por atendimento, sem esperar o servidor', (tester) async {
    final loja = _LojaLenta(jaHouveDescarga: true);
    await loja.salvar(
      Lancamento.compra(
        id: 'estoque',
        data: const DataCivil(2026, 12, 20),
        linhas: const [LinhaCompra(categoriaId: 'brincos', valorCentavos: 1000, dourado: 2, prateado: 0)],
      ),
    );
    loja.trava = Completer<void>();
    loja.travarServidor = Completer<void>();
    final ids = SequenciaIds();
    await bomba(tester, store: loja, novoId: ids.proximo);
    await tester.enterText(find.byKey(const Key('valor-cliente')), '10,00');
    await tester.ensureVisible(find.byKey(const Key('mais-brincos-dourado')));
    await tester.tap(find.byKey(const Key('mais-brincos-dourado')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
    await tester.tap(find.byKey(const Key('salvar-venda')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('salvar-venda')));
    await tester.pump();
    expect(ids.n, 1);
    expect(tester.widget<ElevatedButton>(find.byKey(const Key('salvar-venda'))).onPressed, isNull);
    loja.trava!.complete();
    await tester.pump();
    expect(find.text('Venda salva. Próxima venda aberta.'), findsOneWidget);
    expect(loja.contemId('id-1'), isTrue);
    expect(loja.travarServidor!.isCompleted, isFalse);
    expect(ids.n, 1);
  });

  testWidgets('critério 65: percentual e valor fixo se convertem e ficam visíveis', (tester) async {
    await bomba(tester);
    await tester.enterText(find.byKey(const Key('valor-cliente')), '100,00');
    await tester.enterText(find.byKey(const Key('desconto-percentual')), '10');
    await tester.pump();
    expect(find.text('10%'), findsOneWidget);
    expect(find.text('R\$ 10,00'), findsWidgets);
    expect(find.byKey(const Key('desconto-percentual')), findsOneWidget);
    expect(find.byKey(const Key('desconto-fixo')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('desconto-fixo')), '10,00');
    await tester.pump();
    expect(find.text('10%'), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('desconto-percentual'))).controller!.text, '10');
  });
}

Future<void> _escolherForma(WidgetTester tester, String nome) async {
  await tester.ensureVisible(find.byKey(const Key('forma')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('forma')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(nome).last);
  await tester.pumpAndSettle();
}

Future<MemoriaLivro> _lojaComBrincos({required int dourado, required int prateado}) async {
  final loja = MemoriaLivro(jaHouveDescarga: true);
  await loja.salvar(
    Lancamento.compra(
      id: 'estoque',
      data: const DataCivil(2026, 12, 20),
      linhas: [
        LinhaCompra(categoriaId: 'brincos', valorCentavos: 1000, dourado: dourado, prateado: prateado),
      ],
    ),
  );
  return loja;
}

Lancamento _venda({required String id, required int liquido}) {
  return Lancamento.venda(
    id: id,
    data: const DataCivil(2026, 12, 20),
    brutoCentavos: liquido,
    descontoCentavos: 0,
    taxaBps: 0,
    taxaCentavos: 0,
    liquidoCentavos: liquido,
    forma: 'Dinheiro',
    itens: const [ItemVenda(categoriaId: 'brincos', acabamento: 'dourado', quantidade: 1)],
  );
}

class _LojaLenta extends MemoriaLivro {
  _LojaLenta({required super.jaHouveDescarga});

  Completer<void>? trava;

  @override
  Future<void> salvar(Lancamento lancamento) async {
    if (trava != null && !trava!.isCompleted) {
      await trava!.future;
    }
    await super.salvar(lancamento);
  }
}
