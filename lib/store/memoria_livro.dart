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
    docs[lancamento.id] = lancamento;
    for (final ouvinte in [...ouvintes]) {
      ouvinte();
    }
  }

  void apagar(String id) {
    docs.remove(id);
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
      _local[lancamento.id] = lancamento;
      _sombra[lancamento.id] = lancamento;
    }
    mesa?.ouvintes.add(_aoMesa);
  }

  void _aoMesa() {
    if (!temRede || mesa == null) {
      return;
    }
    for (final entrada in mesa!.docs.entries) {
      if (_recusados.contains(entrada.key) || _sujos.contains(entrada.key)) {
        continue;
      }
      _local[entrada.key] = entrada.value;
      _sombra[entrada.key] = entrada.value;
    }
    jaHouveDescarga = true;
    notifyListeners();
  }

  final Mesa? mesa;
  bool jaHouveDescarga;
  bool temRede;
  Catalogo catalogo;
  Reparticao? reparticao;
  VersaoPublicada? versao;
  bool versaoFromCache;

  final Map<String, Lancamento> _local = {};
  final Map<String, Lancamento> _sombra = {};
  final Set<String> _sujos = {};
  final Set<String> _recusados = {};

  int sets = 0;
  int transacoes = 0;
  int gets = 0;
  bool falhaAoGravar = false;
  Completer<void>? travarServidor;
  String? avisoRecusa;
  final List<String> idsGravados = [];

  List<Lancamento> get lancamentos {
    final mapa = <String, Lancamento>{..._local};
    for (final entrada in _sombra.entries) {
      mapa.putIfAbsent(entrada.key, () => entrada.value);
    }
    for (final id in _recusados) {
      final sombra = _sombra[id];
      if (sombra != null) {
        mapa[id] = sombra;
      }
    }
    final lista = mapa.values.toList()
      ..sort((a, b) => a.data.compareTo(b.data) == 0 ? a.id.compareTo(b.id) : a.data.compareTo(b.data));
    return lista;
  }

  bool contemId(String id) => lancamentos.any((lancamento) => lancamento.id == id);

  List<Lancamento> get sombra => _sombra.values.toList();

  void reterSombra(Iterable<Lancamento> docs) {
    for (final lancamento in docs) {
      _sombra[lancamento.id] = lancamento;
      _local.putIfAbsent(lancamento.id, () => lancamento);
    }
  }

  Set<String> get recusados => Set<String>.unmodifiable(_recusados);

  bool get sujo => _sujos.isNotEmpty;

  bool sujoId(String id) => _sujos.contains(id);

  void confirmarNoServidor(String id, [Lancamento? enviado]) {
    if (enviado != null) {
      final atual = _sombra[id];
      if (atual == null || jsonEncode(atual.toMap()) != jsonEncode(enviado.toMap())) {
        return;
      }
    }
    _sujos.remove(id);
  }

  void aplicarSnapshotRemoto(Map<String, Lancamento> remotos, {required bool vindoDoServidor}) {
    if (vindoDoServidor) {
      for (final id in [..._local.keys, ..._sombra.keys]) {
        if (remotos.containsKey(id) || _sujos.contains(id) || _recusados.contains(id)) {
          continue;
        }
        _local.remove(id);
        _sombra.remove(id);
      }
    }
    for (final entrada in remotos.entries) {
      if (_recusados.contains(entrada.key) || _sujos.contains(entrada.key)) {
        continue;
      }
      _local[entrada.key] = entrada.value;
      _sombra[entrada.key] = entrada.value;
    }
    if (vindoDoServidor) {
      jaHouveDescarga = true;
    }
    notifyListeners();
  }

  String codificarCopia() {
    return jsonEncode({
      'docs': [
        for (final lancamento in _sombra.values) {'id': lancamento.id, 'doc': lancamento.toMap()},
      ],
      'recusados': _recusados.toList(),
    });
  }

  void decodificarCopia(String bruto) {
    final raiz = jsonDecode(bruto);
    if (raiz is! Map) {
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
    final docs = raiz['docs'];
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
      final lancamento = Lancamento.fromMap(id, _mapa(doc));
      _sombra[id] = lancamento;
      if (!_recusados.contains(id)) {
        _local.putIfAbsent(id, () => lancamento);
      }
    }
  }

  Future<void> salvar(Lancamento lancamento) async {
    if (falhaAoGravar) {
      throw const FalhaLocal();
    }
    sets++;
    _sombra[lancamento.id] = lancamento;
    _local[lancamento.id] = lancamento;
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
    _local.remove(id);
    _sombra.remove(id);
    _sujos.remove(id);
    _recusados.remove(id);
    mesa?.apagar(id);
    notifyListeners();
  }

  void aplicarRecusa(String id) {
    _recusados.add(id);
    _local.remove(id);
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
      final lancamento = _sombra[id];
      if (lancamento == null) {
        continue;
      }
      mesa!.aplicar(lancamento);
      _sujos.remove(id);
    }
    _local
      ..clear()
      ..addAll(mesa!.docs);
    for (final id in _recusados) {
      _local.remove(id);
    }
    for (final entrada in mesa!.docs.entries) {
      if (!_recusados.contains(entrada.key)) {
        _sombra[entrada.key] = entrada.value;
      }
    }
    jaHouveDescarga = true;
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
    _local
      ..clear()
      ..addEntries(lancamentos.map((lancamento) => MapEntry(lancamento.id, lancamento)));
    for (final lancamento in lancamentos) {
      if (!_recusados.contains(lancamento.id)) {
        _sombra[lancamento.id] = lancamento;
      }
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
    jaHouveDescarga = true;
    notifyListeners();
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
