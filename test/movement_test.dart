import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';
import 'support/livro.dart';

void main() {
  testWidgets('critério 40: a terceira aba é Movimentação com índice e grupos', (tester) async {
    final loja = await lojaComGrupo(dourado: 4, prateado: 2);
    await _abrir(tester, loja);
    expect(find.text('Movimentação'), findsWidgets);
    expect(find.text('Editar lista'), findsOneWidget);
    expect(find.text('Intervalo'), findsOneWidget);
    expect(find.text('Ir para o tipo'), findsOneWidget);
    expect(find.text('Todos'), findsOneWidget);
    expect(find.text('Dour.'), findsOneWidget);
    expect(find.text('Prat.'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.textContaining('Brincos ·'), findsOneWidget);
  });

  testWidgets('critério 41: quinzenas de 20 dez 2026', (tester) async {
    await bomba(tester, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Movimentação')));
    await tester.pump();
    await tester.tap(find.text('1ª quinzena'));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('saida-de'))).controller!.text, '2026-12-01');
    expect(tester.widget<TextField>(find.byKey(const Key('saida-ate'))).controller!.text, '2026-12-15');
    await tester.tap(find.text('2ª quinzena'));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('saida-de'))).controller!.text, '2026-12-16');
    expect(tester.widget<TextField>(find.byKey(const Key('saida-ate'))).controller!.text, '2026-12-31');
    await tester.tap(find.text('Mês inteiro'));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('saida-de'))).controller!.text, '2026-12-01');
    expect(tester.widget<TextField>(find.byKey(const Key('saida-ate'))).controller!.text, '2026-12-31');
  });

  testWidgets('critério 42: De posterior a Até avisa e não troca o intervalo', (tester) async {
    await bomba(tester, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Movimentação')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('saida-de')), '2026-12-20');
    await tester.enterText(find.byKey(const Key('saida-ate')), '2026-12-01');
    await tester.pump();
    expect(find.text('Confira a ordem das datas.'), findsOneWidget);
  });

  testWidgets('critério 43: Todos mostra os grupos e o chip filtra o tipo', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(compraDe(id: 'b', categoriaId: 'brincos', unitario: 300, dourado: 2));
    await loja.salvar(compraDe(id: 'p', categoriaId: 'braceletes', unitario: 450, dourado: 1));
    await _abrir(tester, loja);
    expect(find.textContaining('Brincos ·'), findsOneWidget);
    expect(find.textContaining('Braceletes ·'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('chip-brincos')));
    await tester.tap(find.byKey(const Key('chip-brincos')));
    await tester.pump();
    expect(find.textContaining('Brincos ·'), findsOneWidget);
    expect(find.textContaining('Braceletes ·'), findsNothing);
  });

  testWidgets('critérios 44 e 45: o grupo aberto mostra saldo e valor das compras', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(compraDe(id: 'c', dourado: 120, prateado: 80, unitario: 300));
    await loja.salvar(
      vendaDe(
        id: 'v',
        itens: const [
          ItemVenda(
            categoriaId: 'brincos',
            valorCompraUnitarioCentavos: 300,
            acabamento: 'dourado',
            quantidade: 30,
            valorVendaUnitarioCentavos: 800,
          ),
          ItemVenda(
            categoriaId: 'brincos',
            valorCompraUnitarioCentavos: 300,
            acabamento: 'prateado',
            quantidade: 15,
            valorVendaUnitarioCentavos: 800,
          ),
        ],
        bruto: 36000,
        liquido: 36000,
      ),
    );
    await _abrir(tester, loja);
    expect(find.text('Vendas'), findsOneWidget);
    expect(find.text('Compras'), findsOneWidget);
    expect(find.text('Saldo final'), findsOneWidget);
    expect(find.text('Saldo hoje'), findsOneWidget);
    expect(find.text('Valor das compras'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('saldo-final-brincos|300-dourado'))).data, '90');
    expect(tester.widget<Text>(find.byKey(const Key('saldo-final-brincos|300-prateado'))).data, '65');
    expect(tester.widget<Text>(find.byKey(const Key('saldo-final-brincos|300-total'))).data, '155');
    expect(find.text('R\$ 600,00'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('grupo-brincos|300')));
    await tester.tap(find.byKey(const Key('grupo-brincos|300')));
    await tester.pump();
    expect(find.text('Saldo final'), findsNothing);
  });

  testWidgets('critério 46: pouca saída neste período', (tester) async {
    final pouca = MemoriaLivro(jaHouveDescarga: true);
    await pouca.salvar(compraDe(id: 'c', dourado: 10, unitario: 300));
    await pouca.salvar(vendaDe(id: 'v', quantidade: 1, compraUnitario: 300));
    await _abrir(tester, pouca);
    expect(find.textContaining('Pouca saída neste período'), findsOneWidget);

    final bastante = MemoriaLivro(jaHouveDescarga: true);
    await bastante.salvar(compraDe(id: 'c', dourado: 10, unitario: 300));
    await bastante.salvar(vendaDe(id: 'v', quantidade: 2, compraUnitario: 300));
    await _abrir(tester, bastante);
    expect(find.textContaining('Pouca saída neste período'), findsNothing);
  });

  testWidgets('critério 47: venda cancelada não entra em Vendas', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(compraDe(id: 'c', dourado: 10, unitario: 300));
    await loja.salvar(vendaDe(id: 'v', quantidade: 3, compraUnitario: 300, cancelada: true, motivo: 'saiu'));
    await _abrir(tester, loja);
    expect(tester.widget<Text>(find.byKey(const Key('vendas-brincos|300-dourado'))).data, '0');
    expect(tester.widget<Text>(find.byKey(const Key('saldo-hoje-brincos|300-dourado'))).data, '10');
  });

  testWidgets('critério 48: saldo negativo aparece negativo', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(compraDe(id: 'c', dourado: 1, unitario: 300));
    await loja.salvar(vendaDe(id: 'v', quantidade: 1, compraUnitario: 300));
    await loja.salvar(compraDe(id: 'c', dourado: 0, prateado: 1, unitario: 300));
    await _abrir(tester, loja);
    expect(tester.widget<Text>(find.byKey(const Key('saldo-hoje-brincos|300-dourado'))).data, '-1');
  });

  testWidgets('critério 62: editar lista renomeia e acrescenta, sem apagar o que já tem lançamento', (tester) async {
    final loja = await lojaComGrupo(dourado: 1, prateado: 0);
    await _abrir(tester, loja);
    await tester.ensureVisible(find.text('Editar lista'));
    await tester.tap(find.text('Editar lista'));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('nome-brincos')), 'Argolas');
    await tester.pump();
    expect(loja.catalogo.categorias.first.nome, 'Argolas');
    expect(find.byKey(const Key('apagar-brincos')), findsNothing);
    await tester.enterText(find.byKey(const Key('nova-categoria')), 'Pulseiras');
    await tester.tap(find.text('Acrescentar'));
    await tester.pump();
    expect(loja.catalogo.categorias.map((categoria) => categoria.nome), contains('Pulseiras'));
  });
}

Future<void> _abrir(WidgetTester tester, MemoriaLivro loja) async {
  await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
  await tester.tap(find.byKey(const Key('tab-Movimentação')));
  await tester.pump();
}
