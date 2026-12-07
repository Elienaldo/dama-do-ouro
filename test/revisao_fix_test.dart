import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/domain/ledger_rules.dart';
import 'package:dama_do_ouro/store/gerador_de_ids.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';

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
    await loja.salvar(_venda('mesmo', 10000));
    loja.aplicarSnapshotRemoto({
      'mesmo': _venda('mesmo', 20000),
    }, vindoDoServidor: true);
    expect(loja.lancamentos.single.brutoCentavos, 10000);
    loja.confirmarNoServidor('mesmo');
    loja.aplicarSnapshotRemoto({
      'mesmo': _venda('mesmo', 20000),
    }, vindoDoServidor: true);
    expect(loja.lancamentos.single.brutoCentavos, 20000);
    expect(loja.sujoId('mesmo'), isFalse);
  });

  test('um envio antigo não limpa a gravação mais nova', () async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    final primeira = _venda('mesmo', 10000);
    final maisNova = _venda('mesmo', 15000);
    await loja.salvar(primeira);
    await loja.salvar(maisNova);
    loja.confirmarNoServidor('mesmo', primeira);
    loja.aplicarSnapshotRemoto({'mesmo': _venda('mesmo', 20000)}, vindoDoServidor: true);
    expect(loja.lancamentos.single.brutoCentavos, 15000);
    expect(loja.sujoId('mesmo'), isTrue);
  });

  test('snapshot incompleto não apaga a cópia, e a recusa sobrevive ao reinício', () async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(_venda('local', 5000));
    loja.confirmarNoServidor('local');
    loja.aplicarSnapshotRemoto({}, vindoDoServidor: false);
    expect(loja.contemId('local'), isTrue);

    await loja.salvar(_venda('recusada', 7000));
    loja.aplicarRecusa('recusada');
    final copia = loja.codificarCopia();
    final reaberto = MemoriaLivro();
    reaberto.decodificarCopia(copia);
    reaberto.aplicarSnapshotRemoto({}, vindoDoServidor: true);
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
    await tester.enterText(find.byKey(const Key('data-compra')), '2026-02-31');
    await tester.enterText(find.byKey(const Key('valor-brincos')), '10,00');
    await tester.ensureVisible(find.byKey(const Key('compra-mais-brincos-dourado')));
    await tester.tap(find.byKey(const Key('compra-mais-brincos-dourado')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('salvar-compra')));
    await tester.tap(find.byKey(const Key('salvar-compra')));
    await tester.pump();
    expect(find.text('Data inválida.'), findsOneWidget);
    expect(loja.lancamentos.where((item) => item.tipo == 'compra'), isEmpty);
  });

  testWidgets('correção com data impossível mostra Data inválida.', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(_venda('venda', 8000, data: const DataCivil(2026, 12, 16)));
    await bomba(tester, store: loja, agora: () => DateTime(2026, 12, 20, 12));
    await tester.tap(find.byKey(const Key('tab-Período')));
    await tester.pump();
    await tester.ensureVisible(find.text('Corrigir'));
    await tester.tap(find.text('Corrigir'));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('data-venda')), '2026-02-31');
    await tester.ensureVisible(find.byKey(const Key('salvar-venda')));
    await tester.tap(find.byKey(const Key('salvar-venda')));
    await tester.pump();
    expect(find.text('Data inválida.'), findsOneWidget);
    expect(loja.lancamentos.single.data, const DataCivil(2026, 12, 16));
  });
}

Lancamento _venda(String id, int bruto, {DataCivil data = const DataCivil(2026, 12, 20)}) {
  return Lancamento.venda(
    id: id,
    data: data,
    brutoCentavos: bruto,
    descontoCentavos: 0,
    taxaBps: 0,
    taxaCentavos: 0,
    liquidoCentavos: bruto,
    forma: 'Dinheiro',
    itens: const [ItemVenda(categoriaId: 'brincos', acabamento: 'dourado', quantidade: 1)],
  );
}
