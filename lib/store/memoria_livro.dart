import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../domain/catalogo.dart';
import '../domain/lancamento.dart';

class FalhaLocal implements Exception {
  const FalhaLocal();
}

class Mesa {
  final Map<String, Lancamento> docs = {};
  final List<void Function()> ouvintes = [];

  void aplicar(Lancamento lancamento) {
    docs['${lancamento.tipo}|${lancamento.id}'] = lancamento;
    for (final ouvinte in [...ouvintes]) {
      ouvinte();
    }
  }

  void apagar(String tipo, String id) {
    docs.remove('$tipo|$id');
    for (final ouvinte in [...ouvintes]) {
      ouvinte();
    }
  }
}

class MemoriaLivro extends ChangeNotifier {
  MemoriaLivro({
    this.jaHouveDescarga = false,
    this.temRede = true,
    this.mesa,
    Catalogo? catalogo,
    List<Lancamento>? lancamentos,
    this.reparticao,
    this.versao,
    this.versaoFromCache = true,
  }) : catalogo = catalogo ?? Catalogo.inicial {
    for (final lancamento in lancamentos ?? const <Lancamento>[]) {
      _guardar(lancamento, local: true, sombra: true);
    }
    if (jaHouveDescarga) {
      _descargaCompras = true;
      _descargaVendas = true;
      _descargaCustos = true;
    }
    mesa?.ouvintes.add(_aoMesa);
  }

  void _aoMesa() {
    if (!temRede || mesa == null) {
      return;
    }
    for (final entrada in mesa!.docs.entries) {
      final lancamento = entrada.value;
      if (_recusados.contains(lancamento.id) || _sujos.contains(lancamento.id)) {
        continue;
      }
      _guardar(lancamento, local: true, sombra: true);
    }
    _marcarDescargaCompleta();
    notifyListeners();
  }

  final Mesa? mesa;
  bool jaHouveDescarga;
  bool temRede;
  Catalogo catalogo;
  Reparticao? reparticao;
  VersaoPublicada? versao;
  bool versaoFromCache;

  final Map<String, Compra> _compras = {};
  final Map<String, Venda> _vendas = {};
  final Map<String, Custo> _custos = {};
  final Map<String, Compra> _sombraCompras = {};
  final Map<String, Venda> _sombraVendas = {};
  final Map<String, Custo> _sombraCustos = {};
  final Set<String> _sujos = {};
  final Set<String> _recusados = {};
  bool _descargaCompras = false;
  bool _descargaVendas = false;
  bool _descargaCustos = false;

  int sets = 0;
  int transacoes = 0;
  int gets = 0;
  bool falhaAoGravar = false;
  Completer<void>? travarServidor;
  String? avisoRecusa;
  final List<String> idsGravados = [];

  List<Lancamento> get lancamentos {
    final mapa = <String, Lancamento>{};
    void incluir(Lancamento lancamento) {
      mapa[lancamento.id] = lancamento;
    }

    for (final compra in _sombraCompras.values) {
      incluir(compra.lancamento);
    }
    for (final venda in _sombraVendas.values) {
      incluir(venda.lancamento);
    }
    for (final custo in _sombraCustos.values) {
      incluir(custo.lancamento);
    }
    for (final compra in _compras.values) {
      incluir(compra.lancamento);
    }
    for (final venda in _vendas.values) {
      incluir(venda.lancamento);
    }
    for (final custo in _custos.values) {
      incluir(custo.lancamento);
    }
    for (final id in _recusados) {
      final sombra = _sombraDe(id);
      if (sombra != null) {
        mapa[id] = sombra;
      }
    }
    final lista = mapa.values.toList()
      ..sort((a, b) => a.data.compareTo(b.data) == 0 ? a.id.compareTo(b.id) : a.data.compareTo(b.data));
    return lista;
  }

  List<Compra> get compras => [
    for (final lancamento in lancamentos)
      if (lancamento.tipo == 'compra') lancamento.comoCompra,
  ];

  List<Venda> get vendas => [
    for (final lancamento in lancamentos)
      if (lancamento.tipo == 'venda') lancamento.comoVenda,
  ];

  List<Custo> get custos => [
    for (final lancamento in lancamentos)
      if (lancamento.tipo == 'custo') lancamento.comoCusto,
  ];

  bool contemId(String id) => lancamentos.any((lancamento) => lancamento.id == id);

  List<Lancamento> get sombra => [
    for (final compra in _sombraCompras.values) compra.lancamento,
    for (final venda in _sombraVendas.values) venda.lancamento,
    for (final custo in _sombraCustos.values) custo.lancamento,
  ];

  void reterSombra(Iterable<Lancamento> docs) {
    for (final lancamento in docs) {
      _guardar(lancamento, local: !_recusados.contains(lancamento.id), sombra: true);
    }
  }

  Set<String> get recusados => Set<String>.unmodifiable(_recusados);

  bool get sujo => _sujos.isNotEmpty;

  bool sujoId(String id) => _sujos.contains(id);

