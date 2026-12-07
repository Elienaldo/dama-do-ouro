import 'catalogo.dart';
import 'data_civil.dart';
import 'dinheiro.dart';
import 'lancamento.dart';

class PassoQuantidade {
  const PassoQuantidade({
    required this.quantidade,
    required this.maisLigado,
    this.aviso,
  });

  final int quantidade;
  final bool maisLigado;
  final String? aviso;
}

class ContaVenda {
  const ContaVenda({
    required this.brutoCentavos,
    required this.descontoCentavos,
    required this.taxaBps,
    required this.taxaCentavos,
    required this.liquidoCentavos,
    this.recusa,
  });

  final int brutoCentavos;
  final int descontoCentavos;
  final int taxaBps;
  final int taxaCentavos;
  final int liquidoCentavos;
  final String? recusa;

  bool get podeGravar => recusa == null;
}

class ResumoDia {
  const ResumoDia({
    required this.vendas,
    required this.pecas,
    required this.liquidasCentavos,
    required this.lancamentos,
  });

  final int vendas;
  final int pecas;
  final int liquidasCentavos;
  final List<Lancamento> lancamentos;
}

class TotaisPeriodo {
  const TotaisPeriodo({
    required this.vendasLiquidasCentavos,
    required this.despesasCentavos,
    required this.comprasCentavos,
    required this.lucroCentavos,
    required this.semLancamento,
  });

  final int vendasLiquidasCentavos;
  final int despesasCentavos;
  final int comprasCentavos;
  final int lucroCentavos;
  final bool semLancamento;
}

class Distribuicao {
  const Distribuicao({
    required this.investirCentavos,
    required this.reservarCentavos,
    required this.retirarCentavos,
    this.aviso,
  });

  final int investirCentavos;
  final int reservarCentavos;
  final int retirarCentavos;
  final String? aviso;
}

class MovimentoAcabamento {
  const MovimentoAcabamento({
    required this.vendas,
    required this.compras,
    required this.saldoFinal,
    required this.saldoHoje,
  });

  final int vendas;
  final int compras;
  final int saldoFinal;
  final int saldoHoje;

  int get totalVendasOuCompras => vendas;
}

class MovimentoCategoria {
  const MovimentoCategoria({
    required this.categoriaId,
    required this.dourado,
    required this.prateado,
    required this.valorComprasCentavos,
  });

  final String categoriaId;
  final MovimentoAcabamento dourado;
  final MovimentoAcabamento prateado;
  final int valorComprasCentavos;

  int get vendas => dourado.vendas + prateado.vendas;
  int get compras => dourado.compras + prateado.compras;

  bool get poucaSaida => compras > 0 && vendas * 5 < compras;
}

class LedgerRules {
  const LedgerRules._();

  static const fraseEstoqueZerado = 'Estoque zerado';
  static const fraseSoTemUm = 'Só tem 1 em estoque. Dá para vender até 1.';
  static const fraseConferirVenda = 'Confira as peças, o valor e os descontos.';
  static const fraseVendaSalva = 'Venda salva. Próxima venda aberta.';
  static const fraseCompraIncompleta = 'Preencha peças e valor em cada categoria comprada.';
  static const fraseCompraSalva = 'Compra registrada.';
  static const fraseCustoInvalido = 'Informe o valor da despesa.';
  static const fraseCustoSalvo = 'Custo registrado.';
  static const fraseDatas = 'Confira a ordem das datas.';
  static const fraseSemLucro = 'Sem lucro disponível para distribuir.';
  static const frasePercentuais = 'Os três percentuais precisam somar 100.';
  static const fraseDefinaReparticao = 'Defina investir, reservar e tirar.';
  static const fraseSemDescarga =
      'Sem descarga ainda. O número pode não ser o da mesa. Não lance de novo uma compra que já está no outro celular.';
  static const fraseRecusaServidor = 'Esta venda não ficou no servidor.';
  static const fraseFalhaLocal = 'Não foi possível salvar neste celular.';
  static const fraseApagar = 'Apagar este lançamento? Não tem como desfazer.';
  static const fraseVersao = 'Tem versão nova.';
  static const fraseSemInternet = 'Precisa de internet nesta primeira vez.';
  static const fraseCustoNaData = 'O valor integral entra na quinzena desta data.';
  static const fraseData = 'Confira a data.';
  static const frasePoucaSaida = 'Pouca saída no intervalo.';

