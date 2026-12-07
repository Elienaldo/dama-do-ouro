import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/domain/ledger_rules.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:dama_do_ouro/ui/tema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';

void main() {
  testWidgets('critério 1: venda nova depois da descarga com livro vazio', (tester) async {
    await bomba(
      tester,
      store: MemoriaLivro(jaHouveDescarga: true),
      agora: () => DateTime(2026, 12, 20, 12),
    );

    expect(find.text('Nova venda'), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, const Color(0xFFF6F1E7));
    expect(
      tester.widget<TextField>(find.byKey(const Key('desconto-percentual'))).controller!.text,
      '0',
    );
    final forma = tester.widget<DropdownButton<String>>(find.byKey(const Key('forma')));
    expect(forma.value, 'Crédito à vista');
    expect(tester.widget<TextField>(find.byKey(const Key('taxa-aplicada'))).controller!.text, '3,36');
    for (final nome in ['Brincos', 'Braceletes', 'Correntes', 'Anéis']) {
      expect(find.text(nome), findsOneWidget);
    }
    expect(find.text('Dourado'), findsNWidgets(4));
    expect(find.text('Prateado'), findsNWidgets(4));
    for (final categoria in ['brincos', 'braceletes', 'correntes', 'aneis']) {
      for (final acabamento in ['dourado', 'prateado']) {
        expect(find.text('0', findRichText: false), findsWidgets);
        expect(
          tester.widget<Text>(find.byKey(Key('qtd-$categoria-$acabamento'))).data,
          '0',
        );
      }
    }
    expect(find.text('Estoque zerado'), findsNWidgets(8));
  });

  testWidgets('critério 4: cores, corpo e títulos', (tester) async {
    await bomba(tester);
    final titulo = tester.widget<Text>(find.text('Nova venda'));
    expect(titulo.style!.fontFamily, 'Georgia');
    expect(titulo.style!.color, const Color(0xFF2C252A));
    final corpo = DefaultTextStyle.of(tester.element(find.text('Brincos'))).style;
    expect(corpo.fontFamily, 'system-ui');
    expect(corpo.fontSize, 16);
    expect(corpo.height, 1.5);
    expect(corpo.color, const Color(0xFF2C252A));
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor, papel);
    final salvar = tester.widget<ElevatedButton>(find.byKey(const Key('salvar-venda')));
    expect(salvar.style!.backgroundColor!.resolve({}), vinho);
    final campo = tester.widget<TextField>(find.byKey(const Key('valor-cliente')));
    final borda = campo.decoration!.focusedBorder! as OutlineInputBorder;
    expect(borda.borderSide.width, 3);
    expect(borda.borderSide.color, const Color(0xFFAD8745));
    expect(tester.widget<Container>(find.byKey(const Key('cabecalho'))).color, const Color(0xFF30212E));
  });

  testWidgets('critério 5: marca, cabeçalho e data civil', (tester) async {
    await bomba(tester, agora: () => DateTime(2026, 12, 20, 23, 30), size: const Size(390, 844));
    final marca = tester.widget<Image>(find.byKey(const Key('marca')));
    expect(marca.width, 50);
    expect(marca.height, 35);
    expect(marca.fit, BoxFit.contain);
    expect(tester.getSize(find.byKey(const Key('cabecalho'))).height, 61);
    expect(find.text('20 dez 2026'), findsOneWidget);

    await bomba(tester, agora: () => DateTime(2026, 12, 20, 12), size: const Size(1080, 800));
    expect(tester.getSize(find.byKey(const Key('cabecalho'))).height, 69);
  });

  testWidgets('critério 6: as abas abrem os títulos nesta ordem', (tester) async {
    await bomba(tester);
    const titulos = ['Nova venda', 'Período', 'Saída por categoria', 'Compra do lote', 'Novo custo'];
    const abas = ['Venda', 'Período', 'Saída', 'Compra', 'Custo'];
    for (var i = 0; i < abas.length; i++) {
      await tester.ensureVisible(find.byKey(Key('tab-${abas[i]}')));
      await tester.tap(find.byKey(Key('tab-${abas[i]}')));
      await tester.pump();
      expect(find.text(titulos[i]), findsWidgets);
    }
  });

  testWidgets('critério 7: a venda nova mostra os textos do fechamento', (tester) async {
    await bomba(tester);
    for (final texto in [
      'Nova venda',
      'Resumo do dia',
      'Valor da venda',
      'Peças da venda',
      'Fechamento',
      'Valor desta cliente (R\$)',
      'Pagamento',
      'Desconto do dia (%)',
      'Taxa aplicada (%)',
      'Taxa sobre o valor cheio. Confira a taxa da maquininha para este pagamento.',
      'Salvar e abrir a próxima',
      'Bruto',
      'Desconto',
      'Taxa',
      'Você recebe',
      'Dourado',
      'Prateado',
      'Brincos',
      'Braceletes',
      'Correntes',
      'Anéis',
    ]) {
      expect(find.text(texto), findsWidgets, reason: texto);
    }
  });

  testWidgets('critério 19: resumo do dia fecha e deixa a venda', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(
      Lancamento.venda(
        id: 'v1',
        data: const DataCivil(2026, 12, 20),
        brutoCentavos: 10000,
        descontoCentavos: 0,
        taxaBps: 336,
        taxaCentavos: 336,
        liquidoCentavos: 9664,
        forma: 'Crédito à vista',
        itens: const [
          ItemVenda(categoriaId: 'brincos', acabamento: 'dourado', quantidade: 2),
        ],
      ),
    );
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.text('Resumo do dia'));
    await tester.pumpAndSettle();
    final dialogo = tester.widget<AlertDialog>(find.byType(AlertDialog));
    expect((dialogo.title! as Text).data, 'Resumo do dia');
    expect(find.text('Vendas registradas'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
    expect(find.text('Peças vendidas'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    expect(find.text('Vendas líquidas'), findsOneWidget);
    expect(find.text('R\$ 96,64'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Fechar'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Nova venda'), findsOneWidget);
    expect(find.text('Resumo do dia'), findsOneWidget);
  });

  testWidgets('critério 51: sem descarga não chama o livro vazio de estoque zerado', (tester) async {
    await bomba(tester, store: MemoriaLivro(jaHouveDescarga: false));
    expect(find.text(LedgerRules.fraseSemDescarga), findsWidgets);
    expect(find.text('Estoque zerado'), findsNothing);
    final mais = tester.widget<Text>(
      find.descendant(of: find.byKey(const Key('mais-brincos-dourado')), matching: find.byType(Text)),
    );
    expect(mais.style!.color, const Color(0xFFC9C3C5));
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    expect(find.byKey(const Key('salvar-compra')), findsOneWidget);
    expect(tester.widget<ElevatedButton>(find.byKey(const Key('salvar-compra'))).onPressed, isNotNull);
  });
}