  void confirmarNoServidor(String id, [Lancamento? enviado]) {
    if (enviado != null) {
      final atual = _sombraDe(id);
      if (atual == null || jsonEncode(atual.toMap()) != jsonEncode(enviado.toMap())) {
        return;
      }
    }
    _sujos.remove(id);
  }

  void aplicarSnapshotColecao(
    String colecao,
    Map<String, Lancamento> remotos, {
    required bool vindoDoServidor,
  }) {
    if (vindoDoServidor) {
      _apagarAusentes(colecao, remotos.keys.toSet());
    }
    for (final lancamento in remotos.values) {
      if (_recusados.contains(lancamento.id) || _sujos.contains(lancamento.id)) {
        continue;
      }
      _guardar(lancamento, local: true, sombra: true);
    }
    if (vindoDoServidor) {
      switch (colecao) {
        case 'compras':
          _descargaCompras = true;
        case 'vendas':
          _descargaVendas = true;
        case 'custos':
          _descargaCustos = true;
      }
      _atualizarDescarga();
    }
    notifyListeners();
  }

  void aplicarSnapshotRemoto(Map<String, Lancamento> remotos, {required bool vindoDoServidor}) {
    aplicarSnapshotColecao(
      'compras',
      {
        for (final entrada in remotos.entries)
          if (entrada.value.tipo == 'compra') entrada.key: entrada.value,
      },
      vindoDoServidor: vindoDoServidor,
    );
    aplicarSnapshotColecao(
      'vendas',
      {
        for (final entrada in remotos.entries)
          if (entrada.value.tipo == 'venda') entrada.key: entrada.value,
      },
      vindoDoServidor: vindoDoServidor,
    );
    aplicarSnapshotColecao(
      'custos',
      {
        for (final entrada in remotos.entries)
          if (entrada.value.tipo == 'custo') entrada.key: entrada.value,
      },
      vindoDoServidor: vindoDoServidor,
    );
  }

  String codificarCopia() {
    return jsonEncode({
      'compras': [
        for (final compra in _sombraCompras.values) {'id': compra.id, 'doc': compra.toMap()},
      ],
      'vendas': [
        for (final venda in _sombraVendas.values) {'id': venda.id, 'doc': venda.toMap()},
      ],
      'custos': [
        for (final custo in _sombraCustos.values) {'id': custo.id, 'doc': custo.toMap()},
      ],
      'recusados': _recusados.toList(),
    });
  }

  void decodificarCopia(String bruto) {
    final raiz = jsonDecode(bruto);
    if (raiz is! Map) {
      return;
    }
    if (raiz.containsKey('docs') &&
        !raiz.containsKey('compras') &&
        !raiz.containsKey('vendas') &&
        !raiz.containsKey('custos')) {
      return;
    }
    final recusados = raiz['recusados'];
    if (recusados is List) {
      for (final id in recusados) {
        if (id is String) {
          _recusados.add(id);
        }
      }
    }
    _lerColecao(raiz['compras'], 'compras');
    _lerColecao(raiz['vendas'], 'vendas');
    _lerColecao(raiz['custos'], 'custos');
  }

  Future<void> salvar(Lancamento lancamento) async {
    if (falhaAoGravar) {
      throw const FalhaLocal();
    }
    sets++;
    _guardar(lancamento, local: true, sombra: true);
    _sujos.add(lancamento.id);
    _recusados.remove(lancamento.id);
    idsGravados.add(lancamento.id);
    if (avisoRecusa != null && !avisoRecusa!.contains(lancamento.id)) {
      avisoRecusa = null;
    }
    notifyListeners();
    final tarefa = _enviar(lancamento);
    unawaited(tarefa);
  }

  Future<void> _enviar(Lancamento lancamento) async {
    if (travarServidor != null) {
      await travarServidor!.future;
    }
    if (!temRede || mesa == null) {
      return;
    }
    if (!_sujos.contains(lancamento.id) || _recusados.contains(lancamento.id)) {
      return;
    }
    mesa!.aplicar(lancamento);
    _sujos.remove(lancamento.id);
  }

  Future<void> apagar(String id) async {
    if (falhaAoGravar) {
      throw const FalhaLocal();
    }
    sets++;
    final atual = _localDe(id) ?? _sombraDe(id);
    _remover(id);
    _sujos.remove(id);
    _recusados.remove(id);
    if (atual != null) {
      mesa?.apagar(atual.tipo, id);
    }
    notifyListeners();
  }

  void aplicarRecusa(String id) {
    _recusados.add(id);
    _compras.remove(id);
    _vendas.remove(id);
    _custos.remove(id);
    _sujos.remove(id);
    avisoRecusa = 'Esta venda não ficou no servidor.';
    notifyListeners();
  }

  Future<void> sincronizar() async {
    if (!temRede || mesa == null) {
      return;
    }
    for (final id in [..._sujos]) {
      if (_recusados.contains(id)) {
        continue;
      }
      final lancamento = _sombraDe(id);
      if (lancamento == null) {
        continue;
      }
      mesa!.aplicar(lancamento);
      _sujos.remove(id);
    }
    _compras.clear();
    _vendas.clear();
    _custos.clear();
    for (final entrada in mesa!.docs.entries) {
      final lancamento = entrada.value;
      if (_recusados.contains(lancamento.id)) {
        continue;
      }
      _guardar(lancamento, local: true, sombra: true);
    }
    _marcarDescargaCompleta();
    notifyListeners();
  }

