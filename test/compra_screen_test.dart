import 'package:dama_do_ouro/domain/ledger_rules.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:dama_do_ouro/ui/compra_tela.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';
import 'support/livro.dart';

void main() {
  testWidgets('critério 1: a compra mostra data, lote, busca, unitário e totais', (tester) async {
    await bomba(tester, store: MemoriaLivro(jaHouveDescarga: true));
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    expect(find.text('Compra do lote'), findsOneWidget);
    expect(find.text('Data da compra'), findsOneWidget);
    expect(find.text('Lote 1'), findsOneWidget);
    expect(find.text('Tipo de peça (seletor com busca)'), findsOneWidget);
    expect(find.text('Valor unitário de compra (R\$)'), findsOneWidget);
    expect(find.text('Qtd Dourado'), findsWidgets);
    expect(find.text('Qtd Prateado'), findsWidgets);
    expect(find.text('+ Adicionar lote'), findsOneWidget);
    expect(find.text('Total de peças'), findsOneWidget);
    expect(find.text('Valor total da compra'), findsOneWidget);
    expect(find.text('Salvar compra'), findsOneWidget);
  });

  testWidgets('critério 2: a busca lista o tipo e só cria quando não encontra', (tester) async {
    await bomba(tester, store: MemoriaLivro(jaHouveDescarga: true));
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('lote-busca-0')), 'brin');
    await tester.pump();
    expect(find.text('Brincos'), findsWidgets);
    expect(find.textContaining('Criar'), findsNothing);
    await tester.enterText(find.byKey(const Key('lote-busca-0')), 'Colar');
    await tester.pump();
    expect(find.byKey(const Key('lote-criar-0')), findsOneWidget);
  });

  testWidgets('critério 71: a quantidade da compra é campo digitável ao lado do − / +', (tester) async {
    await bomba(tester, store: MemoriaLivro(jaHouveDescarga: true));
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    expect(find.byKey(const Key('compra-menos-0-dourado')), findsOneWidget);
    expect(find.byKey(const Key('compra-mais-0-dourado')), findsOneWidget);
    final campo = tester.widget<TextField>(find.byKey(const Key('compra-qtd-0-dourado')));
    expect(campo.controller!.text, '0');
    expect(campo.keyboardType, TextInputType.number);
    await tester.enterText(find.byKey(const Key('lote-busca-0')), 'Brincos');
    await tester.pump();
    await tester.tap(find.byKey(const Key('lote-opcao-0-brincos')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('lote-unitario-0')), '3,00');
    await tester.pump();
    await tester.enterText(find.byKey(const Key('compra-qtd-0-dourado')), '70');
    await tester.pump();
    await tester.enterText(find.byKey(const Key('compra-qtd-0-prateado')), '50');
    await tester.pump();
    expect(find.text('Total do lote: 120 peças · R\$ 360,00'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('compra-mais-0-dourado')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('compra-mais-0-dourado')));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('compra-qtd-0-dourado'))).controller!.text, '71');
  });

  testWidgets('critério 6: 120 peças a R\$ 3,00 mostram o total do lote', (tester) async {
    await bomba(tester, store: MemoriaLivro(jaHouveDescarga: true));
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('lote-busca-0')), 'Brincos');
    await tester.pump();
    await tester.tap(find.byKey(const Key('lote-opcao-0-brincos')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('lote-unitario-0')), '3,00');
    await tester.pump();
    for (var i = 0; i < 70; i++) {
      await tester.tap(find.byKey(const Key('compra-mais-0-dourado')));
    }
    for (var i = 0; i < 50; i++) {
      await tester.tap(find.byKey(const Key('compra-mais-0-prateado')));
    }
    await tester.pump();
    expect(find.text('Total do lote: 120 peças · R\$ 360,00'), findsOneWidget);
  });

  testWidgets('critério 7: lote incompleto não grava', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await bomba(tester, store: loja);
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
    await tester.tap(find.byKey(const Key('salvar-compra')));
    await tester.pump();
    expect(find.text('Preencha tipo, valor unitário e quantidades em cada lote.'), findsOneWidget);
    expect(loja.compras, isEmpty);
  });

  testWidgets('critérios 3 e 8: dois preços na mesma compra gravam as duas linhas', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await bomba(tester, store: loja);
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    await preencherLote(tester, dourado: 2, prateado: 1, unitario: '3,00');
    await tester.tap(find.byKey(const Key('adicionar-lote')));
    await tester.pump();
    await preencherLote(tester, indice: 1, dourado: 1, prateado: 0, unitario: '2,00');
    await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
    await tester.tap(find.byKey(const Key('salvar-compra')));
    await tester.pump();
    expect(find.text('Compra registrada.'), findsOneWidget);
    expect(loja.compras, hasLength(1));
    expect(loja.compras.single.linhas, hasLength(2));
    expect(loja.compras.single.linhas.map((linha) => linha.valorUnitarioCentavos), [300, 200]);
  });

  testWidgets('critério 12: o segundo toque em Salvar compra não cria outro id', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    final ids = SequenciaIds();
    await bomba(tester, store: loja, novoId: ids.proximo);
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    await preencherLote(tester, dourado: 1, prateado: 0);
    await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
    await tester.tap(find.byKey(const Key('salvar-compra')));
    await tester.pump();
    expect(ids.n, 1);
    expect(loja.compras, hasLength(1));
  });

  testWidgets('critério 13: sem descarga a compra continua disponível', (tester) async {
    await bomba(tester, store: MemoriaLivro(jaHouveDescarga: false));
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    expect(find.text(LedgerRules.fraseSemDescarga), findsWidgets);
    expect(tester.widget<ElevatedButton>(find.byKey(const Key('salvar-compra'))).onPressed, isNotNull);
  });

  testWidgets('critério 14: data inválida e falha local conservam as frases', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await bomba(tester, store: loja);
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    await preencherLote(tester, dourado: 1, prateado: 0);
    await tester.enterText(find.byKey(const Key('data-compra')), '2026-02-31');
    await tester.state<CompraTelaState>(find.byType(CompraTela)).salvar();
    await tester.pump();
    await tester.pump();
    expect(find.text('Data inválida.'), findsOneWidget);
    expect(loja.compras, isEmpty);

    loja.falhaAoGravar = true;
    await tester.enterText(find.byKey(const Key('data-compra')), '2026-12-20');
    await tester.state<CompraTelaState>(find.byType(CompraTela)).salvar();
    await tester.pump();
    expect(find.text('Não foi possível salvar neste celular.'), findsOneWidget);
  });
}
