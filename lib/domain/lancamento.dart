import 'catalogo.dart';
import 'data_civil.dart';

class ItemVenda {
  const ItemVenda({
    required this.categoriaId,
    required this.valorCompraUnitarioCentavos,
    required this.acabamento,
    required this.quantidade,
    required this.valorVendaUnitarioCentavos,
  });

  final String categoriaId;
  final int valorCompraUnitarioCentavos;
  final String acabamento;
  final int quantidade;
  final int valorVendaUnitarioCentavos;

  Map<String, Object?> toMap() => {
    'categoriaId': categoriaId,
    'valorCompraUnitarioCentavos': valorCompraUnitarioCentavos,
    'acabamento': acabamento,
    'quantidade': quantidade,
    'valorVendaUnitarioCentavos': valorVendaUnitarioCentavos,
  };

  static ItemVenda fromMap(Map<String, Object?> mapa) {
    return ItemVenda(
      categoriaId: mapa['categoriaId']! as String,
      valorCompraUnitarioCentavos: mapa['valorCompraUnitarioCentavos']! as int,
      acabamento: mapa['acabamento']! as String,
      quantidade: mapa['quantidade']! as int,
      valorVendaUnitarioCentavos: mapa['valorVendaUnitarioCentavos']! as int,
    );
  }
}

class LinhaCompra {
  const LinhaCompra({
    required this.categoriaId,
    required this.valorUnitarioCentavos,
    required this.qtdDourado,
    required this.qtdPrateado,
  });

  final String categoriaId;
  final int valorUnitarioCentavos;
  final int qtdDourado;
  final int qtdPrateado;

  int get quantidade => qtdDourado + qtdPrateado;

  int get valorTotalCentavos => valorUnitarioCentavos * quantidade;

  Map<String, Object?> toMap() => {
    'categoriaId': categoriaId,
    'valorUnitarioCentavos': valorUnitarioCentavos,
    'qtdDourado': qtdDourado,
    'qtdPrateado': qtdPrateado,
    'qtdTotal': quantidade,
  };

  static LinhaCompra fromMap(Map<String, Object?> mapa) {
    return LinhaCompra(
      categoriaId: mapa['categoriaId']! as String,
      valorUnitarioCentavos: mapa['valorUnitarioCentavos']! as int,
      qtdDourado: mapa['qtdDourado']! as int,
      qtdPrateado: mapa['qtdPrateado']! as int,
    );
  }
}

class Compra {
  const Compra({required this.id, required this.data, required this.linhas});

  final String id;
  final DataCivil data;
  final List<LinhaCompra> linhas;

  int get pecas => linhas.fold(0, (soma, linha) => soma + linha.quantidade);

  int get valorTotalCentavos =>
      linhas.fold(0, (soma, linha) => soma + linha.valorTotalCentavos);

  Map<String, Object?> toMap() => {
    'data': data.iso,
    'linhas': [
      for (final linha in linhas)
        if (linha.quantidade > 0) linha.toMap(),
    ],
  };

  static Compra fromMap(String id, Map<String, Object?> mapa) {
    final linhas = (mapa['linhas'] as List<Object?>? ?? const [])
        .map((item) => LinhaCompra.fromMap(Map<String, Object?>.from(item as Map)))
        .toList();
    return Compra(
      id: id,
      data: DataCivil.analisar(mapa['data']! as String)!,
      linhas: linhas,
    );
  }

  Lancamento get lancamento => Lancamento.compra(id: id, data: data, linhas: linhas);
}

class Venda {
  const Venda({
    required this.id,
    required this.data,
    required this.brutoCentavos,
    required this.descontoCentavos,
    required this.taxaBps,
    required this.taxaCentavos,
    required this.liquidoCentavos,
    required this.forma,
    required this.itens,
    this.cancelada = false,
    this.motivoCancelamento = '',
    this.observacaoCancelamento = '',
  });

  final String id;
  final DataCivil data;
  final int brutoCentavos;
  final int descontoCentavos;
  final int taxaBps;
  final int taxaCentavos;
  final int liquidoCentavos;
  final String forma;
  final List<ItemVenda> itens;
  final bool cancelada;
  final String motivoCancelamento;
  final String observacaoCancelamento;

  int get pecas => itens.fold(0, (soma, item) => soma + item.quantidade);

  Venda cancelar(String motivo) {
    return Venda(
      id: id,
      data: data,
      brutoCentavos: brutoCentavos,
      descontoCentavos: descontoCentavos,
      taxaBps: taxaBps,
      taxaCentavos: taxaCentavos,
      liquidoCentavos: liquidoCentavos,
      forma: forma,
      itens: itens,
      cancelada: true,
      motivoCancelamento: motivo,
      observacaoCancelamento: '',
    );
  }

