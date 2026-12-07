import 'dart:convert';

import 'package:dama_do_ouro/auth/auth_session.dart';
import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/dinheiro.dart';
import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/domain/ledger_rules.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';

void main() {
  testWidgets('critério 42 e 47: apagar devolve o saldo e Cancelar conserva', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(
      Lancamento.compra(
        id: 'lote',
        data: const DataCivil(2026, 12, 20),
        linhas: const [LinhaCompra(categoriaId: 'brincos', valorCentavos: 1000, dourado: 2, prateado: 0)],
      ),
    );
    await loja.salvar(_venda('venda', 2));
    expect(LedgerRules.saldoAcabamento(loja.lancamentos, 'brincos', 'dourado'), 0);
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.text('Resumo do dia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apagar'));
    await tester.pumpAndSettle();
    expect(find.text('Apagar este lançamento? Não tem como desfazer.'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(loja.contemId('venda'), isTrue);
    await tester.tap(find.text('Resumo do dia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apagar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Apagar').last);
    await tester.pumpAndSettle();
    expect(loja.contemId('venda'), isFalse);
    expect(LedgerRules.saldoAcabamento(loja.lancamentos, 'brincos', 'dourado'), 2);
    final texto = jsonEncode(loja.lancamentos.map((item) => item.toMap()).toList());
    expect(texto.contains('quemApagou'), isFalse);
    expect(texto.contains('conteudoAnterior'), isFalse);
  });

  testWidgets('critério 43: sem rede não há aviso de versão', (tester) async {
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

  testWidgets('critério 44 e 45: o aviso não cobre Salvar e Instalar abre a url', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true, temRede: true);
    loja.versao = const VersaoPublicada(versionCode: 4, url: 'https://exemplo.test/dama.apk');
    loja.versaoFromCache = false;
    final abertas = <Uri>[];
    await bomba(tester, store: loja, versionCode: 1, abrirUrl: abertas.add);
    expect(find.text('Tem versão nova.'), findsOneWidget);
    expect(find.text('Instalar'), findsOneWidget);
    expect(find.text('Agora não'), findsOneWidget);
    expect(find.text('Salvar e abrir a próxima'), findsOneWidget);
    expect(find.textContaining('Google'), findsNothing);
    await tester.tap(find.text('Instalar'));
    await tester.pump();
    expect(abertas.single, Uri.parse('https://exemplo.test/dama.apk'));
    await tester.tap(find.text('Agora não'));
    await tester.pump();
    expect(find.text('Tem versão nova.'), findsNothing);
    await loja.salvar(
      Lancamento.compra(
        id: 'lote',
        data: const DataCivil(2026, 12, 20),
        linhas: const [LinhaCompra(categoriaId: 'brincos', valorCentavos: 100, dourado: 1, prateado: 0)],
      ),
    );
    await tester.pump();
    await tester.enterText(find.byKey(const Key('valor-cliente')), '10,00');
    await tester.ensureVisible(find.byKey(const Key('mais-brincos-dourado')));
    await tester.tap(find.byKey(const Key('mais-brincos-dourado')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
    await tester.tap(find.byKey(const Key('salvar-venda')));
    await tester.pump();
    expect(find.text('Venda salva. Próxima venda aberta.'), findsOneWidget);
  });

  testWidgets('critério 55: corrigir a data muda a quinzena', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(_venda('venda', 1, data: const DataCivil(2026, 12, 16), liquido: 8000));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Período')));
    await tester.pump();
    await tester.ensureVisible(find.text('Corrigir'));
    await tester.tap(find.text('Corrigir'));
    await tester.pump();
    expect(find.byKey(const Key('data-venda')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('data-venda')), '2026-12-15');
    await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
    await tester.tap(find.byKey(const Key('salvar-venda')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('tab-Período')));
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

  testWidgets('critério 61: falha local mantém o formulário', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(
      Lancamento.compra(
        id: 'lote',
        data: const DataCivil(2026, 12, 20),
        linhas: const [LinhaCompra(categoriaId: 'brincos', valorCentavos: 100, dourado: 1, prateado: 0)],
      ),
    );
    loja.falhaAoGravar = true;
    await bomba(tester, store: loja);
    await tester.enterText(find.byKey(const Key('valor-cliente')), '90,00');
    await tester.ensureVisible(find.byKey(const Key('mais-brincos-dourado')));
    await tester.tap(find.byKey(const Key('mais-brincos-dourado')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
    await tester.tap(find.byKey(const Key('salvar-venda')));
    await tester.pump();
    expect(find.text('Não foi possível salvar neste celular.'), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('valor-cliente'))).controller!.text, '90,00');
    expect(tester.widget<Text>(find.byKey(const Key('qtd-brincos-dourado'))).data, '1');
    expect(loja.lancamentos.where((item) => item.tipo == 'venda'), isEmpty);
  });

  testWidgets('critério 63: resumo e período listam Corrigir e Apagar', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(_venda('venda', 1, data: const DataCivil(2026, 12, 20), liquido: 1000));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.text('Resumo do dia'));
    await tester.pumpAndSettle();
    expect(find.text('Corrigir'), findsWidgets);
    expect(find.text('Apagar'), findsWidgets);
    await tester.tap(find.bySemanticsLabel('Fechar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab-Período')));
    await tester.pump();
    expect(find.text('Corrigir'), findsWidgets);
    expect(find.text('Apagar'), findsWidgets);
  });
}

Lancamento _venda(String id, int quantidade, {DataCivil data = const DataCivil(2026, 12, 20), int liquido = 1000}) {
  return Lancamento.venda(
    id: id,
    data: data,
    brutoCentavos: liquido,
    descontoCentavos: 0,
    taxaBps: 0,
    taxaCentavos: 0,
    liquidoCentavos: liquido,
    forma: 'Dinheiro',
    itens: [
      ItemVenda(categoriaId: 'brincos', acabamento: 'dourado', quantidade: quantidade),
    ],
  );
}
