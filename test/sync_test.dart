import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/bomba.dart';
import 'support/livro.dart';

void main() {
  test('critério 68: duas vendas offline aparecem uma vez quando o sinal volta', () async {
    final mesa = Mesa();
    final lorena = MemoriaLivro(mesa: mesa, temRede: false, jaHouveDescarga: true);
    final elienaldo = MemoriaLivro(mesa: mesa, temRede: false, jaHouveDescarga: true);
    await lorena.salvar(vendaDe(id: 'venda-lorena', bruto: 1000, liquido: 1000));
    await elienaldo.salvar(vendaDe(id: 'venda-elienaldo', bruto: 2000, liquido: 2000));
    lorena.temRede = true;
    elienaldo.temRede = true;
    await lorena.sincronizar();
    await elienaldo.sincronizar();
    expect(lorena.lancamentos.map((item) => item.id).toList(), ['venda-elienaldo', 'venda-lorena']);
    expect(elienaldo.lancamentos.map((item) => item.id).toList(), ['venda-elienaldo', 'venda-lorena']);
    expect(lorena.lancamentos.map((item) => item.id).toSet(), hasLength(2));
  });

  test('critério 69: a última escrita manda o documento inteiro', () async {
    final mesa = Mesa();
    final lorena = MemoriaLivro(mesa: mesa, temRede: false, jaHouveDescarga: true);
    final elienaldo = MemoriaLivro(mesa: mesa, temRede: false, jaHouveDescarga: true);
    await lorena.salvar(vendaDe(id: 'mesmo', bruto: 10000, liquido: 10000, desconto: 0));
    await elienaldo.salvar(vendaDe(id: 'mesmo', bruto: 20000, liquido: 19500, desconto: 500));
    lorena.temRede = true;
    elienaldo.temRede = true;
    await lorena.sincronizar();
    await elienaldo.sincronizar();
    final ficou = lorena.lancamentos.single.toMap();
    final ultimo = elienaldo.lancamentos.single.toMap();
    expect(ficou, ultimo);
    expect(ficou['brutoCentavos'], 20000);
    expect(ficou['descontoCentavos'], 500);
  });

  testWidgets('critério 69: a tela não pede para escolher uma versão', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(vendaDe(id: 'mesmo', bruto: 20000, liquido: 19500, desconto: 500));
    await bomba(tester, store: loja);
    expect(find.textContaining('escolher uma versão'), findsNothing);
  });

  testWidgets('critérios 35 e 79: a recusa do servidor mantém a cópia neste celular', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true, temRede: false);
    await loja.salvar(vendaDe(id: 'recusada', bruto: 9664, liquido: 9664));
    loja.aplicarRecusa('recusada');
    expect(loja.contemId('recusada'), isTrue);
    await bomba(tester, store: loja);
    expect(find.text('Esta venda não ficou no servidor.'), findsOneWidget);
    expect(loja.sombra.single.id, 'recusada');
    expect(loja.vendas.single.cancelada, isFalse);
  });

  test('critério 64: snapshot de uma coleção só não completa a descarga', () {
    final loja = MemoriaLivro(jaHouveDescarga: false);
    loja.aplicarSnapshotColecao('compras', {}, vindoDoServidor: true);
    expect(loja.jaHouveDescarga, isFalse);
    loja.aplicarSnapshotColecao('vendas', {}, vindoDoServidor: true);
    expect(loja.jaHouveDescarga, isFalse);
    loja.aplicarSnapshotColecao('custos', {}, vindoDoServidor: true);
    expect(loja.jaHouveDescarga, isTrue);
  });

  test('critério 77: a sombra nova reidrata as três coleções e a antiga de lancamentos não', () async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(compraDe(id: 'c', dourado: 2));
    await loja.salvar(vendaDe(id: 'v'));
    await loja.salvar(
      Lancamento.custo(
        id: 'k',
        data: const DataCivil(2026, 12, 20),
        tipoDespesaId: 'frete',
        valorCentavos: 100,
      ),
    );
    final copia = loja.codificarCopia();
    final reaberto = MemoriaLivro();
    reaberto.decodificarCopia(copia);
    expect(reaberto.compras, hasLength(1));
    expect(reaberto.vendas, hasLength(1));

    final antiga = MemoriaLivro();
    antiga.decodificarCopia('{"docs":[{"id":"velho","doc":{"tipo":"compra","data":"2026-12-20","categorias":[]}}],"recusados":[]}');
    expect(antiga.lancamentos, isEmpty);
  });

  test('critério 33: o mesmo id deixa um documento', () async {
    final loja = MemoriaLivro(jaHouveDescarga: true, temRede: false);
    final venda = vendaDe(id: 'mesmo', liquido: 9664, bruto: 9664);
    await loja.salvar(venda);
    await loja.salvar(venda);
    expect(loja.lancamentos.where((item) => item.id == 'mesmo'), hasLength(1));
  });
}