  Map<String, Object?> toMap() => {
    'data': data.iso,
    'brutoCentavos': brutoCentavos,
    'descontoCentavos': descontoCentavos,
    'forma': forma,
    'taxaBps': taxaBps,
    'taxaCentavos': taxaCentavos,
    'liquidoCentavos': liquidoCentavos,
    'cancelada': cancelada,
    'motivoCancelamento': motivoCancelamento,
    'observacaoCancelamento': observacaoCancelamento,
    'itens': [
      for (final item in itens)
        if (item.quantidade > 0) item.toMap(),
    ],
  };

  static Venda fromMap(String id, Map<String, Object?> mapa) {
    final itens = (mapa['itens'] as List<Object?>? ?? const [])
        .map((item) => ItemVenda.fromMap(Map<String, Object?>.from(item as Map)))
        .toList();
    return Venda(
      id: id,
      data: DataCivil.analisar(mapa['data']! as String)!,
      brutoCentavos: mapa['brutoCentavos']! as int,
      descontoCentavos: mapa['descontoCentavos']! as int,
      taxaBps: mapa['taxaBps']! as int,
      taxaCentavos: mapa['taxaCentavos']! as int,
      liquidoCentavos: mapa['liquidoCentavos']! as int,
      forma: mapa['forma']! as String,
      itens: itens,
      cancelada: mapa['cancelada'] == true,
      motivoCancelamento: (mapa['motivoCancelamento'] as String?) ?? '',
      observacaoCancelamento: (mapa['observacaoCancelamento'] as String?) ?? '',
    );
  }

  Lancamento get lancamento => Lancamento.venda(
    id: id,
    data: data,
    brutoCentavos: brutoCentavos,
    descontoCentavos: descontoCentavos,
    taxaBps: taxaBps,
    taxaCentavos: taxaCentavos,
    liquidoCentavos: liquidoCentavos,
    forma: forma,
    itens: itens,
    cancelada: cancelada,
    motivoCancelamento: motivoCancelamento,
    observacaoCancelamento: observacaoCancelamento,
  );
}

class Custo {
  const Custo({
    required this.id,
    required this.data,
    required this.tipoDespesaId,
    required this.valorCentavos,
  });

  final String id;
  final DataCivil data;
  final String tipoDespesaId;
  final int valorCentavos;

  Map<String, Object?> toMap() => {
    'data': data.iso,
    'tipoDespesaId': tipoDespesaId,
    'valorCentavos': valorCentavos,
  };

  static Custo fromMap(String id, Map<String, Object?> mapa) {
    return Custo(
      id: id,
      data: DataCivil.analisar(mapa['data']! as String)!,
      tipoDespesaId: mapa['tipoDespesaId']! as String,
      valorCentavos: mapa['valorCentavos']! as int,
    );
  }

  Lancamento get lancamento => Lancamento.custo(
    id: id,
    data: data,
    tipoDespesaId: tipoDespesaId,
    valorCentavos: valorCentavos,
  );
}

class GrupoEstoque {
  const GrupoEstoque({
    required this.categoriaId,
    required this.valorCompraUnitarioCentavos,
    required this.dourado,
    required this.prateado,
  });

  final String categoriaId;
  final int valorCompraUnitarioCentavos;
  final int dourado;
  final int prateado;

  String get chave => '$categoriaId|$valorCompraUnitarioCentavos';

  int saldo(String acabamento) =>
      acabamento == acabamentoDourado ? dourado : prateado;
}

class Lancamento {
  const Lancamento._({
    required this.id,
    required this.tipo,
    required this.data,
    this.brutoCentavos,
    this.descontoCentavos,
    this.taxaBps,
    this.taxaCentavos,
    this.liquidoCentavos,
    this.forma,
    this.itens = const [],
    this.linhas = const [],
    this.tipoDespesaId,
    this.valorCentavos,
    this.cancelada = false,
    this.motivoCancelamento = '',
    this.observacaoCancelamento = '',
  });

  final String id;
  final String tipo;
  final DataCivil data;
  final int? brutoCentavos;
  final int? descontoCentavos;
  final int? taxaBps;
  final int? taxaCentavos;
  final int? liquidoCentavos;
  final String? forma;
  final List<ItemVenda> itens;
  final List<LinhaCompra> linhas;
  final String? tipoDespesaId;
  final int? valorCentavos;
  final bool cancelada;
  final String motivoCancelamento;
  final String observacaoCancelamento;

