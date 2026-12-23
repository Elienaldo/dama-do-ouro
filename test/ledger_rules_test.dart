import 'dart:io';

import 'package:dama_do_ouro/domain/catalogo.dart';
import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/dinheiro.dart';
import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/domain/ledger_rules.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/livro.dart';

void main() {
  test('critério 2: a busca ignora maiúsculas e só oferece criar quando não encontra', () {
    const catalogo = Catalogo.inicial;
    expect(
      LedgerRules.buscarTipos(catalogo, 'brin').map((item) => item.nome),
      ['Brincos'],
    );
    expect(LedgerRules.oferecerCriarTipo(catalogo, 'brin'), isFalse);
    expect(LedgerRules.buscarTipos(catalogo, 'Colar'), isEmpty);
    expect(LedgerRules.oferecerCriarTipo(catalogo, 'Colar'), isTrue);
    expect(LedgerRules.oferecerCriarTipo(catalogo, '  '), isFalse);
  });

  test('critérios 3, 8 e 9: dois preços do mesmo tipo somam cada um no seu grupo', () async {
    final loja = await lojaComGrupo(dourado: 70, prateado: 50, unitario: 300);
    await loja.salvar(
      compraDe(id: 'c2', unitario: 200, dourado: 10, prateado: 4),
    );
    await loja.salvar(
      compraDe(id: 'c3', unitario: 300, dourado: 5, prateado: 1),
    );
    expect(LedgerRules.saldoGrupo(loja.lancamentos, 'brincos', 300, 'dourado'), 75);
    expect(LedgerRules.saldoGrupo(loja.lancamentos, 'brincos', 300, 'prateado'), 51);
    expect(LedgerRules.saldoGrupo(loja.lancamentos, 'brincos', 200, 'dourado'), 10);
    expect(LedgerRules.gruposDisponiveis(loja.lancamentos), hasLength(2));
    final mapa = loja.lancamentos.firstWhere((item) => item.id == 'estoque').toMap();
    final linhas = mapa['linhas']! as List;
    expect((linhas.single as Map)['valorUnitarioCentavos'], 300);
    expect((linhas.single as Map)['qtdTotal'], 120);
    expect((linhas.single as Map).containsKey('loteId'), isFalse);
  });

  test('critério 7: lote sem tipo, unitário 0 ou quantidade 0 não grava', () {
    expect(
      LedgerRules.recusaCompra(const [
        LinhaCompra(categoriaId: '', valorUnitarioCentavos: 300, qtdDourado: 1, qtdPrateado: 0),
      ]),
      'Preencha tipo, valor unitário e quantidades em cada lote.',
    );
    expect(
      LedgerRules.recusaCompra(const [
        LinhaCompra(categoriaId: 'brincos', valorUnitarioCentavos: 0, qtdDourado: 1, qtdPrateado: 0),
      ]),
      'Preencha tipo, valor unitário e quantidades em cada lote.',
    );
    expect(
      LedgerRules.recusaCompra(const [
        LinhaCompra(categoriaId: 'brincos', valorUnitarioCentavos: 300, qtdDourado: 0, qtdPrateado: 0),
      ]),
      'Preencha tipo, valor unitário e quantidades em cada lote.',
    );
    expect(
      LedgerRules.recusaCompra(const [
        LinhaCompra(categoriaId: 'brincos', valorUnitarioCentavos: 300, qtdDourado: 70, qtdPrateado: 50),
      ]),
      isNull,
    );
  });

  test('critério 19: + e − andam de 1 e não atravessam o estoque do grupo', () {
    final sobe = LedgerRules.passo(estoque: 3, quantidade: 1, delta: 1, houveDescarga: true);
    expect(sobe.quantidade, 2);
    final desce = LedgerRules.passo(estoque: 3, quantidade: 1, delta: -1, houveDescarga: true);
    expect(desce.quantidade, 0);
    final teto = LedgerRules.passo(estoque: 3, quantidade: 3, delta: 1, houveDescarga: true);
    expect(teto.quantidade, 3);
    final negativo = LedgerRules.passo(estoque: -2, quantidade: 0, delta: 1, houveDescarga: true);
    expect(negativo.quantidade, 0);
    expect(negativo.aviso, 'Estoque zerado');
  });

  test('critério 23: a tabela da maquininha e a recusa de outra forma', () {
    expect(formasPagamento.map((forma) => forma.nome).toList(), [
      'Dinheiro',
      'Pix',
      'Débito',
      'Crédito à vista',
      'Crédito 2x',
      'Crédito 3x',
      'Crédito 4x',
    ]);
    expect(formasPagamento.map((forma) => forma.taxaBps).toList(), [0, 49, 143, 336, 738, 897, 963]);
    expect(formaPorNome('Crédito 5x'), isNull);
  });

  test('critérios 17, 26 e 36: o bruto multiplica unitário e a taxa incide no bruto', () {
    expect(LedgerRules.brutoDosItens(const [
      ItemVenda(
        categoriaId: 'brincos',
        valorCompraUnitarioCentavos: 300,
        acabamento: 'dourado',
        quantidade: 2,
        valorVendaUnitarioCentavos: 800,
      ),
    ]), 1600);
    final vista = LedgerRules.contaVenda(
      brutoCentavos: 10000,
      descontoCentavos: 1000,
      taxaBps: 336,
      pecas: 1,
      forma: 'Crédito à vista',
    );
    expect(vista.taxaCentavos, 336);
    expect(vista.liquidoCentavos, 8664);
    final pix = LedgerRules.contaVenda(
      brutoCentavos: 1000,
      descontoCentavos: 0,
      taxaBps: 49,
      pecas: 1,
      forma: 'Pix',
    );
    expect(pix.taxaCentavos, 5);
  });

  test('critério 24: o item grava o grupo e não grava loteId', () {
    final item = const ItemVenda(
      categoriaId: 'brincos',
      valorCompraUnitarioCentavos: 300,
      acabamento: 'dourado',
      quantidade: 2,
      valorVendaUnitarioCentavos: 800,
    );
    expect(item.toMap().keys, [
      'categoriaId',
      'valorCompraUnitarioCentavos',
      'acabamento',
      'quantidade',
      'valorVendaUnitarioCentavos',
    ]);
    expect(item.toMap().containsKey('loteId'), isFalse);
  });

  test('critérios 25 e 47: a venda abate o saldo geral e a cancelada não conta', () async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(compraDe(id: 'a', unitario: 300, dourado: 10, prateado: 0));
    await loja.salvar(compraDe(id: 'b', unitario: 300, dourado: 5, prateado: 0));
    await loja.salvar(vendaDe(id: 'v', quantidade: 3, compraUnitario: 300, bruto: 2400, vendaUnitario: 800));
    expect(LedgerRules.saldoGrupo(loja.lancamentos, 'brincos', 300, 'dourado'), 12);
    await loja.salvar(
      vendaDe(
        id: 'c',
        quantidade: 4,
        compraUnitario: 300,
        bruto: 3200,
        vendaUnitario: 800,
        cancelada: true,
        motivo: 'Cliente desistiu',
      ),
    );
    expect(LedgerRules.saldoGrupo(loja.lancamentos, 'brincos', 300, 'dourado'), 12);
  });

  test('critério 29 e 39: a correção devolve o saldo da própria venda', () async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(compraDe(id: 'c', dourado: 10, prateado: 0, unitario: 300));
    await loja.salvar(vendaDe(id: 'v', quantidade: 3, compraUnitario: 300, bruto: 2400, vendaUnitario: 800));
    expect(
      LedgerRules.saldoGrupo(loja.lancamentos, 'brincos', 300, 'dourado', ignorarVendaId: 'v'),
      10,
    );
    expect(
      LedgerRules.recusaSaldoVenda(
        lancamentos: loja.lancamentos,
        itens: [
          const ItemVenda(
            categoriaId: 'brincos',
            valorCompraUnitarioCentavos: 300,
            acabamento: 'dourado',
            quantidade: 8,
            valorVendaUnitarioCentavos: 800,
          ),
        ],
        ignorarVendaId: 'v',
      ),
      isNull,
    );
    expect(
      LedgerRules.recusaSaldoVenda(
        lancamentos: loja.lancamentos,
        itens: [
          const ItemVenda(
            categoriaId: 'brincos',
            valorCompraUnitarioCentavos: 300,
            acabamento: 'dourado',
            quantidade: 11,
            valorVendaUnitarioCentavos: 800,
          ),
        ],
        ignorarVendaId: 'v',
      ),
      isNotNull,
    );
  });

  test('critério 38: a margem é unitário de venda menos unitário de compra', () {
    expect(
      LedgerRules.margemPeca(valorVendaUnitarioCentavos: 800, valorCompraUnitarioCentavos: 300),
      500,
    );
  });

  test('critérios 45, 46 e 50: movimento, pouca saída e compra multiplicam a quantidade', () {
    final movimento = LedgerRules.movimento(
      lancamentos: [
        compraDe(id: 'c', dourado: 120, prateado: 80, unitario: 300),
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
          vendaUnitario: 800,
        ),
      ],
      categoriaId: 'brincos',
      valorCompraUnitarioCentavos: 300,
      intervalo: const Intervalo(DataCivil(2026, 12, 16), DataCivil(2026, 12, 31)),
      hoje: const DataCivil(2026, 12, 20),
    );
    expect(movimento.dourado.saldoFinal, 90);
    expect(movimento.prateado.saldoFinal, 65);
    expect(movimento.dourado.saldoFinal + movimento.prateado.saldoFinal, 155);
    expect(movimento.valorComprasCentavos, 60000);

    final pouca = LedgerRules.movimento(
      lancamentos: [
        compraDe(id: 'c', dourado: 10, prateado: 0, unitario: 300),
        vendaDe(id: 'v', quantidade: 1, compraUnitario: 300),
      ],
      categoriaId: 'brincos',
      valorCompraUnitarioCentavos: 300,
      intervalo: const Intervalo(DataCivil(2026, 12, 16), DataCivil(2026, 12, 31)),
      hoje: const DataCivil(2026, 12, 20),
    );
    expect(pouca.poucaSaida, isTrue);
    final bastante = LedgerRules.movimento(
      lancamentos: [
        compraDe(id: 'c', dourado: 10, prateado: 0, unitario: 300),
        vendaDe(id: 'v', quantidade: 2, compraUnitario: 300),
      ],
      categoriaId: 'brincos',
      valorCompraUnitarioCentavos: 300,
      intervalo: const Intervalo(DataCivil(2026, 12, 16), DataCivil(2026, 12, 31)),
      hoje: const DataCivil(2026, 12, 20),
    );
    expect(bastante.poucaSaida, isFalse);
  });

  test('critérios 50, 51 e 52: caixa, lucro real e repartição pelo lucro real', () {
    final totais = LedgerRules.totaisDoPeriodo(
      [
        vendaDe(id: 'v1', bruto: 300000, liquido: 300000, quantidade: 1, compraUnitario: 80000, vendaUnitario: 300000),
        compraDe(id: 'c1', unitario: 300, dourado: 200, prateado: 0),
        Lancamento.custo(
          id: 'k1',
          data: const DataCivil(2026, 12, 20),
          tipoDespesaId: 'frete',
          valorCentavos: 40000,
        ),
        vendaDe(id: 'vx', bruto: 1000, liquido: 1000, cancelada: true, motivo: 'saiu'),
      ],
      const Intervalo(DataCivil(2026, 12, 1), DataCivil(2026, 12, 31)),
    );
    expect(totais.vendasLiquidasCentavos, 300000);
    expect(totais.comprasCentavos, 60000);
    expect(totais.caixaCentavos, 200000);
    final lucro = LedgerRules.totaisDoPeriodo(
      [
        vendaDe(
          id: 'v',
          bruto: 300000,
          liquido: 300000,
          itens: const [
            ItemVenda(
              categoriaId: 'brincos',
              valorCompraUnitarioCentavos: 80000,
              acabamento: 'dourado',
              quantidade: 1,
              valorVendaUnitarioCentavos: 300000,
            ),
          ],
        ),
        Lancamento.custo(
          id: 'k',
          data: const DataCivil(2026, 12, 20),
          tipoDespesaId: 'frete',
          valorCentavos: 40000,
        ),
      ],
      const Intervalo(DataCivil(2026, 12, 1), DataCivil(2026, 12, 31)),
    );
    expect(lucro.custoPecasCentavos, 80000);
    expect(lucro.lucroRealCentavos, 180000);
    final dist = LedgerRules.distribuir(
      lucroCentavos: 10000,
      gravada: const Reparticao(investir: 50, reservar: 30, retirar: 20),
    );
    expect(dist.investirCentavos, 5000);
    expect(dist.reservarCentavos, 3000);
    expect(dist.retirarCentavos, 2000);
    final caixaZero = LedgerRules.totaisDoPeriodo(
      [
        vendaDe(id: 'v', bruto: 10000, liquido: 10000, compraUnitario: 0, vendaUnitario: 10000),
        compraDe(id: 'c', unitario: 10000, dourado: 1, prateado: 0),
      ],
      const Intervalo(DataCivil(2026, 12, 1), DataCivil(2026, 12, 31)),
    );
    expect(caixaZero.caixaCentavos, 0);
    expect(caixaZero.lucroRealCentavos, 10000);
    final reparte = LedgerRules.distribuir(
      lucroCentavos: caixaZero.lucroRealCentavos,
      gravada: const Reparticao(investir: 50, reservar: 30, retirar: 20),
    );
    expect(reparte.investirCentavos, 5000);
  });

  test('o salvar soma duas peças do mesmo grupo antes de conferir o saldo', () {
    final recusa = LedgerRules.recusaSaldoVenda(
      lancamentos: [
        compraDe(id: 'c', dourado: 5, unitario: 300),
      ],
      itens: const [
        ItemVenda(
          categoriaId: 'brincos',
          valorCompraUnitarioCentavos: 300,
          acabamento: 'dourado',
          quantidade: 3,
          valorVendaUnitarioCentavos: 800,
        ),
        ItemVenda(
          categoriaId: 'brincos',
          valorCompraUnitarioCentavos: 300,
          acabamento: 'dourado',
          quantidade: 3,
          valorVendaUnitarioCentavos: 800,
        ),
      ],
    );
    expect(recusa, isNotNull);
  });

  test('apagar a última compra deixa o grupo visível com saldo negativo', () async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(compraDe(id: 'c', dourado: 2, unitario: 300));
    await loja.salvar(vendaDe(id: 'v', quantidade: 2, compraUnitario: 300));
    await loja.apagar('c');
    expect(LedgerRules.gruposDisponiveis(loja.lancamentos), isNotEmpty);
    expect(LedgerRules.saldoGrupo(loja.lancamentos, 'brincos', 300, 'dourado'), -2);
  });

  test('critério 53: cancelar sem motivo é recusado', () {
    final venda = vendaDe(id: 'v');
    expect(LedgerRules.recusaCancelamento(venda: venda, motivo: '  '), 'Informe o motivo do cancelamento.');
    expect(LedgerRules.recusaCancelamento(venda: venda, motivo: 'Cliente desistiu'), isNull);
  });

  test('critério 21/34: salvar não chama transação', () async {
    final loja = await lojaComGrupo();
    await loja.salvar(vendaDe(id: 'v'));
    expect(loja.transacoes, 0);
    expect(loja.sets, 2);
    final fontes = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((arquivo) => arquivo.path.endsWith('.dart'));
    for (final arquivo in fontes) {
      expect(arquivo.readAsStringSync().contains('runTransaction'), isFalse, reason: arquivo.path);
    }
  });

  test('critério 12: 90, 90,00 e 90.00 são 9000 centavos', () {
    expect(centavosDeTexto('90,00'), 9000);
    expect(centavosDeTexto('90'), 9000);
    expect(centavosDeTexto('90.00'), 9000);
  });
}
