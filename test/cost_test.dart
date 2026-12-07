import 'package:dama_do_ouro/domain/dinheiro.dart';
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
    await tester.tap(find.byKey(const Key('tab-Período')));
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
    expect(find.text('Informe o valor da despesa.'), findsOneWidget);
    expect(loja.lancamentos.where((item) => item.tipo == 'custo'), isEmpty);
    await tester.tap(find.byKey(const Key('tipo-material')));
    await tester.enterText(find.byKey(const Key('custo-valor')), '0');
    await tester.tap(find.byKey(const Key('salvar-custo')));
    await tester.pump();
    expect(loja.lancamentos.where((item) => item.tipo == 'custo'), isEmpty);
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
