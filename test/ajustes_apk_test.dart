import 'dart:io';

import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/ledger_rules.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';
import 'support/livro.dart';

void main() {
  test(
    'o script de limpeza da base de produção está versionado e documentado',
    () {
      final script = File('scripts/limpar-base-producao.ps1');
      final readmeScripts = File('scripts/README.md');
      final readme = File('README.md');
      expect(script.existsSync(), isTrue);
      expect(readmeScripts.existsSync(), isTrue);
      expect(readme.existsSync(), isTrue);
      final texto = script.readAsStringSync();
      expect(texto, contains('DryRun'));
      expect(texto, contains('LIMPAR PRODUCAO'));
      expect(texto, contains('dama-do-ouro-app'));
      expect(texto, contains('compras'));
      expect(texto, contains('vendas'));
      expect(texto, contains('custos'));
      expect(texto, contains('firebase-tools'));
      expect(texto, contains('firestore:delete'));
      expect(
        readmeScripts.readAsStringSync(),
        contains('limpar-base-producao.ps1'),
      );
      expect(
        readme.readAsStringSync(),
        contains('scripts/limpar-base-producao.ps1'),
      );
    },
  );

  testWidgets(
    'salvar compra grava no store, avisa a conclusão e limpa a tela',
    (tester) async {
      final loja = MemoriaLivro(jaHouveDescarga: true);
      await bomba(tester, store: loja);
      await tester.tap(find.byKey(const Key('tab-Compra')));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('lote-busca-0')), 'Brincos');
      await tester.pump();
      await tester.tap(find.byKey(const Key('lote-opcao-0-brincos')));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('lote-unitario-0')), '4,00');
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('compra-qtd-0-dourado')),
        '200',
      );
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('compra-qtd-0-prateado')),
        '160',
      );
      await tester.pump();
      expect(find.text('360 peças no lote'), findsOneWidget);
      expect(find.text('R\$ 1.440,00'), findsWidgets);
      await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
      await tester.tap(find.byKey(const Key('salvar-compra')));
      await tester.pump();
      await tester.pump();
      expect(loja.compras, hasLength(1));
      expect(loja.compras.single.linhas.single.quantidade, 360);
      expect(loja.compras.single.linhas.single.valorTotalCentavos, 144000);
      expect(find.text('Compra salva com sucesso.'), findsWidgets);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('lote-unitario-0')))
            .controller!
            .text,
        isEmpty,
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('compra-qtd-0-dourado')))
            .controller!
            .text,
        '0',
      );
      expect(find.text('0 peças no lote'), findsOneWidget);
    },
  );

  testWidgets('salvar compra incompleta responde ao toque e pede o que falta', (
    tester,
  ) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await bomba(tester, store: loja);
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('lote-unitario-0')), '4,00');
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('compra-qtd-0-dourado')),
      '200',
    );
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('compra-qtd-0-prateado')),
      '160',
    );
    await tester.pump();
    expect(find.text('360 peças no lote'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
    await tester.tap(find.byKey(const Key('salvar-compra')));
    await tester.pump();
    expect(loja.compras, isEmpty);
    expect(find.text(LedgerRules.fraseCompraIncompleta), findsWidgets);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(find.byKey(const Key('salvar-compra')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('digitar o tipo sem tocar na opção ainda grava a compra', (
    tester,
  ) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await bomba(tester, store: loja);
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('lote-busca-0')), 'Brincos');
    await tester.pump();
    await tester.enterText(find.byKey(const Key('lote-unitario-0')), '4,00');
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('compra-qtd-0-dourado')),
      '360',
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
    await tester.tap(find.byKey(const Key('salvar-compra')));
    await tester.pump();
    await tester.pump();
    expect(loja.compras, hasLength(1));
    expect(loja.compras.single.linhas.single.categoriaId, 'brincos');
    expect(find.text('Compra salva com sucesso.'), findsWidgets);
  });

  testWidgets('as mensagens fixas da compra e da venda não aparecem', (
    tester,
  ) async {
    await bomba(tester, store: MemoriaLivro(jaHouveDescarga: true));
    expect(
      find.text(
        'Depois de salva, a venda pode ser cancelada com motivo e observação.',
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    expect(
      find.text(
        'Várias linhas na mesma compra, inclusive do mesmo tipo com valores diferentes. Tipo novo só nasce se a busca não encontrar.',
      ),
      findsNothing,
    );
    expect(
      find.text('Compra editável e excluível depois, sem bloqueio.'),
      findsNothing,
    );
  });

  testWidgets('salvar venda sem dados pede os campos obrigatórios', (
    tester,
  ) async {
    final loja = await lojaComGrupo(dourado: 2, prateado: 0);
    await bomba(tester, store: loja);
    await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
    expect(
      tester
          .widget<ElevatedButton>(find.byKey(const Key('salvar-venda')))
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.byKey(const Key('salvar-venda')));
    await tester.pump();
    expect(loja.vendas, isEmpty);
    expect(
      find.text('Informe a peça, a quantidade e o valor de venda.'),
      findsWidgets,
    );
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets(
    'venda salva aparece na lista e no lucro com Corrigir, Cancelar e Apagar',
    (tester) async {
      final loja = await lojaComGrupo(dourado: 5, prateado: 0);
      await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
      await escolherGrupo(tester);
      await tester.tap(find.byKey(const Key('mais-0-dourado')));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('venda-unitario-0')), '8,00');
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
      await tester.tap(find.byKey(const Key('salvar-venda')));
      await tester.pump();
      await tester.pump();
      expect(loja.vendas, hasLength(1));
      final id = loja.vendas.single.id;
      expect(find.byKey(Key('venda-salva-$id')), findsOneWidget);
      expect(find.byKey(Key('corrigir-$id')), findsOneWidget);
      expect(find.byKey(Key('cancelar-$id')), findsOneWidget);
      expect(find.byKey(Key('apagar-$id')), findsOneWidget);

      await tester.ensureVisible(find.text('Resumo do dia'));
      await tester.tap(find.text('Resumo do dia'));
      await tester.pumpAndSettle();
      final dialogo = find.byType(AlertDialog);
      expect(find.descendant(of: dialogo, matching: find.text('Corrigir')), findsNothing);
      expect(find.descendant(of: dialogo, matching: find.text('Cancelar')), findsNothing);
      expect(find.descendant(of: dialogo, matching: find.text('Apagar')), findsNothing);
      expect(find.byKey(Key('resumo-corrigir-$id')), findsNothing);
      expect(find.byKey(Key('resumo-cancelar-$id')), findsNothing);
      expect(find.byKey(Key('resumo-apagar-$id')), findsNothing);
      await tester.tap(find.bySemanticsLabel('Fechar'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('tab-Lucro')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(Key('corrigir-$id')));
      expect(find.byKey(Key('cancelar-$id')), findsOneWidget);
      expect(find.byKey(Key('apagar-$id')), findsOneWidget);

      await tester.ensureVisible(find.byKey(Key('cancelar-$id')));
      await tester.tap(find.byKey(Key('cancelar-$id')));
      await tester.pumpAndSettle();
      expect(find.text('Cancelar venda'), findsOneWidget);
      expect(find.text('Motivo'), findsOneWidget);
      expect(find.byKey(const Key('motivo-cancelamento')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('motivo-cancelamento')),
        'Cliente desistiu',
      );
      await tester.tap(find.byKey(const Key('confirmar-cancelamento')));
      await tester.pumpAndSettle();
      expect(loja.vendas.single.cancelada, isTrue);
      expect(loja.vendas.single.motivoCancelamento, 'Cliente desistiu');
      expect(find.textContaining('Cancelada'), findsWidgets);
      expect(find.textContaining('Cliente desistiu'), findsWidgets);
      expect(find.byKey(Key('corrigir-$id')), findsNothing);
      expect(find.byKey(Key('cancelar-$id')), findsNothing);
      expect(find.byKey(Key('apagar-$id')), findsOneWidget);
    },
  );

  testWidgets('corrigir e apagar venda funcionam a partir da lista visível', (
    tester,
  ) async {
    final loja = await lojaComGrupo(dourado: 5, prateado: 0);
    await loja.salvar(
      vendaDe(
        id: 'venda',
        quantidade: 2,
        compraUnitario: 300,
        bruto: 1600,
        liquido: 1600,
      ),
    );
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    expect(find.byKey(const Key('venda-salva-venda')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('corrigir-venda')));
    await tester.tap(find.byKey(const Key('corrigir-venda')));
    await tester.pump();
    expect(find.byKey(const Key('data-venda')), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('qtd-0-dourado')))
          .controller!
          .text,
      '2',
    );

    await tester.tap(find.byKey(const Key('tab-Venda')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('apagar-venda')));
    await tester.tap(find.byKey(const Key('apagar-venda')));
    await tester.pumpAndSettle();
    expect(
      find.text('Apagar este lançamento? Não tem como desfazer.'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(TextButton, 'Apagar').last);
    await tester.pumpAndSettle();
    expect(loja.contemId('venda'), isFalse);
  });

  testWidgets(
    'compra salva aparece no histórico da compra e no lucro com Corrigir e Apagar',
    (tester) async {
      final loja = MemoriaLivro(jaHouveDescarga: true);
      await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
      await tester.tap(find.byKey(const Key('tab-Compra')));
      await tester.pump();
      await preencherLote(tester, dourado: 2, prateado: 1, unitario: '3,00');
      await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
      await tester.tap(find.byKey(const Key('salvar-compra')));
      await tester.pump();
      await tester.pump();
      expect(loja.compras, hasLength(1));
      final id = loja.compras.single.id;
      expect(find.byKey(Key('compra-salva-$id')), findsOneWidget);
      expect(find.byKey(Key('compra-corrigir-$id')), findsOneWidget);
      expect(find.byKey(Key('compra-apagar-$id')), findsOneWidget);
      expect(find.byKey(Key('compra-cancelar-$id')), findsNothing);

      await tester.ensureVisible(find.byKey(Key('compra-corrigir-$id')));
      await tester.tap(find.byKey(Key('compra-corrigir-$id')));
      await tester.pump();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('compra-qtd-0-dourado')))
            .controller!
            .text,
        '2',
      );
      await tester.tap(find.byKey(const Key('compra-mais-0-dourado')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
      await tester.tap(find.byKey(const Key('salvar-compra')));
      await tester.pump();
      await tester.pump();
      expect(loja.compras, hasLength(1));
      expect(loja.compras.single.id, id);
      expect(loja.compras.single.linhas.single.qtdDourado, 3);

      await tester.tap(find.byKey(const Key('tab-Lucro')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(Key('corrigir-$id')));
      expect(find.byKey(Key('apagar-$id')), findsOneWidget);
      await tester.tap(find.byKey(Key('apagar-$id')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Apagar').last);
      await tester.pumpAndSettle();
      expect(loja.compras, isEmpty);
    },
  );

  testWidgets(
    'Nome e Nova categoria na edição da lista usam teclado alfanumérico',
    (tester) async {
      final loja = await lojaComGrupo(dourado: 1, prateado: 0);
      await bomba(tester, store: loja);
      await tester.tap(find.byKey(const Key('tab-Movimentação')));
      await tester.pump();
      await tester.ensureVisible(find.text('Editar lista'));
      await tester.tap(find.text('Editar lista'));
      await tester.pump();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('nome-brincos')))
            .keyboardType,
        TextInputType.text,
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('nova-categoria')))
            .keyboardType,
        TextInputType.text,
      );
    },
  );

  testWidgets(
    'salvar custo grava, avisa e não falha em silêncio quando falta dado',
    (tester) async {
      final loja = MemoriaLivro(jaHouveDescarga: true);
      await bomba(tester, store: loja);
      await tester.tap(find.byKey(const Key('tab-Custo')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('salvar-custo')));
      await tester.tap(find.byKey(const Key('salvar-custo')));
      await tester.pump();
      expect(loja.custos, isEmpty);
      expect(find.text('Informe o valor da despesa.'), findsWidgets);
      expect(find.byType(SnackBar), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('tipo-frete')));
      await tester.tap(find.byKey(const Key('tipo-frete')));
      await tester.enterText(find.byKey(const Key('custo-valor')), '180,00');
      await tester.ensureVisible(find.byKey(const Key('salvar-custo')));
      await tester.tap(find.byKey(const Key('salvar-custo')));
      await tester.pump();
      await tester.pump();
      expect(loja.custos, hasLength(1));
      expect(find.text(LedgerRules.fraseCustoSalvo), findsWidgets);
    },
  );

  testWidgets('falha ao gravar compra mostra erro e libera o botão', (
    tester,
  ) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    loja.falhaAoGravar = true;
    await bomba(tester, store: loja);
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    await preencherLote(tester, dourado: 1, prateado: 0);
    await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
    await tester.tap(find.byKey(const Key('salvar-compra')));
    await tester.pump();
    expect(find.text('Não foi possível salvar neste celular.'), findsWidgets);
    expect(loja.compras, isEmpty);
    expect(
      tester
          .widget<ElevatedButton>(find.byKey(const Key('salvar-compra')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets(
    'apagar a compra em edição limpa o formulário e não recria o documento',
    (tester) async {
      final loja = MemoriaLivro(jaHouveDescarga: true);
      await loja.salvar(
        compraDe(id: 'lote', dourado: 2, prateado: 1, unitario: 300),
      );
      await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
      await tester.tap(find.byKey(const Key('tab-Compra')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('compra-corrigir-lote')));
      await tester.tap(find.byKey(const Key('compra-corrigir-lote')));
      await tester.pump();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('compra-qtd-0-dourado')))
            .controller!
            .text,
        '2',
      );

      await tester.ensureVisible(find.byKey(const Key('compra-apagar-lote')));
      await tester.tap(find.byKey(const Key('compra-apagar-lote')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Apagar').last);
      await tester.pumpAndSettle();
      expect(loja.contemId('lote'), isFalse);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('compra-qtd-0-dourado')))
            .controller!
            .text,
        '0',
      );

      await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
      await tester.tap(find.byKey(const Key('salvar-compra')));
      await tester.pump();
      expect(loja.contemId('lote'), isFalse);
      expect(loja.compras, isEmpty);
    },
  );

  testWidgets(
    'salvar compra em edição recusa se o id já foi apagado',
    (tester) async {
      final loja = MemoriaLivro(jaHouveDescarga: true);
      await loja.salvar(
        compraDe(id: 'lote', dourado: 2, prateado: 1, unitario: 300),
      );
      await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
      await tester.tap(find.byKey(const Key('tab-Compra')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('compra-corrigir-lote')));
      await tester.tap(find.byKey(const Key('compra-corrigir-lote')));
      await tester.pump();
      await loja.apagar('lote');
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
      await tester.tap(find.byKey(const Key('salvar-compra')));
      await tester.pump();
      expect(loja.contemId('lote'), isFalse);
      expect(loja.compras, isEmpty);
    },
  );

  testWidgets(
    'cancelar a venda em edição limpa o formulário e mantém a venda cancelada',
    (tester) async {
      final loja = await lojaComGrupo(dourado: 5, prateado: 0);
      await loja.salvar(
        vendaDe(
          id: 'venda',
          quantidade: 2,
          compraUnitario: 300,
          bruto: 1600,
          liquido: 1600,
        ),
      );
      await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
      await tester.ensureVisible(find.byKey(const Key('corrigir-venda')));
      await tester.tap(find.byKey(const Key('corrigir-venda')));
      await tester.pump();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('qtd-0-dourado')))
            .controller!
            .text,
        '2',
      );

      await tester.ensureVisible(find.byKey(const Key('cancelar-venda')));
      await tester.tap(find.byKey(const Key('cancelar-venda')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('motivo-cancelamento')),
        'Cliente desistiu',
      );
      await tester.tap(find.byKey(const Key('confirmar-cancelamento')));
      await tester.pumpAndSettle();
      expect(loja.vendas.single.cancelada, isTrue);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('qtd-0-dourado')))
            .controller!
            .text,
        '0',
      );

      await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
      await tester.tap(find.byKey(const Key('salvar-venda')));
      await tester.pump();
      expect(loja.vendas.single.cancelada, isTrue);
      expect(loja.vendas, hasLength(1));
    },
  );

  testWidgets(
    'salvar venda em edição recusa se a venda já está cancelada',
    (tester) async {
      final loja = await lojaComGrupo(dourado: 5, prateado: 0);
      await loja.salvar(
        vendaDe(
          id: 'venda',
          quantidade: 2,
          compraUnitario: 300,
          bruto: 1600,
          liquido: 1600,
        ),
      );
      await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
      await tester.ensureVisible(find.byKey(const Key('corrigir-venda')));
      await tester.tap(find.byKey(const Key('corrigir-venda')));
      await tester.pump();
      await loja.salvar(
        loja.vendas.single.cancelar('Cliente desistiu').lancamento,
      );
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
      await tester.tap(find.byKey(const Key('salvar-venda')));
      await tester.pump();
      expect(loja.vendas.single.cancelada, isTrue);
    },
  );

  testWidgets(
    'lista da venda mostra as vendas da data selecionada no campo',
    (tester) async {
      final loja = await lojaComGrupo(dourado: 5, prateado: 0);
      await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
      await tester.enterText(find.byKey(const Key('data-venda')), '2026-12-19');
      await tester.pump();
      await escolherGrupo(tester);
      await tester.tap(find.byKey(const Key('mais-0-dourado')));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('venda-unitario-0')), '8,00');
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
      await tester.tap(find.byKey(const Key('salvar-venda')));
      await tester.pump();
      await tester.pump();
      expect(loja.vendas, hasLength(1));
      expect(loja.vendas.single.data, const DataCivil(2026, 12, 19));
      await tester.enterText(find.byKey(const Key('data-venda')), '2026-12-19');
      await tester.pump();
      expect(
        find.byKey(Key('venda-salva-${loja.vendas.single.id}')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'prefixo único do tipo grava a compra sem tocar na sugestão',
    (tester) async {
      final loja = MemoriaLivro(jaHouveDescarga: true);
      await bomba(tester, store: loja);
      await tester.tap(find.byKey(const Key('tab-Compra')));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('lote-busca-0')), 'Brin');
      await tester.pump();
      expect(find.byKey(const Key('lote-opcao-0-brincos')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('lote-unitario-0')), '4,00');
      await tester.pump();
      await tester.enterText(find.byKey(const Key('compra-qtd-0-dourado')), '1');
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
      await tester.tap(find.byKey(const Key('salvar-compra')));
      await tester.pump();
      await tester.pump();
      expect(loja.compras, hasLength(1));
      expect(loja.compras.single.linhas.single.categoriaId, 'brincos');
    },
  );

  testWidgets(
    'prefixo ambíguo do tipo não grava a compra',
    (tester) async {
      final loja = MemoriaLivro(jaHouveDescarga: true);
      await bomba(tester, store: loja);
      await tester.tap(find.byKey(const Key('tab-Compra')));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('lote-busca-0')), 'e');
      await tester.pump();
      await tester.enterText(find.byKey(const Key('lote-unitario-0')), '4,00');
      await tester.pump();
      await tester.enterText(find.byKey(const Key('compra-qtd-0-dourado')), '1');
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
      await tester.tap(find.byKey(const Key('salvar-compra')));
      await tester.pump();
      expect(loja.compras, isEmpty);
    },
  );

  testWidgets(
    'salvar venda tira o foco, fecha o teclado e volta à lista de peças',
    (tester) async {
      final loja = await lojaComGrupo(dourado: 5, prateado: 5);
      await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
      await escolherGrupo(tester);
      await tester.enterText(find.byKey(const Key('qtd-0-prateado')), '1');
      await tester.pump();
      await tester.enterText(find.byKey(const Key('venda-unitario-0')), '8,00');
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
      await tester.tap(find.byKey(const Key('salvar-venda')));
      await tester.pump();
      await tester.pump();
      expect(loja.vendas, hasLength(1));
      expect(tester.testTextInput.isVisible, isFalse);
      expect(_algumCampoComFoco(tester), isFalse);
      expect(_campoComFoco(tester, const Key('qtd-0-prateado')), isFalse);
      expect(_campoComFoco(tester, const Key('qtd-0-dourado')), isFalse);
      expect(_campoComFoco(tester, const Key('venda-unitario-0')), isFalse);
      final peca = tester.getRect(find.byKey(const Key('peca-grupo-0')));
      expect(peca.top, greaterThanOrEqualTo(0));
      expect(peca.bottom, lessThanOrEqualTo(844));
    },
  );

  testWidgets(
    'salvar compra tira o foco, fecha o teclado e volta à lista de peças',
    (tester) async {
      final loja = MemoriaLivro(jaHouveDescarga: true);
      await bomba(tester, store: loja);
      await tester.tap(find.byKey(const Key('tab-Compra')));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('lote-busca-0')), 'Brincos');
      await tester.pump();
      await tester.tap(find.byKey(const Key('lote-opcao-0-brincos')));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('lote-unitario-0')), '4,00');
      await tester.pump();
      await tester.enterText(find.byKey(const Key('compra-qtd-0-prateado')), '2');
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
      await tester.tap(find.byKey(const Key('salvar-compra')));
      await tester.pump();
      await tester.pump();
      expect(loja.compras, hasLength(1));
      expect(tester.testTextInput.isVisible, isFalse);
      expect(_algumCampoComFoco(tester), isFalse);
      expect(_campoComFoco(tester, const Key('compra-qtd-0-prateado')), isFalse);
      expect(_campoComFoco(tester, const Key('lote-busca-0')), isFalse);
      final pecas = tester.getRect(find.byKey(const Key('lote-busca-0')));
      expect(pecas.top, greaterThanOrEqualTo(0));
      expect(pecas.bottom, lessThanOrEqualTo(844));
    },
  );

  testWidgets('resumo do dia lista a venda sem botões de ação', (tester) async {
    final loja = await lojaComGrupo(dourado: 5, prateado: 0);
    await loja.salvar(vendaDe(id: 'v1', quantidade: 2, bruto: 1600, liquido: 1600));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.text('Resumo do dia'));
    await tester.pumpAndSettle();
    final dialogo = find.byType(AlertDialog);
    expect(find.text('Resumo do dia'), findsWidgets);
    expect(find.byKey(const Key('resumo-venda-v1')), findsOneWidget);
    expect(find.descendant(of: dialogo, matching: find.text('Fechar')), findsOneWidget);
    expect(find.descendant(of: dialogo, matching: find.text('Corrigir')), findsNothing);
    expect(find.descendant(of: dialogo, matching: find.text('Cancelar')), findsNothing);
    expect(find.descendant(of: dialogo, matching: find.text('Apagar')), findsNothing);
    expect(find.byKey(const Key('corrigir-v1')), findsOneWidget);
  });
}

bool _campoComFoco(WidgetTester tester, Key chave) {
  final estado = tester.state<EditableTextState>(
    find.descendant(of: find.byKey(chave), matching: find.byType(EditableText)),
  );
  return estado.widget.focusNode.hasFocus;
}

bool _algumCampoComFoco(WidgetTester tester) {
  return tester.widgetList<EditableText>(find.byType(EditableText)).any((campo) => campo.focusNode.hasFocus);
}
