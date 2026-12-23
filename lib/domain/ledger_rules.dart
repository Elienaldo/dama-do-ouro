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
    required this.custoPecasCentavos,
    required this.caixaCentavos,
    required this.lucroRealCentavos,
    required this.semLancamento,
  });

  final int vendasLiquidasCentavos;
  final int despesasCentavos;
  final int comprasCentavos;
  final int custoPecasCentavos;
  final int caixaCentavos;
  final int lucroRealCentavos;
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
}

class MovimentoGrupo {
  const MovimentoGrupo({
    required this.categoriaId,
    required this.valorCompraUnitarioCentavos,
    required this.dourado,
    required this.prateado,
    required this.valorComprasCentavos,
  });

  final String categoriaId;
  final int valorCompraUnitarioCentavos;
  final MovimentoAcabamento dourado;
  final MovimentoAcabamento prateado;
  final int valorComprasCentavos;

  int get vendas => dourado.vendas + prateado.vendas;
  int get compras => dourado.compras + prateado.compras;

  bool get poucaSaida => compras > 0 && vendas * 5 < compras;

  String get chave => '$categoriaId|$valorCompraUnitarioCentavos';
}

class GrupoDisponivel {
  const GrupoDisponivel({
    required this.categoriaId,
    required this.valorCompraUnitarioCentavos,
  });

  final String categoriaId;
  final int valorCompraUnitarioCentavos;

  String get chave => '$categoriaId|$valorCompraUnitarioCentavos';
}

class LedgerRules {
  const LedgerRules._();

  static const fraseEstoqueZerado = 'Estoque zerado';
  static const fraseSoTemUm = 'Só tem 1 em estoque. Dá para vender até 1.';
  static const fraseConferirVenda = 'Confira as peças, o valor e os descontos.';
  static const fraseVendaIncompleta =
      'Informe a peça, a quantidade e o valor de venda.';
  static const fraseVendaSalva = 'Venda salva. Próxima venda aberta.';
  static const fraseCompraIncompleta =
      'Preencha tipo, valor unitário e quantidades em cada lote.';
  static const fraseCompraSalva = 'Compra salva com sucesso.';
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
  static const fraseData = 'Data inválida.';
  static const frasePoucaSaida = 'Pouca saída neste período.';
  static const fraseMotivoCancelamento = 'Informe o motivo do cancelamento.';
  static const fraseNomeVazio = 'Informe o nome.';
  static const fraseReparticaoSalva = 'Repartição gravada.';
  static const fraseCatalogoSalvo = 'Lista atualizada.';
  static const fraseLucroReal =
      'Investir, reservar e tirar usam o lucro real. Esse número não é o dinheiro que sobrou depois de pagar o lote.';