  static PassoQuantidade passo({
    required int estoque,
    required int quantidade,
    required int delta,
    required bool houveDescarga,
  }) {
    if (delta < 0) {
      final proxima = quantidade + delta < 0 ? 0 : quantidade + delta;
      return PassoQuantidade(
        quantidade: proxima,
        maisLigado: _maisLigado(estoque, proxima, houveDescarga),
      );
    }
    if (delta > 0 && quantidade >= estoque) {
      if (!houveDescarga && estoque <= 0) {
        return const PassoQuantidade(quantidade: 0, maisLigado: false);
      }
      final aviso = estoque <= 0
          ? fraseEstoqueZerado
          : (estoque == 1 ? fraseSoTemUm : null);
      return PassoQuantidade(quantidade: quantidade, maisLigado: false, aviso: aviso);
    }
    final proxima = quantidade + delta;
    return PassoQuantidade(
      quantidade: proxima,
      maisLigado: _maisLigado(estoque, proxima, houveDescarga),
    );
  }

  static bool _maisLigado(int estoque, int quantidade, bool houveDescarga) {
    if (!houveDescarga && estoque <= 0) {
      return false;
    }
    return quantidade < estoque;
  }

  static bool mostrarEstoqueZerado({
    required bool houveDescarga,
    required int estoque,
  }) {
    return houveDescarga && estoque <= 0;
  }

  static ContaVenda contaVenda({
    required int brutoCentavos,
    required int descontoCentavos,
    required int taxaBps,
    required int pecas,
    required String forma,
  }) {
    final taxa = taxaSobreBruto(brutoCentavos, taxaBps);
    final liquido = brutoCentavos - descontoCentavos - taxa;
    String? recusa;
    if (formaPorNome(forma) == null || pecas <= 0 || brutoCentavos <= 0 || liquido < 0) {
      recusa = fraseConferirVenda;
    }
    return ContaVenda(
      brutoCentavos: brutoCentavos,
      descontoCentavos: descontoCentavos,
      taxaBps: taxaBps,
      taxaCentavos: taxa,
      liquidoCentavos: liquido,
      recusa: recusa,
    );
  }

  static String? recusaCompra(List<LinhaCompra> linhas) {
    var alguma = false;
    for (final linha in linhas) {
      final temQuantidade = linha.quantidade > 0;
      final temValor = linha.valorCentavos > 0;
      if (temQuantidade || temValor) {
        alguma = true;
      }
      if (temQuantidade != temValor) {
        return fraseCompraIncompleta;
      }
    }
    if (!alguma) {
      return fraseCompraIncompleta;
    }
    return null;
  }

  static String? recusaCusto({required String? tipoDespesaId, required int valorCentavos}) {
    if (tipoDespesaId == null || tipoDespesaId.isEmpty || valorCentavos <= 0) {
      return fraseCustoInvalido;
    }
    return null;
  }

  static int saldoAcabamento(
    Iterable<Lancamento> lancamentos,
    String categoriaId,
    String acabamento, {
    DataCivil? ate,
  }) {
    var saldo = 0;
    for (final lancamento in lancamentos) {
      if (ate != null && lancamento.data > ate) {
        continue;
      }
      if (lancamento.tipo == 'venda') {
        for (final item in lancamento.itens) {
          if (item.categoriaId == categoriaId && item.acabamento == acabamento) {
            saldo -= item.quantidade;
          }
        }
      } else if (lancamento.tipo == 'compra') {
        for (final linha in lancamento.linhas) {
          if (linha.categoriaId != categoriaId) {
            continue;
          }
          saldo += acabamento == acabamentoDourado ? linha.dourado : linha.prateado;
        }
      }
    }
    return saldo;
  }

  static int restantesDepoisDaVenda(
    Iterable<Lancamento> lancamentos,
    String categoriaId,
    Map<String, int> quantidades,
  ) {
    var total = 0;
    for (final acabamento in acabamentos) {
      final estoque = saldoAcabamento(lancamentos, categoriaId, acabamento);
      final pedido = quantidades['$categoriaId|$acabamento'] ?? 0;
      total += estoque - pedido;
    }
    return total;
  }

  static ResumoDia resumoDoDia(Iterable<Lancamento> lancamentos, DataCivil dia) {
    final vendas = [
      for (final lancamento in lancamentos)
        if (lancamento.tipo == 'venda' && lancamento.data == dia) lancamento,
    ];
    return ResumoDia(
      vendas: vendas.length,
      pecas: vendas.fold(0, (soma, venda) => soma + venda.pecas),
      liquidasCentavos: vendas.fold(0, (soma, venda) => soma + (venda.liquidoCentavos ?? 0)),
      lancamentos: vendas,
    );
  }

