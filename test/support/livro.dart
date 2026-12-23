import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Lancamento compraDe({
  required String id,
  DataCivil data = const DataCivil(2026, 12, 20),
  String categoriaId = 'brincos',
  int unitario = 300,
  int dourado = 0,
  int prateado = 0,
  List<LinhaCompra>? linhas,
}) {
  return Lancamento.compra(
    id: id,
    data: data,
    linhas: linhas ??
        [
          LinhaCompra(
            categoriaId: categoriaId,
            valorUnitarioCentavos: unitario,
            qtdDourado: dourado,
            qtdPrateado: prateado,
          ),
        ],
  );
}

Lancamento vendaDe({
  required String id,
  DataCivil data = const DataCivil(2026, 12, 20),
  int bruto = 1000,
  int desconto = 0,
  int taxaBps = 0,
  int? taxa,
  int? liquido,
  String forma = 'Dinheiro',
  String categoriaId = 'brincos',
  int compraUnitario = 300,
  int vendaUnitario = 1000,
  int quantidade = 1,
  String acabamento = 'dourado',
  List<ItemVenda>? itens,
  bool cancelada = false,
  String motivo = '',
}) {
  final taxaCentavos = taxa ?? 0;
  return Lancamento.venda(
    id: id,
    data: data,
    brutoCentavos: bruto,
    descontoCentavos: desconto,
    taxaBps: taxaBps,
    taxaCentavos: taxaCentavos,
    liquidoCentavos: liquido ?? (bruto - desconto - taxaCentavos),
    forma: forma,
    cancelada: cancelada,
    motivoCancelamento: motivo,
    itens: itens ??
        [
          ItemVenda(
            categoriaId: categoriaId,
            valorCompraUnitarioCentavos: compraUnitario,
            acabamento: acabamento,
            quantidade: quantidade,
            valorVendaUnitarioCentavos: vendaUnitario,
          ),
        ],
  );
}

Future<MemoriaLivro> lojaComGrupo({
  int dourado = 3,
  int prateado = 2,
  int unitario = 300,
  String categoriaId = 'brincos',
}) async {
  final loja = MemoriaLivro(jaHouveDescarga: true);
  await loja.salvar(
    compraDe(
      id: 'estoque',
      categoriaId: categoriaId,
      unitario: unitario,
      dourado: dourado,
      prateado: prateado,
    ),
  );
  return loja;
}

Future<void> escolherGrupo(WidgetTester tester, {int peca = 0, String chave = 'brincos|300'}) async {
  final botao = find.byKey(Key('peca-grupo-$peca'));
  await tester.ensureVisible(botao);
  await tester.pumpAndSettle();
  await tester.tap(botao);
  await tester.pumpAndSettle();
  final itens = find.byWidgetPredicate(
    (widget) => widget is DropdownMenuItem<String> && widget.value == chave,
  );
  expect(itens, findsWidgets);
  await tester.tap(itens.last);
  await tester.pumpAndSettle();
}

Future<void> escolherForma(WidgetTester tester, String nome) async {
  await tester.ensureVisible(find.byKey(const Key('forma')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('forma')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(nome).last);
  await tester.pumpAndSettle();
}

Future<void> preencherLote(
  WidgetTester tester, {
  int indice = 0,
  String busca = 'Brincos',
  String categoriaId = 'brincos',
  String unitario = '3,00',
  int dourado = 0,
  int prateado = 0,
}) async {
  await tester.enterText(find.byKey(Key('lote-busca-$indice')), busca);
  await tester.pump();
  await tester.tap(find.byKey(Key('lote-opcao-$indice-$categoriaId')));
  await tester.pump();
  await tester.enterText(find.byKey(Key('lote-unitario-$indice')), unitario);
  await tester.pump();
  for (var i = 0; i < dourado; i++) {
    await tester.ensureVisible(find.byKey(Key('compra-mais-$indice-dourado')));
    await tester.tap(find.byKey(Key('compra-mais-$indice-dourado')));
    await tester.pump();
  }
  for (var i = 0; i < prateado; i++) {
    await tester.ensureVisible(find.byKey(Key('compra-mais-$indice-prateado')));
    await tester.tap(find.byKey(Key('compra-mais-$indice-prateado')));
    await tester.pump();
  }
}