  static PassoQuantidade passo({
    required int estoque,
    required int quantidade,
    required int delta,
    required bool houveDescarga,
  }) {
    final teto = estoque < 0 ? 0 : estoque;
    if (delta < 0) {
      final proxima = quantidade + delta < 0 ? 0 : quantidade + delta;
      return PassoQuantidade(
        quantidade: proxima,
        maisLigado: _maisLigado(teto, proxima, houveDescarga),
      );
    }
    if (delta > 0 && quantidade >= teto) {
      if (!houveDescarga && teto <= 0) {
        return const PassoQuantidade(quantidade: 0, maisLigado: false);
      }
      final aviso = teto <= 0
          ? fraseEstoqueZerado
          : (teto == 1 ? fraseSoTemUm : null);
      return PassoQuantidade(quantidade: quantidade, maisLigado: false, aviso: aviso);
    }
    final proxima = quantidade + delta;
    return PassoQuantidade(
      quantidade: proxima,
      maisLigado: _maisLigado(teto, proxima, houveDescarga),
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

  static int brutoDosItens(Iterable<ItemVenda> itens) {
    return itens.fold(
      0,
      (soma, item) => soma + item.valorVendaUnitarioCentavos * item.quantidade,
    );
  }

  static int margemPeca({
    required int valorVendaUnitarioCentavos,
    required int valorCompraUnitarioCentavos,
  }) {
    return valorVendaUnitarioCentavos - valorCompraUnitarioCentavos;
  }

  static String? recusaCompra(List<LinhaCompra> linhas) {
    if (linhas.isEmpty) {
      return fraseCompraIncompleta;
    }
    for (final linha in linhas) {
      if (linha.categoriaId.isEmpty ||
          linha.valorUnitarioCentavos <= 0 ||
          linha.quantidade <= 0) {
        return fraseCompraIncompleta;
      }
    }
    return null;
  }

  static String? recusaCusto({required String? tipoDespesaId, required int valorCentavos}) {
    if (tipoDespesaId == null || tipoDespesaId.isEmpty || valorCentavos <= 0) {
      return fraseCustoInvalido;
    }
    return null;
  }

  static List<Categoria> buscarTipos(Catalogo catalogo, String texto) {
    final busca = texto.trim().toLowerCase();
    if (busca.isEmpty) {
      return catalogo.categorias;
    }
    return [
      for (final categoria in catalogo.categorias)
        if (categoria.nome.toLowerCase().contains(busca)) categoria,
    ];
  }

  static bool oferecerCriarTipo(Catalogo catalogo, String texto) {
    final busca = texto.trim();
    if (busca.isEmpty) {
      return false;
    }
    return buscarTipos(catalogo, busca).isEmpty;
  }

  static int saldoGrupo(
    Iterable<Lancamento> lancamentos,
    String categoriaId,
    int valorCompraUnitarioCentavos,
    String acabamento, {
    DataCivil? ate,
    String? ignorarVendaId,
  }) {
    var saldo = 0;
    for (final lancamento in lancamentos) {
      if (ate != null && lancamento.data > ate) {
        continue;
      }
      if (lancamento.tipo == 'venda') {
        if (lancamento.cancelada) {
          continue;
        }
        if (ignorarVendaId != null && lancamento.id == ignorarVendaId) {
          continue;
        }
        for (final item in lancamento.itens) {
          if (item.categoriaId == categoriaId &&
              item.valorCompraUnitarioCentavos == valorCompraUnitarioCentavos &&
              item.acabamento == acabamento) {
            saldo -= item.quantidade;
          }
        }
      } else if (lancamento.tipo == 'compra') {
        for (final linha in lancamento.linhas) {
          if (linha.categoriaId != categoriaId ||
              linha.valorUnitarioCentavos != valorCompraUnitarioCentavos) {
            continue;
          }
          saldo += acabamento == acabamentoDourado ? linha.qtdDourado : linha.qtdPrateado;
        }
      }
    }
    return saldo;
  }

  static List<GrupoDisponivel> gruposDisponiveis(Iterable<Lancamento> lancamentos) {
    final vistos = <String, GrupoDisponivel>{};
    for (final lancamento in lancamentos) {
      if (lancamento.tipo == 'compra') {
        for (final linha in lancamento.linhas) {
          final grupo = GrupoDisponivel(
            categoriaId: linha.categoriaId,
            valorCompraUnitarioCentavos: linha.valorUnitarioCentavos,
          );
          vistos.putIfAbsent(grupo.chave, () => grupo);
        }
      } else if (lancamento.tipo == 'venda') {
        for (final item in lancamento.itens) {
          final grupo = GrupoDisponivel(
            categoriaId: item.categoriaId,
            valorCompraUnitarioCentavos: item.valorCompraUnitarioCentavos,
          );
          vistos.putIfAbsent(grupo.chave, () => grupo);
        }
      }
    }
    final lista = vistos.values.toList()
      ..sort((a, b) {
        final porTipo = a.categoriaId.compareTo(b.categoriaId);
        if (porTipo != 0) {
          return porTipo;
        }
        return b.valorCompraUnitarioCentavos.compareTo(a.valorCompraUnitarioCentavos);
      });
    return lista;
  }

  static List<GrupoEstoque> estoque(Iterable<Lancamento> lancamentos) {
    return [
      for (final grupo in gruposDisponiveis(lancamentos))
        GrupoEstoque(
          categoriaId: grupo.categoriaId,
          valorCompraUnitarioCentavos: grupo.valorCompraUnitarioCentavos,
          dourado: saldoGrupo(
            lancamentos,
            grupo.categoriaId,
            grupo.valorCompraUnitarioCentavos,
            acabamentoDourado,
          ),
          prateado: saldoGrupo(
            lancamentos,
            grupo.categoriaId,
            grupo.valorCompraUnitarioCentavos,
            acabamentoPrateado,
          ),
        ),
    ];
  }

  static String? recusaSaldoVenda({
    required Iterable<Lancamento> lancamentos,
    required List<ItemVenda> itens,
    String? ignorarVendaId,
  }) {
    final pedido = <String, int>{};
    for (final item in itens) {
      if (item.quantidade <= 0) {
        continue;
      }
      final chave =
          '${item.categoriaId}|${item.valorCompraUnitarioCentavos}|${item.acabamento}';
      pedido[chave] = (pedido[chave] ?? 0) + item.quantidade;
    }
    for (final entrada in pedido.entries) {
      final partes = entrada.key.split('|');
      final saldo = saldoGrupo(
        lancamentos,
        partes[0],
        int.parse(partes[1]),
        partes[2],
        ignorarVendaId: ignorarVendaId,
      );
      final teto = saldo < 0 ? 0 : saldo;
      if (entrada.value > teto) {
        return fraseConferirVenda;
      }
    }
    return null;
  }

  static ResumoDia resumoDoDia(Iterable<Lancamento> lancamentos, DataCivil dia) {
    final doDia = [
      for (final lancamento in lancamentos)
        if (lancamento.tipo == 'venda' && lancamento.data == dia) lancamento,
    ];
    final ativas = [
      for (final venda in doDia)
        if (!venda.cancelada) venda,
    ];
    return ResumoDia(
      vendas: ativas.length,
      pecas: ativas.fold(0, (soma, venda) => soma + venda.pecas),
      liquidasCentavos: ativas.fold(0, (soma, venda) => soma + (venda.liquidoCentavos ?? 0)),
      lancamentos: doDia,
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
    var custoPecas = 0;
    for (final lancamento in dentro) {
      switch (lancamento.tipo) {
        case 'venda':
          if (lancamento.cancelada) {
            break;
          }
          vendas += lancamento.liquidoCentavos ?? 0;
          for (final item in lancamento.itens) {
            custoPecas += item.valorCompraUnitarioCentavos * item.quantidade;
          }
        case 'custo':
          despesas += lancamento.valorCentavos ?? 0;
        case 'compra':
          compras += lancamento.linhas.fold(0, (soma, linha) => soma + linha.valorTotalCentavos);
      }
    }
    return TotaisPeriodo(
      vendasLiquidasCentavos: vendas,
      despesasCentavos: despesas,
      comprasCentavos: compras,
      custoPecasCentavos: custoPecas,
      caixaCentavos: vendas - despesas - compras,
      lucroRealCentavos: vendas - custoPecas - despesas,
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

  static String? recusaCancelamento({
    required Lancamento venda,
    required String motivo,
  }) {
    if (venda.tipo != 'venda' || venda.cancelada) {
      return fraseMotivoCancelamento;
    }
    if (motivo.trim().isEmpty) {
      return fraseMotivoCancelamento;
    }
    return null;
  }

  static MovimentoGrupo movimento({
    required Iterable<Lancamento> lancamentos,
    required String categoriaId,
    required int valorCompraUnitarioCentavos,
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
          if (lancamento.cancelada) {
            continue;
          }
          for (final item in lancamento.itens) {
            if (item.categoriaId == categoriaId &&
                item.valorCompraUnitarioCentavos == valorCompraUnitarioCentavos &&
                item.acabamento == acabamento) {
              vendas += item.quantidade;
            }
          }
        } else if (lancamento.tipo == 'compra') {
          for (final linha in lancamento.linhas) {
            if (linha.categoriaId != categoriaId ||
                linha.valorUnitarioCentavos != valorCompraUnitarioCentavos) {
              continue;
            }
            compras += acabamento == acabamentoDourado ? linha.qtdDourado : linha.qtdPrateado;
          }
        }
      }
      return MovimentoAcabamento(
        vendas: vendas,
        compras: compras,
        saldoFinal: saldoGrupo(
          lancamentos,
          categoriaId,
          valorCompraUnitarioCentavos,
          acabamento,
          ate: intervalo.ate,
        ),
        saldoHoje: saldoGrupo(
          lancamentos,
          categoriaId,
          valorCompraUnitarioCentavos,
          acabamento,
          ate: hoje,
        ),
      );
    }

    var valor = 0;
    for (final lancamento in lancamentos) {
      if (lancamento.tipo != 'compra' || !intervalo.contem(lancamento.data)) {
        continue;
      }
      for (final linha in lancamento.linhas) {
        if (linha.categoriaId == categoriaId &&
            linha.valorUnitarioCentavos == valorCompraUnitarioCentavos) {
          valor += linha.valorTotalCentavos;
        }
      }
    }
    return MovimentoGrupo(
      categoriaId: categoriaId,
      valorCompraUnitarioCentavos: valorCompraUnitarioCentavos,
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