  static List<Lancamento> noIntervalo(Iterable<Lancamento> lancamentos, Intervalo intervalo) {
    return [
      for (final lancamento in lancamentos)
        if (intervalo.contem(lancamento.data)) lancamento,
    ];
  }

  static TotaisPeriodo totaisDoPeriodo(Iterable<Lancamento> lancamentos, Intervalo intervalo) {
    final dentro = noIntervalo(lancamentos, intervalo);
    var vendas = 0;
    var despesas = 0;
    var compras = 0;
    for (final lancamento in dentro) {
      switch (lancamento.tipo) {
        case 'venda':
          vendas += lancamento.liquidoCentavos ?? 0;
        case 'custo':
          despesas += lancamento.valorCentavos ?? 0;
        case 'compra':
          compras += lancamento.linhas.fold(0, (soma, linha) => soma + linha.valorCentavos);
      }
    }
    return TotaisPeriodo(
      vendasLiquidasCentavos: vendas,
      despesasCentavos: despesas,
      comprasCentavos: compras,
      lucroCentavos: vendas - despesas - compras,
      semLancamento: dentro.isEmpty,
    );
  }

  static Distribuicao distribuir({required int lucroCentavos, Reparticao? gravada}) {
    if (lucroCentavos <= 0) {
      return const Distribuicao(
        investirCentavos: 0,
        reservarCentavos: 0,
        retirarCentavos: 0,
        aviso: fraseSemLucro,
      );
    }
    if (gravada == null) {
      return const Distribuicao(
        investirCentavos: 0,
        reservarCentavos: 0,
        retirarCentavos: 0,
        aviso: fraseDefinaReparticao,
      );
    }
    final investir = parteDoLucro(lucroCentavos, gravada.investir);
    final reservar = parteDoLucro(lucroCentavos, gravada.reservar);
    return Distribuicao(
      investirCentavos: investir,
      reservarCentavos: reservar,
      retirarCentavos: lucroCentavos - investir - reservar,
    );
  }

  static String? recusaReparticao(int investir, int reservar, int retirar) {
    if (investir + reservar + retirar != 100) {
      return frasePercentuais;
    }
    return null;
  }

  static MovimentoCategoria movimento({
    required Iterable<Lancamento> lancamentos,
    required String categoriaId,
    required Intervalo intervalo,
    required DataCivil hoje,
  }) {
    MovimentoAcabamento doAcabamento(String acabamento) {
      var vendas = 0;
      var compras = 0;
      for (final lancamento in lancamentos) {
        if (!intervalo.contem(lancamento.data)) {
          continue;
        }
        if (lancamento.tipo == 'venda') {
          for (final item in lancamento.itens) {
            if (item.categoriaId == categoriaId && item.acabamento == acabamento) {
              vendas += item.quantidade;
            }
          }
        } else if (lancamento.tipo == 'compra') {
          for (final linha in lancamento.linhas) {
            if (linha.categoriaId != categoriaId) {
              continue;
            }
            compras += acabamento == acabamentoDourado ? linha.dourado : linha.prateado;
          }
        }
      }
      return MovimentoAcabamento(
        vendas: vendas,
        compras: compras,
        saldoFinal: saldoAcabamento(lancamentos, categoriaId, acabamento, ate: intervalo.ate),
        saldoHoje: saldoAcabamento(lancamentos, categoriaId, acabamento, ate: hoje),
      );
    }

    var valor = 0;
    for (final lancamento in lancamentos) {
      if (lancamento.tipo != 'compra' || !intervalo.contem(lancamento.data)) {
        continue;
      }
      for (final linha in lancamento.linhas) {
        if (linha.categoriaId == categoriaId) {
          valor += linha.valorCentavos;
        }
      }
    }
    return MovimentoCategoria(
      categoriaId: categoriaId,
      dourado: doAcabamento(acabamentoDourado),
      prateado: doAcabamento(acabamentoPrateado),
      valorComprasCentavos: valor,
    );
  }

  static bool mostrarAvisoDeVersao({
    required bool temRede,
    required bool fromCache,
    required int? versionCodeServidor,
    required int versionCodeApp,
    required Set<int> dispensadas,
  }) {
    if (!temRede || fromCache || versionCodeServidor == null) {
      return false;
    }
    if (versionCodeServidor <= versionCodeApp) {
      return false;
    }
    return !dispensadas.contains(versionCodeServidor);
  }
}
