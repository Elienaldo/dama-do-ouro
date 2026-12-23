import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/dinheiro.dart';
import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/domain/ledger_rules.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';

void main() {
  testWidgets('critério 37: a lista inicial, sem Uber e sem 99', (tester) async {
    await _abrir(tester, MemoriaLivro(jaHouveDescarga: true));
    final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip)).toList();
    expect(
      chips.map((chip) => (chip.label as Text).data).toList(),
      ['Frete', 'Material', 'Taxa de feira', 'Embalagem', 'Transporte', 'Alimentação'],
    );
    expect(chips.every((chip) => !chip.selected), isTrue);
    expect(find.text('Uber'), findsNothing);
    expect(find.text('99'), findsNothing);
  });

  testWidgets('critério 38: R\$ 180,00 em 20 dez cai na segunda quinzena', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await _abrir(tester, loja);
    expect(find.text(LedgerRules.fraseCustoNaData), findsOneWidget);
    await tester.tap(find.byKey(const Key('tipo-frete')));
    await tester.enterText(find.byKey(const Key('custo-data')), '2026-12-20');
    await tester.enterText(find.byKey(const Key('custo-valor')), '180,00');
    await tester.ensureVisible(find.byKey(const Key('salvar-custo')));
    await tester.tap(find.byKey(const Key('salvar-custo')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    await tester.ensureVisible(find.text('2ª quinzena'));
    await tester.tap(find.text('2ª quinzena'));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('total-despesas'))).data, '$menosConta R\$ 180,00');
    await tester.ensureVisible(find.text('1ª quinzena'));
    await tester.tap(find.text('1ª quinzena'));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('total-despesas'))).data, '$menosConta R\$ 0,00');
  });

  testWidgets('critério 39: tipo, data e valor, sem tipo marcado, e a recusa', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await _abrir(tester, loja, agora: () => DateTime(2026, 12, 20, 12));
    final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));
    expect(chips.every((chip) => !chip.selected), isTrue);
    expect(tester.widget<TextField>(find.byKey(const Key('custo-data'))).controller!.text, '2026-12-20');
    final tipo = tester.getTopLeft(find.byKey(const Key('custo-tipo-rotulo'))).dy;
    final data = tester.getTopLeft(find.text('Data da despesa')).dy;
    final valor = tester.getTopLeft(find.text('Valor (R\$)')).dy;
    expect(tipo, lessThan(data));
    expect(data, lessThan(valor));
    await tester.ensureVisible(find.byKey(const Key('salvar-custo')));
    await tester.tap(find.byKey(const Key('salvar-custo')));
    await tester.pump();
    expect(find.text('Informe o valor da despesa.'), findsWidgets);
    expect(loja.lancamentos.where((item) => item.tipo == 'custo'), isEmpty);
    await tester.ensureVisible(find.byKey(const Key('tipo-material')));
    await tester.tap(find.byKey(const Key('tipo-material')));
    await tester.enterText(find.byKey(const Key('custo-valor')), '0');
    await tester.tap(find.byKey(const Key('salvar-custo')));
    await tester.pump();
    expect(loja.lancamentos.where((item) => item.tipo == 'custo'), isEmpty);
  });

  testWidgets('a tela de custo lista os custos com Corrigir e Apagar', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(
      Lancamento.custo(
        id: 'frete-1',
        data: const DataCivil(2026, 12, 20),
        tipoDespesaId: 'frete',
        valorCentavos: 18000,
      ),
    );
    await _abrir(tester, loja);
    expect(find.byKey(const Key('custo-salvo-frete-1')), findsOneWidget);
    expect(find.byKey(const Key('custo-corrigir-frete-1')), findsOneWidget);
    expect(find.byKey(const Key('custo-apagar-frete-1')), findsOneWidget);
    expect(find.byKey(const Key('custo-cancelar-frete-1')), findsNothing);
    expect(find.textContaining('custo'), findsWidgets);
  });

  testWidgets('corrigir custo carrega o formulário e grava o mesmo id', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(
      Lancamento.custo(
        id: 'frete-1',
        data: const DataCivil(2026, 12, 20),
        tipoDespesaId: 'frete',
        valorCentavos: 18000,
      ),
    );
    await _abrir(tester, loja);
    await tester.ensureVisible(find.byKey(const Key('custo-corrigir-frete-1')));
    await tester.tap(find.byKey(const Key('custo-corrigir-frete-1')));
    await tester.pump();
    expect(tester.widget<ChoiceChip>(find.byKey(const Key('tipo-frete'))).selected, isTrue);
    expect(tester.widget<TextField>(find.byKey(const Key('custo-valor'))).controller!.text, '180,00');
    await tester.enterText(find.byKey(const Key('custo-valor')), '200,00');
    await tester.ensureVisible(find.byKey(const Key('salvar-custo')));
    await tester.tap(find.byKey(const Key('salvar-custo')));
    await tester.pump();
    await tester.pump();
    expect(loja.custos, hasLength(1));
    expect(loja.custos.single.id, 'frete-1');
    expect(loja.custos.single.valorCentavos, 20000);
  });

  testWidgets('apagar custo pede confirmação e remove da lista', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(
      Lancamento.custo(
        id: 'frete-1',
        data: const DataCivil(2026, 12, 20),
        tipoDespesaId: 'frete',
        valorCentavos: 18000,
      ),
    );
    await _abrir(tester, loja);
    await tester.ensureVisible(find.byKey(const Key('custo-apagar-frete-1')));
    await tester.tap(find.byKey(const Key('custo-apagar-frete-1')));
    await tester.pumpAndSettle();
    expect(find.text('Apagar este lançamento? Não tem como desfazer.'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar').last);
    await tester.pumpAndSettle();
    expect(loja.contemId('frete-1'), isTrue);
    await tester.tap(find.byKey(const Key('custo-apagar-frete-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Apagar').last);
    await tester.pumpAndSettle();
    expect(loja.contemId('frete-1'), isFalse);
    expect(find.byKey(const Key('custo-salvo-frete-1')), findsNothing);
  });

  testWidgets('apagar o custo em edição limpa o formulário e não recria o documento', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(
      Lancamento.custo(
        id: 'frete-1',
        data: const DataCivil(2026, 12, 20),
        tipoDespesaId: 'frete',
        valorCentavos: 18000,
      ),
    );
    await _abrir(tester, loja);
    await tester.ensureVisible(find.byKey(const Key('custo-corrigir-frete-1')));
    await tester.tap(find.byKey(const Key('custo-corrigir-frete-1')));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('custo-valor'))).controller!.text, '180,00');
    await tester.ensureVisible(find.byKey(const Key('custo-apagar-frete-1')));
    await tester.tap(find.byKey(const Key('custo-apagar-frete-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Apagar').last);
    await tester.pumpAndSettle();
    expect(loja.contemId('frete-1'), isFalse);
    expect(tester.widget<TextField>(find.byKey(const Key('custo-valor'))).controller!.text, isEmpty);
    expect(tester.widget<ChoiceChip>(find.byKey(const Key('tipo-frete'))).selected, isFalse);
    await tester.ensureVisible(find.byKey(const Key('salvar-custo')));
    await tester.tap(find.byKey(const Key('salvar-custo')));
    await tester.pump();
    expect(loja.contemId('frete-1'), isFalse);
    expect(loja.custos, isEmpty);
  });
}

Future<void> _abrir(
  WidgetTester tester,
  MemoriaLivro loja, {
  DateTime Function()? agora,
}) async {
  await bomba(tester, store: loja, agora: agora ?? () => DateTime(2026, 12, 20, 12));
  await tester.tap(find.byKey(const Key('tab-Custo')));
  await tester.pump();
}
