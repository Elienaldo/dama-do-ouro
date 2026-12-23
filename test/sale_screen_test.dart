import 'package:dama_do_ouro/domain/dinheiro.dart';
import 'package:dama_do_ouro/domain/ledger_rules.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:dama_do_ouro/ui/tema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';
import 'support/livro.dart';

void main() {
  testWidgets('critério 15 e 16: a venda nova segue o protótipo e abre com hoje', (tester) async {
    await bomba(
      tester,
      store: MemoriaLivro(jaHouveDescarga: true),
      agora: () => DateTime(2026, 12, 20, 12),
    );
    expect(find.text('Nova venda'), findsOneWidget);
    expect(find.text('Resumo do dia'), findsOneWidget);
    expect(find.text('Data da venda'), findsOneWidget);
    expect(find.text('Peça (tipo + valor de compra)'), findsOneWidget);
    expect(find.text('Qtd Dourado'), findsWidgets);
    expect(find.text('Qtd Prateado'), findsWidgets);
    expect(find.text('Valor de venda unitário (R\$)'), findsOneWidget);
    expect(find.text('+ Adicionar peça'), findsOneWidget);
    expect(find.text('Fechamento'), findsOneWidget);
    expect(find.text('Salvar e abrir a próxima'), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('data-venda'))).controller!.text, '2026-12-20');
    expect(tester.widget<TextField>(find.byKey(const Key('desconto-percentual'))).controller!.text, '0');
    expect(tester.widget<DropdownButton<String>>(find.byKey(const Key('forma'))).value, 'Crédito à vista');
    expect(tester.widget<TextField>(find.byKey(const Key('taxa-aplicada'))).controller!.text, '3,36');
    expect(find.text('Valor desta cliente (R\$)'), findsNothing);
  });

  testWidgets('critério 4: cores, corpo e títulos', (tester) async {
    await bomba(tester);
    final titulo = tester.widget<Text>(find.text('Nova venda'));
    expect(titulo.style!.fontFamily, 'Georgia');
    expect(titulo.style!.color, const Color(0xFF2C252A));
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor, papel);
    final salvar = tester.widget<ElevatedButton>(find.byKey(const Key('salvar-venda')));
    expect(salvar.style!.backgroundColor!.resolve({}), vinho);
    final campo = tester.widget<TextField>(find.byKey(const Key('venda-unitario-0')));
    final borda = campo.decoration!.focusedBorder! as OutlineInputBorder;
    expect(borda.borderSide.width, 3);
    expect(borda.borderSide.color, const Color(0xFFAD8745));
    expect(tester.widget<Container>(find.byKey(const Key('cabecalho'))).color, const Color(0xFF30212E));
  });

  testWidgets('critério 5: marca, cabeçalho, data civil e abas', (tester) async {
    await bomba(tester, agora: () => DateTime(2026, 12, 20, 23, 30), size: const Size(390, 844));
    final marca = tester.widget<Image>(find.byKey(const Key('marca')));
    expect(marca.width, 50);
    expect(marca.height, 35);
    expect(find.text('20 dez 2026'), findsOneWidget);
    expect(find.text('Movim.'), findsOneWidget);
    expect(find.byKey(const Key('tab-Movimentação')), findsOneWidget);

    await bomba(tester, agora: () => DateTime(2026, 12, 20, 12), size: const Size(1080, 800));
    expect(find.text('Movimentação'), findsWidgets);
    expect(find.text('Lucro'), findsWidgets);
  });

  testWidgets('critério 17: 2 dourados a 8,00 mostram subtotal e bruto 16,00', (tester) async {
    final loja = await lojaComGrupo(dourado: 10, prateado: 0);
    await bomba(tester, store: loja);
    await escolherGrupo(tester);
    await tester.tap(find.byKey(const Key('mais-0-dourado')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('mais-0-dourado')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('venda-unitario-0')), '8,00');
    await tester.pump();
    expect(find.text('Subtotal do item: 2 × R\$ 8,00 = R\$ 16,00'), findsOneWidget);
    expect(find.text('R\$ 16,00'), findsWidgets);
  });

  testWidgets('critérios 19, 20, 21 e 30: o passo respeita o saldo de cada acabamento', (tester) async {
    final loja = await lojaComGrupo(dourado: 1, prateado: 2);
    await bomba(tester, store: loja);
    await escolherGrupo(tester);
    await tester.tap(find.byKey(const Key('mais-0-dourado')));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('qtd-0-dourado'))).controller!.text, '1');
    await tester.tap(find.byKey(const Key('mais-0-dourado')));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('qtd-0-dourado'))).controller!.text, '1');
    expect(find.text('Só tem 1 em estoque. Dá para vender até 1.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('mais-0-prateado')));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('qtd-0-prateado'))).controller!.text, '1');
  });

  testWidgets('critério 20: estoque 0 mantém 0 e avisa', (tester) async {
    final loja = await lojaComGrupo(dourado: 0, prateado: 2);
    await bomba(tester, store: loja);
    await escolherGrupo(tester);
    await tester.tap(find.byKey(const Key('mais-0-dourado')));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('qtd-0-dourado'))).controller!.text, '0');
    expect(find.text('Estoque zerado'), findsWidgets);
  });

  testWidgets('critério 22: saldo negativo depois de editar compra conta como zerado', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(compraDe(id: 'c', dourado: 1, prateado: 0, unitario: 300));
    await loja.salvar(vendaDe(id: 'v', quantidade: 1, compraUnitario: 300));
    await loja.salvar(compraDe(id: 'c', dourado: 0, prateado: 1, unitario: 300));
    await bomba(tester, store: loja);
    await escolherGrupo(tester);
    await tester.tap(find.byKey(const Key('mais-0-dourado')));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('qtd-0-dourado'))).controller!.text, '0');
    expect(find.text('Estoque zerado'), findsWidgets);
  });

  testWidgets('critério 23: escolher a forma preenche a taxa', (tester) async {
    await bomba(tester);
    await escolherForma(tester, 'Pix');
    expect(tester.widget<TextField>(find.byKey(const Key('taxa-aplicada'))).controller!.text, '0,49');
  });

  testWidgets('critérios 26 e 27: taxa no bruto e desconto percentual ou fixo', (tester) async {
    final loja = await lojaComGrupo(dourado: 20, prateado: 0);
    await bomba(tester, store: loja);
    await escolherGrupo(tester);
    for (var i = 0; i < 10; i++) {
      await tester.tap(find.byKey(const Key('mais-0-dourado')));
      await tester.pump();
    }
    await tester.enterText(find.byKey(const Key('venda-unitario-0')), '10,00');
    await tester.pump();
    await tester.enterText(find.byKey(const Key('desconto-fixo')), '10,00');
    await tester.pump();
    expect(find.text('$menosConta R\$ 3,36'), findsOneWidget);
    expect(find.text('R\$ 86,64'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('desconto-percentual')), '10');
    await tester.pump();
    expect(find.text('R\$ 10,00'), findsWidgets);
    await tester.enterText(find.byKey(const Key('desconto-fixo')), '10,00');
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('desconto-percentual'))).controller!.text, '10');
  });

  testWidgets('critério 28: sem peça, unitário 0 ou líquido negativo não grava', (tester) async {
    final loja = await lojaComGrupo(dourado: 2, prateado: 0);
    await bomba(tester, store: loja);
    await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
    await tester.tap(find.byKey(const Key('salvar-venda')));
    await tester.pump();
    expect(find.text('Informe a peça, a quantidade e o valor de venda.'), findsWidgets);
    expect(loja.vendas, isEmpty);
  });

  testWidgets('critério 31: salvar abre outra venda zerada', (tester) async {
    final loja = await lojaComGrupo(dourado: 2, prateado: 0);
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await escolherGrupo(tester);
    await tester.tap(find.byKey(const Key('mais-0-dourado')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('venda-unitario-0')), '8,00');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
    await tester.tap(find.byKey(const Key('salvar-venda')));
    await tester.pump();
    expect(find.text('Venda salva. Próxima venda aberta.'), findsWidgets);
    expect(tester.widget<TextField>(find.byKey(const Key('qtd-0-dourado'))).controller!.text, '0');
    expect(tester.widget<TextField>(find.byKey(const Key('data-venda'))).controller!.text, '2026-12-20');
    expect(tester.widget<DropdownButton<String>>(find.byKey(const Key('forma'))).value, 'Crédito à vista');
  });

  testWidgets('critério 32: o resumo do dia é só informativo e fecha', (tester) async {
    final loja = await lojaComGrupo(dourado: 5, prateado: 0);
    await loja.salvar(vendaDe(id: 'v1', quantidade: 2, bruto: 1600, vendaUnitario: 800, liquido: 1600));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.text('Resumo do dia'));
    await tester.pumpAndSettle();
    final dialogo = find.byType(AlertDialog);
    expect(find.text('Vendas registradas'), findsOneWidget);
    expect(find.text('Peças vendidas'), findsOneWidget);
    expect(find.text('Vendas líquidas'), findsOneWidget);
    expect(find.descendant(of: dialogo, matching: find.textContaining('venda')), findsWidgets);
    expect(find.descendant(of: dialogo, matching: find.text('Corrigir')), findsNothing);
    expect(find.descendant(of: dialogo, matching: find.text('Cancelar')), findsNothing);
    expect(find.descendant(of: dialogo, matching: find.text('Apagar')), findsNothing);
    expect(find.byKey(const Key('resumo-corrigir-v1')), findsNothing);
    expect(find.byKey(const Key('resumo-cancelar-v1')), findsNothing);
    expect(find.byKey(const Key('resumo-apagar-v1')), findsNothing);
    await tester.tap(find.bySemanticsLabel('Fechar'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('critério 36: Pix de R\$ 10,00 mostra taxa de 5 centavos', (tester) async {
    final loja = await lojaComGrupo(dourado: 2, prateado: 0);
    await bomba(tester, store: loja);
    await escolherGrupo(tester);
    await tester.tap(find.byKey(const Key('mais-0-dourado')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('venda-unitario-0')), '10,00');
    await tester.pump();
    await escolherForma(tester, 'Pix');
    expect(find.text('$menosConta R\$ 0,05'), findsOneWidget);
  });

  testWidgets('critérios 37 e 38: saldo ao vivo e margem por peça', (tester) async {
    final loja = await lojaComGrupo(dourado: 10, prateado: 4);
    await bomba(tester, store: loja);
    await escolherGrupo(tester);
    await tester.tap(find.byKey(const Key('mais-0-dourado')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('mais-0-dourado')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('venda-unitario-0')), '8,00');
    await tester.pump();
    expect(find.text('Dourado: tinha 10 · vendendo 2 · Restam 8'), findsOneWidget);
    expect(find.text('Margem por peça: R\$ 5,00'), findsOneWidget);
  });

  testWidgets('critério 71: a quantidade da venda é campo digitável ao lado do − / +', (tester) async {
    final loja = await lojaComGrupo(dourado: 10, prateado: 4);
    await bomba(tester, store: loja);
    await escolherGrupo(tester);
    expect(find.byKey(const Key('menos-0-dourado')), findsOneWidget);
    expect(find.byKey(const Key('mais-0-dourado')), findsOneWidget);
    final campo = tester.widget<TextField>(find.byKey(const Key('qtd-0-dourado')));
    expect(campo.controller!.text, '0');
    expect(campo.keyboardType, TextInputType.number);
    await tester.enterText(find.byKey(const Key('qtd-0-dourado')), '2');
    await tester.pump();
    await tester.enterText(find.byKey(const Key('venda-unitario-0')), '8,00');
    await tester.pump();
    expect(find.text('Subtotal do item: 2 × R\$ 8,00 = R\$ 16,00'), findsOneWidget);
    expect(find.text('Dourado: tinha 10 · vendendo 2 · Restam 8'), findsOneWidget);
  });

  testWidgets('critério 29: digitar acima do saldo da venda respeita o teto', (tester) async {
    final loja = await lojaComGrupo(dourado: 5, prateado: 1);
    await bomba(tester, store: loja);
    await escolherGrupo(tester);
    await tester.enterText(find.byKey(const Key('qtd-0-dourado')), '9');
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('qtd-0-dourado'))).controller!.text, '5');
    await tester.enterText(find.byKey(const Key('qtd-0-prateado')), '3');
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('qtd-0-prateado'))).controller!.text, '1');
    expect(find.text('Só tem 1 em estoque. Dá para vender até 1.'), findsOneWidget);
  });

  testWidgets('antes de escolher a peça a venda não diz Estoque zerado', (tester) async {
    final loja = await lojaComGrupo(dourado: 10, prateado: 4);
    await bomba(tester, store: loja);
    expect(find.text('Estoque zerado'), findsNothing);
    expect(find.text('Escolher'), findsWidgets);
  });

  testWidgets('critério 64: sem descarga não chama o livro vazio de estoque zerado', (tester) async {
    await bomba(tester, store: MemoriaLivro(jaHouveDescarga: false));
    expect(find.text(LedgerRules.fraseSemDescarga), findsWidgets);
    expect(find.text('Estoque zerado'), findsNothing);
  });
}
