import 'catalogo.dart';
import 'data_civil.dart';

class ItemVenda {
  const ItemVenda({
    required this.categoriaId,
    required this.acabamento,
    required this.quantidade,
  });

  final String categoriaId;
  final String acabamento;
  final int quantidade;

  Map<String, Object?> toMap() => {
    'categoriaId': categoriaId,
    'acabamento': acabamento,
    'quantidade': quantidade,
  };

  static ItemVenda fromMap(Map<String, Object?> mapa) {
    return ItemVenda(
      categoriaId: mapa['categoriaId']! as String,
      acabamento: mapa['acabamento']! as String,
      quantidade: mapa['quantidade']! as int,
    );
  }
}

class LinhaCompra {
  const LinhaCompra({
    required this.categoriaId,
    required this.valorCentavos,
    required this.dourado,
    required this.prateado,
  });

  final String categoriaId;
  final int valorCentavos;
  final int dourado;
  final int prateado;

  int get quantidade => dourado + prateado;

  Map<String, Object?> toMap() => {
    'categoriaId': categoriaId,
    'valorCentavos': valorCentavos,
    'dourado': dourado,
    'prateado': prateado,
  };

  static LinhaCompra fromMap(Map<String, Object?> mapa) {
    return LinhaCompra(
      categoriaId: mapa['categoriaId']! as String,
      valorCentavos: mapa['valorCentavos']! as int,
      dourado: mapa['dourado']! as int,
      prateado: mapa['prateado']! as int,
    );
  }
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
        return {
          'tipo': 'venda',
          'data': data.iso,
          'brutoCentavos': brutoCentavos,
          'descontoCentavos': descontoCentavos,
          'taxaBps': taxaBps,
          'taxaCentavos': taxaCentavos,
          'liquidoCentavos': liquidoCentavos,
          'forma': forma,
          'itens': [
            for (final item in itens)
              if (item.quantidade > 0) item.toMap(),
          ],
        };
      case 'compra':
        return {
          'tipo': 'compra',
          'data': data.iso,
          'categorias': [
            for (final linha in linhas)
              if (linha.quantidade > 0 || linha.valorCentavos > 0) linha.toMap(),
          ],
        };
      case 'custo':
        return {
          'tipo': 'custo',
          'data': data.iso,
          'tipoDespesaId': tipoDespesaId,
          'valorCentavos': valorCentavos,
        };
      default:
        throw StateError('tipo desconhecido: $tipo');
    }
  }

  static Lancamento fromMap(String id, Map<String, Object?> mapa) {
    final tipo = mapa['tipo']! as String;
    final data = DataCivil.analisar(mapa['data']! as String)!;
    switch (tipo) {
      case 'venda':
        final itens = (mapa['itens'] as List<Object?>? ?? const [])
            .map((item) => ItemVenda.fromMap(Map<String, Object?>.from(item as Map)))
            .toList();
        return Lancamento.venda(
          id: id,
          data: data,
          brutoCentavos: mapa['brutoCentavos']! as int,
          descontoCentavos: mapa['descontoCentavos']! as int,
          taxaBps: mapa['taxaBps']! as int,
          taxaCentavos: mapa['taxaCentavos']! as int,
          liquidoCentavos: mapa['liquidoCentavos']! as int,
          forma: mapa['forma']! as String,
          itens: itens,
        );
      case 'compra':
        final linhas = (mapa['categorias'] as List<Object?>? ?? const [])
            .map((item) => LinhaCompra.fromMap(Map<String, Object?>.from(item as Map)))
            .toList();
        return Lancamento.compra(id: id, data: data, linhas: linhas);
      case 'custo':
        return Lancamento.custo(
          id: id,
          data: data,
          tipoDespesaId: mapa['tipoDespesaId']! as String,
          valorCentavos: mapa['valorCentavos']! as int,
        );
      default:
        throw StateError('tipo desconhecido: $tipo');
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
