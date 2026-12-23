import 'dart:convert';

import 'package:dama_do_ouro/auth/auth_session.dart';
import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/dinheiro.dart';
import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/domain/ledger_rules.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:dama_do_ouro/ui/venda_tela.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';
import 'support/livro.dart';

void main() {
  testWidgets('critério 56: apagar pede confirmação e Cancelar conserva', (tester) async {
    final loja = await lojaComGrupo(dourado: 2, prateado: 0);
    await loja.salvar(vendaDe(id: 'venda', quantidade: 2, compraUnitario: 300));
    expect(LedgerRules.saldoGrupo(loja.lancamentos, 'brincos', 300, 'dourado'), 0);
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.text('Resumo do dia'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('resumo-apagar-venda')));
    await tester.pumpAndSettle();
    expect(find.text('Apagar este lançamento? Não tem como desfazer.'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar').last);
    await tester.pumpAndSettle();
    expect(loja.contemId('venda'), isTrue);
    await tester.tap(find.text('Resumo do dia'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('resumo-apagar-venda')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Apagar').last);
    await tester.pumpAndSettle();
    expect(loja.contemId('venda'), isFalse);
    expect(LedgerRules.saldoGrupo(loja.lancamentos, 'brincos', 300, 'dourado'), 2);
    final texto = jsonEncode(loja.lancamentos.map((item) => item.toMap()).toList());
    expect(texto.contains('quemApagou'), isFalse);
  });

  testWidgets('critério 65: sem rede não há aviso de versão', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true, temRede: false);
    loja.versao = const VersaoPublicada(versionCode: 9, url: 'https://exemplo.test/nova.apk');
    loja.versaoFromCache = false;
    await bomba(
      tester,
      store: loja,
      auth: MemoriaAuth(sessao: true, rede: false),
    );
    expect(find.text('Tem versão nova.'), findsNothing);
  });

  testWidgets('critério 65: o aviso mostra Tem versão nova, Instalar e Agora não', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true, temRede: true);
    loja.versao = const VersaoPublicada(versionCode: 4, url: 'https://exemplo.test/dama.apk');
    loja.versaoFromCache = false;
    final abertas = <Uri>[];
    await bomba(tester, store: loja, versionCode: 1, abrirUrl: abertas.add);
    expect(find.text('Tem versão nova.'), findsOneWidget);
    expect(find.text('Instalar'), findsOneWidget);
    expect(find.text('Agora não'), findsOneWidget);
    await tester.tap(find.text('Instalar'));
    await tester.pump();
    expect(abertas.single, Uri.parse('https://exemplo.test/dama.apk'));
    await tester.tap(find.text('Agora não'));
    await tester.pump();
    expect(find.text('Tem versão nova.'), findsNothing);
  });

  testWidgets('critério 39: corrigir a data muda a quinzena', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(compraDe(id: 'c', dourado: 2, unitario: 300));
    await loja.salvar(
      vendaDe(
        id: 'venda',
        data: const DataCivil(2026, 12, 20),
        bruto: 8000,
        liquido: 8000,
        quantidade: 1,
        compraUnitario: 300,
        vendaUnitario: 8000,
      ),
    );
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('corrigir-venda')));
    await tester.tap(find.byKey(const Key('corrigir-venda')));
    await tester.pump();
    expect(find.byKey(const Key('data-venda')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('data-venda')), '2026-12-15');
    await tester.state<VendaTelaState>(find.byType(VendaTela)).salvar();
    await tester.pump();
    await tester.pump();
    expect(loja.vendas.single.data, const DataCivil(2026, 12, 15));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    await tester.ensureVisible(find.text('1ª quinzena'));
    await tester.tap(find.text('1ª quinzena'));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('total-vendas'))).data, reais(8000));
    await tester.ensureVisible(find.text('2ª quinzena'));
    await tester.tap(find.text('2ª quinzena'));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('total-vendas'))).data, reais(0));
  });

  testWidgets('critério 67: falha local mantém o formulário', (tester) async {
    final loja = await lojaComGrupo(dourado: 1, prateado: 0);
    loja.falhaAoGravar = true;
    await bomba(tester, store: loja);
    await escolherGrupo(tester);
    await tester.tap(find.byKey(const Key('mais-0-dourado')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('venda-unitario-0')), '90,00');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
    await tester.tap(find.byKey(const Key('salvar-venda')));
    await tester.pump();
    expect(find.text('Não foi possível salvar neste celular.'), findsWidgets);
    expect(tester.widget<TextField>(find.byKey(const Key('venda-unitario-0'))).controller!.text, '90,00');
    expect(tester.widget<TextField>(find.byKey(const Key('qtd-0-dourado'))).controller!.text, '1');
    expect(loja.vendas, isEmpty);
  });

  testWidgets('critério 10: corrigir compra reabre os lotes e grava o mesmo id', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(compraDe(id: 'lote', dourado: 2, prateado: 1, unitario: 300));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('corrigir-lote')));
    await tester.tap(find.byKey(const Key('corrigir-lote')));
    await tester.pump();
    expect(find.byKey(const Key('lote-unitario-0')), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('compra-qtd-0-dourado'))).controller!.text, '2');
    await tester.tap(find.byKey(const Key('compra-mais-0-dourado')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
    await tester.tap(find.byKey(const Key('salvar-compra')));
    await tester.pump();
    expect(loja.compras, hasLength(1));
    expect(loja.compras.single.id, 'lote');
    expect(loja.compras.single.linhas.single.qtdDourado, 3);
  });

  testWidgets('critério 11: apagar compra recalcula o saldo', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(compraDe(id: 'lote', dourado: 2, unitario: 300));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    await tester.ensureVisible(find.text('Apagar'));
    await tester.tap(find.text('Apagar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Apagar').last);
    await tester.pumpAndSettle();
    expect(loja.compras, isEmpty);
    expect(LedgerRules.saldoGrupo(loja.lancamentos, 'brincos', 300, 'dourado'), 0);
  });
}
