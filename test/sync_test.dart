import 'package:dama_do_ouro/domain/data_civil.dart';
import 'package:dama_do_ouro/domain/lancamento.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/bomba.dart';

void main() {
  test('critério 40: duas vendas offline aparecem uma vez quando o sinal volta', () async {
    final mesa = Mesa();
    final lorena = MemoriaLivro(mesa: mesa, temRede: false, jaHouveDescarga: true);
    final elienaldo = MemoriaLivro(mesa: mesa, temRede: false, jaHouveDescarga: true);
    await lorena.salvar(_venda('venda-lorena', 1000));
    await elienaldo.salvar(_venda('venda-elienaldo', 2000));
    lorena.temRede = true;
    elienaldo.temRede = true;
    await lorena.sincronizar();
    await elienaldo.sincronizar();
    expect(lorena.lancamentos.map((item) => item.id).toList(), ['venda-elienaldo', 'venda-lorena']);
    expect(elienaldo.lancamentos.map((item) => item.id).toList(), ['venda-elienaldo', 'venda-lorena']);
    expect(lorena.lancamentos.map((item) => item.id).toSet(), hasLength(2));
  });

  test('critério 41: a última escrita manda o documento inteiro', () async {
    final mesa = Mesa();
    final lorena = MemoriaLivro(mesa: mesa, temRede: false, jaHouveDescarga: true);
    final elienaldo = MemoriaLivro(mesa: mesa, temRede: false, jaHouveDescarga: true);
    await lorena.salvar(_venda('mesmo', 10000, desconto: 0));
    await elienaldo.salvar(_venda('mesmo', 20000, desconto: 500));
    lorena.temRede = true;
    elienaldo.temRede = true;
    await lorena.sincronizar();
    await elienaldo.sincronizar();
    final ficou = lorena.lancamentos.single.toMap();
    final ultimo = elienaldo.lancamentos.single.toMap();
    expect(ficou, ultimo);
    expect(ficou['brutoCentavos'], 20000);
    expect(ficou['descontoCentavos'], 500);
    expect(ficou.containsKey('brutoDeLorena'), isFalse);
  });

  testWidgets('critério 41: a tela não pede para escolher uma versão', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    await loja.salvar(_venda('mesmo', 20000, desconto: 500));
    await bomba(tester, store: loja);
    expect(find.textContaining('Escolher'), findsNothing);
    expect(find.textContaining('escolher uma versão'), findsNothing);
  });

  testWidgets('critério 53: a recusa do servidor mantém a cópia neste celular', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true, temRede: false);
    await loja.salvar(_venda('recusada', 9664));
    loja.aplicarRecusa('recusada');
    expect(loja.contemId('recusada'), isTrue);
    await bomba(tester, store: loja);
    expect(find.text('Esta venda não ficou no servidor.'), findsOneWidget);
    expect(loja.sombra.single.id, 'recusada');
  });
}

Lancamento _venda(String id, int bruto, {int desconto = 0}) {
  final taxa = 0;
  return Lancamento.venda(
    id: id,
    data: const DataCivil(2026, 12, 20),
    brutoCentavos: bruto,
    descontoCentavos: desconto,
    taxaBps: 0,
    taxaCentavos: taxa,
    liquidoCentavos: bruto - desconto - taxa,
    forma: 'Dinheiro',
    itens: const [ItemVenda(categoriaId: 'brincos', acabamento: 'dourado', quantidade: 1)],
  );
}