  Future<String?> salvarReparticao(int investir, int reservar, int retirar) async {
    if (investir + reservar + retirar != 100) {
      return 'Os três percentuais precisam somar 100.';
    }
    reparticao = Reparticao(investir: investir, reservar: reservar, retirar: retirar);
    notifyListeners();
    return null;
  }

  void salvarCatalogo(Catalogo novo) {
    catalogo = novo;
    notifyListeners();
  }

  void receberDescarga({
    required List<Lancamento> lancamentos,
    Reparticao? reparticao,
    bool limparReparticao = false,
    VersaoPublicada? versao,
    bool versaoFromCache = false,
  }) {
    _compras.clear();
    _vendas.clear();
    _custos.clear();
    for (final lancamento in lancamentos) {
      _guardar(lancamento, local: true, sombra: !_recusados.contains(lancamento.id));
    }
    if (limparReparticao) {
      this.reparticao = null;
    } else if (reparticao != null) {
      this.reparticao = reparticao;
    }
    if (versao != null) {
      this.versao = versao;
      this.versaoFromCache = versaoFromCache;
    }
    _marcarDescargaCompleta();
    notifyListeners();
  }

  void _marcarDescargaCompleta() {
    _descargaCompras = true;
    _descargaVendas = true;
    _descargaCustos = true;
    jaHouveDescarga = true;
  }

  void _atualizarDescarga() {
    jaHouveDescarga = _descargaCompras && _descargaVendas && _descargaCustos;
  }

  void _guardar(Lancamento lancamento, {required bool local, required bool sombra}) {
    switch (lancamento.tipo) {
      case 'compra':
        if (sombra) {
          _sombraCompras[lancamento.id] = lancamento.comoCompra;
        }
        if (local) {
          _compras[lancamento.id] = lancamento.comoCompra;
        }
      case 'venda':
        if (sombra) {
          _sombraVendas[lancamento.id] = lancamento.comoVenda;
        }
        if (local) {
          _vendas[lancamento.id] = lancamento.comoVenda;
        }
      case 'custo':
        if (sombra) {
          _sombraCustos[lancamento.id] = lancamento.comoCusto;
        }
        if (local) {
          _custos[lancamento.id] = lancamento.comoCusto;
        }
    }
  }

  void _remover(String id) {
    _compras.remove(id);
    _vendas.remove(id);
    _custos.remove(id);
    _sombraCompras.remove(id);
    _sombraVendas.remove(id);
    _sombraCustos.remove(id);
  }

  void _apagarAusentes(String colecao, Set<String> idsRemotos) {
    Iterable<String> locais;
    switch (colecao) {
      case 'compras':
        locais = {..._compras.keys, ..._sombraCompras.keys};
      case 'vendas':
        locais = {..._vendas.keys, ..._sombraVendas.keys};
      default:
        locais = {..._custos.keys, ..._sombraCustos.keys};
    }
    for (final id in locais) {
      if (idsRemotos.contains(id) || _sujos.contains(id) || _recusados.contains(id)) {
        continue;
      }
      _remover(id);
    }
  }

  Lancamento? _localDe(String id) {
    final compra = _compras[id];
    if (compra != null) {
      return compra.lancamento;
    }
    final venda = _vendas[id];
    if (venda != null) {
      return venda.lancamento;
    }
    final custo = _custos[id];
    if (custo != null) {
      return custo.lancamento;
    }
    return null;
  }

  Lancamento? _sombraDe(String id) {
    final compra = _sombraCompras[id];
    if (compra != null) {
      return compra.lancamento;
    }
    final venda = _sombraVendas[id];
    if (venda != null) {
      return venda.lancamento;
    }
    final custo = _sombraCustos[id];
    if (custo != null) {
      return custo.lancamento;
    }
    return null;
  }

  void _lerColecao(Object? docs, String colecao) {
    if (docs is! List) {
      return;
    }
    for (final item in docs) {
      if (item is! Map) {
        continue;
      }
      final id = item['id'];
      final doc = item['doc'];
      if (id is! String || doc is! Map) {
        continue;
      }
      final lancamento = Lancamento.fromColecao(colecao, id, _mapa(doc));
      _guardar(lancamento, local: !_recusados.contains(id), sombra: true);
    }
  }

  Map<String, Object?> _mapa(Map<dynamic, dynamic> bruto) {
    return {
      for (final entrada in bruto.entries) entrada.key.toString(): _valor(entrada.value),
    };
  }

  Object? _valor(Object? valor) {
    if (valor is Map) {
      return _mapa(valor);
    }
    if (valor is List) {
      return <Object?>[for (final item in valor) _valor(item)];
    }
    return valor;
  }

  /// A tela não chama este método. Existe para o teste ver que o período
  /// não busca um documento ausente do cache.
  Future<Reparticao?> getReparticao() async {
    gets++;
    throw StateError('get de documento que não está no cache');
  }
}
