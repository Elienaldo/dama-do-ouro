import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/domain/ledger_rules.dart';
import 'package:dama_do_ouro/store/gerador_de_ids.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:dama_do_ouro/ui/venda_tela.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';
import 'support/livro.dart';

void main() {
  test('dois aparelhos e um reinício não repetem o id', () {
    final lorena = <String, Object?>{};
    final elienaldo = <String, Object?>{};
    final primeira = GeradorDeIds.abrir(lorena, aleatorio: () => 'cel-lorena');
    final outro = GeradorDeIds.abrir(elienaldo, aleatorio: () => 'cel-elienaldo');
    final idLorena = primeira.proximo();
    final idElienaldo = outro.proximo();
    expect(idLorena, 'cel-lorena-1');
    expect(idElienaldo, 'cel-elienaldo-1');
    expect(idLorena, isNot(idElienaldo));
    final deNovo = GeradorDeIds.abrir(lorena, aleatorio: () => 'cel-outro');
    expect(deNovo.proximo(), 'cel-lorena-2');
  });

  test('o sucesso do set deixa o snapshot do outro celular valer', () async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(vendaDe(id: 'mesmo', bruto: 10000, liquido: 10000));
    loja.aplicarSnapshotRemoto({
      'mesmo': vendaDe(id: 'mesmo', bruto: 20000, liquido: 20000),
    }, vindoDoServidor: true);
    expect(loja.lancamentos.single.brutoCentavos, 10000);
    loja.confirmarNoServidor('mesmo');
    loja.aplicarSnapshotRemoto({
      'mesmo': vendaDe(id: 'mesmo', bruto: 20000, liquido: 20000),
    }, vindoDoServidor: true);
    expect(loja.lancamentos.single.brutoCentavos, 20000);
    expect(loja.sujoId('mesmo'), isFalse);
  });

  test('um envio antigo não limpa a gravação mais nova', () async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    final primeira = vendaDe(id: 'mesmo', bruto: 10000, liquido: 10000);
    final maisNova = vendaDe(id: 'mesmo', bruto: 15000, liquido: 15000);
    await loja.salvar(primeira);
    await loja.salvar(maisNova);
    loja.confirmarNoServidor('mesmo', primeira);
    loja.aplicarSnapshotRemoto({'mesmo': vendaDe(id: 'mesmo', bruto: 20000, liquido: 20000)}, vindoDoServidor: true);
    expect(loja.lancamentos.single.brutoCentavos, 15000);
    expect(loja.sujoId('mesmo'), isTrue);
  });

  test('snapshot incompleto não apaga a cópia, e a recusa sobrevive ao reinício', () async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(vendaDe(id: 'local', bruto: 5000, liquido: 5000));
    loja.confirmarNoServidor('local');
    loja.aplicarSnapshotColecao('vendas', {}, vindoDoServidor: false);
    expect(loja.contemId('local'), isTrue);

    await loja.salvar(vendaDe(id: 'recusada', bruto: 7000, liquido: 7000));
    loja.aplicarRecusa('recusada');
    final copia = loja.codificarCopia();
    final reaberto = MemoriaLivro();
    reaberto.decodificarCopia(copia);
    reaberto.aplicarSnapshotColecao('vendas', {}, vindoDoServidor: true);
    expect(reaberto.contemId('recusada'), isTrue);
    expect(reaberto.lancamentos.singleWhere((item) => item.id == 'recusada').brutoCentavos, 7000);
  });

  test('31 de fevereiro não é data, e 50/30/20 de 3 centavos soma 3', () {
    expect(DataCivil.analisar('2026-02-31'), isNull);
    expect(DataCivil.analisar('2026-02-29'), isNull);
    expect(DataCivil.analisar('2026-02-28')?.iso, '2026-02-28');
    expect(DataCivil.analisar('2024-02-29')?.iso, '2024-02-29');
    final partes = LedgerRules.distribuir(
      lucroCentavos: 3,
      gravada: const Reparticao(investir: 50, reservar: 30, retirar: 20),
    );
    expect(partes.investirCentavos, 2);
    expect(partes.reservarCentavos, 1);
    expect(partes.retirarCentavos, 0);
    expect(partes.investirCentavos + partes.reservarCentavos + partes.retirarCentavos, 3);
  });

  testWidgets('salvar recusa 31 de fevereiro', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Custo')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('tipo-frete')));
    await tester.enterText(find.byKey(const Key('custo-data')), '2026-02-31');
    await tester.enterText(find.byKey(const Key('custo-valor')), '180,00');
    await tester.ensureVisible(find.byKey(const Key('salvar-custo')));
    await tester.tap(find.byKey(const Key('salvar-custo')));
    await tester.pump();
    expect(find.text('Data inválida.'), findsOneWidget);
    expect(loja.lancamentos.where((item) => item.tipo == 'custo'), isEmpty);
  });

  testWidgets('compra com data impossível mostra Data inválida.', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Compra')));
    await tester.pump();
    await preencherLote(tester, dourado: 1, prateado: 0);
    await tester.enterText(find.byKey(const Key('data-compra')), '2026-02-31');
    await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('salvar-compra')));
    await tester.pump();
    expect(find.text('Data inválida.'), findsOneWidget);
    expect(loja.lancamentos.where((item) => item.tipo == 'compra'), isEmpty);
  });

  testWidgets('correção com data impossível mostra Data inválida.', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(compraDe(id: 'c', dourado: 2));
    await loja.salvar(vendaDe(id: 'venda', data: const DataCivil(2026, 12, 20), bruto: 8000, liquido: 8000));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Lucro')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('corrigir-venda')));
    await tester.tap(find.byKey(const Key('corrigir-venda')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('data-venda')), '2026-02-31');
    await tester.state<VendaTelaState>(find.byType(VendaTela)).salvar();
    await tester.pump();
    await tester.pump();
    expect(find.text('Data inválida.'), findsOneWidget);
    expect(loja.lancamentos.singleWhere((item) => item.id == 'venda').data, const DataCivil(2026, 12, 20));
  });

  test('critério 76: custo corrigido grava o mesmo id', () async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(
      Lancamento.custo(
        id: 'gasto',
        data: const DataCivil(2026, 12, 20),
        tipoDespesaId: 'frete',
        valorCentavos: 100,
      ),
    );
    await loja.salvar(
      Lancamento.custo(
        id: 'gasto',
        data: const DataCivil(2026, 12, 20),
        tipoDespesaId: 'frete',
        valorCentavos: 250,
      ),
    );
    expect(loja.custos, hasLength(1));
    expect(loja.custos.single.valorCentavos, 250);
    expect(loja.custos.single.toMap().containsKey('tipo'), isFalse);
  });
}