  factory Lancamento.venda({
    required String id,
    required DataCivil data,
    required int brutoCentavos,
    required int descontoCentavos,
    required int taxaBps,
    required int taxaCentavos,
    required int liquidoCentavos,
    required String forma,
    required List<ItemVenda> itens,
    bool cancelada = false,
    String motivoCancelamento = '',
    String observacaoCancelamento = '',
  }) {
    return Lancamento._(
      id: id,
      tipo: 'venda',
      data: data,
      brutoCentavos: brutoCentavos,
      descontoCentavos: descontoCentavos,
      taxaBps: taxaBps,
      taxaCentavos: taxaCentavos,
      liquidoCentavos: liquidoCentavos,
      forma: forma,
      itens: itens,
      cancelada: cancelada,
      motivoCancelamento: motivoCancelamento,
      observacaoCancelamento: observacaoCancelamento,
    );
  }

  factory Lancamento.compra({
    required String id,
    required DataCivil data,
    required List<LinhaCompra> linhas,
  }) {
    return Lancamento._(id: id, tipo: 'compra', data: data, linhas: linhas);
  }

  factory Lancamento.custo({
    required String id,
    required DataCivil data,
    required String tipoDespesaId,
    required int valorCentavos,
  }) {
    return Lancamento._(
      id: id,
      tipo: 'custo',
      data: data,
      tipoDespesaId: tipoDespesaId,
      valorCentavos: valorCentavos,
    );
  }

  factory Lancamento.deCompra(Compra compra) => compra.lancamento;
  factory Lancamento.deVenda(Venda venda) => venda.lancamento;
  factory Lancamento.deCusto(Custo custo) => custo.lancamento;

  Compra get comoCompra => Compra(id: id, data: data, linhas: linhas);
  Venda get comoVenda => Venda(
    id: id,
    data: data,
    brutoCentavos: brutoCentavos ?? 0,
    descontoCentavos: descontoCentavos ?? 0,
    taxaBps: taxaBps ?? 0,
    taxaCentavos: taxaCentavos ?? 0,
    liquidoCentavos: liquidoCentavos ?? 0,
    forma: forma ?? '',
    itens: itens,
    cancelada: cancelada,
    motivoCancelamento: motivoCancelamento,
    observacaoCancelamento: observacaoCancelamento,
  );
  Custo get comoCusto => Custo(
    id: id,
    data: data,
    tipoDespesaId: tipoDespesaId ?? '',
    valorCentavos: valorCentavos ?? 0,
  );

  int get pecas {
    if (tipo == 'venda') {
      return itens.fold(0, (soma, item) => soma + item.quantidade);
    }
    if (tipo == 'compra') {
      return linhas.fold(0, (soma, linha) => soma + linha.quantidade);
    }
    return 0;
  }

  LancamentoRef get ref => LancamentoRef(
    categoriaIds: {
      for (final item in itens) item.categoriaId,
      for (final linha in linhas) linha.categoriaId,
    },
    tipoDespesaId: tipoDespesaId,
  );

  Map<String, Object?> toMap() {
    switch (tipo) {
      case 'venda':
        return comoVenda.toMap();
      case 'compra':
        return comoCompra.toMap();
      case 'custo':
        return comoCusto.toMap();
      default:
        throw StateError('tipo desconhecido: $tipo');
    }
  }

  static Lancamento fromColecao(String colecao, String id, Map<String, Object?> mapa) {
    switch (colecao) {
      case 'compras':
        return Compra.fromMap(id, mapa).lancamento;
      case 'vendas':
        return Venda.fromMap(id, mapa).lancamento;
      case 'custos':
        return Custo.fromMap(id, mapa).lancamento;
      default:
        throw StateError('coleção desconhecida: $colecao');
    }
  }
}

class Reparticao {
  const Reparticao({
    required this.investir,
    required this.reservar,
    required this.retirar,
  });

  final int investir;
  final int reservar;
  final int retirar;

  bool get somaCem => investir + reservar + retirar == 100;

  Map<String, Object?> toMap() => {
    'investir': investir,
    'reservar': reservar,
    'retirar': retirar,
  };

  static Reparticao fromMap(Map<String, Object?> mapa) {
    return Reparticao(
      investir: mapa['investir']! as int,
      reservar: mapa['reservar']! as int,
      retirar: mapa['retirar']! as int,
    );
  }
}

class VersaoPublicada {
  const VersaoPublicada({required this.versionCode, required this.url});

  final int versionCode;
  final String url;

  Map<String, Object?> toMap() => {'versionCode': versionCode, 'url': url};

  static VersaoPublicada fromMap(Map<String, Object?> mapa) {
    return VersaoPublicada(
      versionCode: mapa['versionCode']! as int,
      url: mapa['url']! as String,
    );
  }
}
