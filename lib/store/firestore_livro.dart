import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/catalogo.dart';
import '../domain/lancamento.dart';
import 'memoria_livro.dart';

class FirestoreLivro extends MemoriaLivro {
  FirestoreLivro(this._db) : super(jaHouveDescarga: false, temRede: true);

  final FirebaseFirestore _db;

  static Settings cacheDaFeira() {
    return const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  static Future<FirestoreLivro> abrir(FirebaseFirestore db) async {
    db.settings = cacheDaFeira();
    final loja = FirestoreLivro(db);
    await loja._carregarSombra();
    loja._ouvir();
    return loja;
  }

  void _ouvir() {
    _ouvirColecao('compras');
    _ouvirColecao('vendas');
    _ouvirColecao('custos');
    _db.doc('config/reparticao').snapshots().listen((snap) {
      if (!snap.exists || snap.data() == null) {
        reparticao = null;
      } else {
        reparticao = Reparticao.fromMap(Map<String, Object?>.from(snap.data()!));
      }
      notifyListeners();
    }, onError: (_) {});
    _db.doc('config/catalogo').snapshots().listen((snap) {
      if (snap.exists && snap.data() != null) {
        catalogo = Catalogo.fromMap(Map<String, Object?>.from(snap.data()!));
      }
      notifyListeners();
    }, onError: (_) {});
    _db.doc('config/versao').snapshots(includeMetadataChanges: true).listen((snap) {
      versaoFromCache = snap.metadata.isFromCache;
      if (snap.exists && snap.data() != null) {
        versao = VersaoPublicada.fromMap(Map<String, Object?>.from(snap.data()!));
      }
      notifyListeners();
    }, onError: (_) {});
  }

  void _ouvirColecao(String colecao) {
    _db.collection(colecao).snapshots(includeMetadataChanges: true).listen((snap) {
      final remotos = <String, Lancamento>{};
      for (final doc in snap.docs) {
        remotos[doc.id] = Lancamento.fromColecao(
          colecao,
          doc.id,
          Map<String, Object?>.from(doc.data()),
        );
      }
      aplicarSnapshotColecao(colecao, remotos, vindoDoServidor: !snap.metadata.isFromCache);
    }, onError: (_) {});
  }

  @override
  Future<void> salvar(Lancamento lancamento) async {
    await super.salvar(lancamento);
    await _persistirSombra();
    unawaited(
      _db.collection(_colecaoDe(lancamento.tipo)).doc(lancamento.id).set(
        Map<String, dynamic>.from(lancamento.toMap()),
      ).then(
        (_) => confirmarNoServidor(lancamento.id, lancamento),
        onError: (Object _) => aplicarRecusa(lancamento.id),
      ),
    );
  }

  @override
  Future<void> apagar(String id) async {
    final atual = lancamentos.where((item) => item.id == id);
    final tipo = atual.isEmpty ? null : atual.first.tipo;
    await super.apagar(id);
    await _persistirSombra();
    if (tipo != null) {
      unawaited(_db.collection(_colecaoDe(tipo)).doc(id).delete());
    }
  }

  @override
  Future<String?> salvarReparticao(int investir, int reservar, int retirar) async {
    final erro = await super.salvarReparticao(investir, reservar, retirar);
    if (erro == null && reparticao != null) {
      unawaited(_db.doc('config/reparticao').set(Map<String, dynamic>.from(reparticao!.toMap())));
    }
    return erro;
  }

  @override
  void salvarCatalogo(Catalogo novo) {
    super.salvarCatalogo(novo);
    unawaited(_db.doc('config/catalogo').set(Map<String, dynamic>.from(novo.toMap())));
  }

  @override
  void aplicarRecusa(String id) {
    super.aplicarRecusa(id);
    unawaited(_persistirSombra());
  }

  String _colecaoDe(String tipo) {
    switch (tipo) {
      case 'compra':
        return 'compras';
      case 'venda':
        return 'vendas';
      case 'custo':
        return 'custos';
      default:
        throw StateError('tipo desconhecido: $tipo');
    }
  }

  Future<void> _persistirSombra() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('dama.copia', codificarCopia());
  }

  Future<void> _carregarSombra() async {
    final prefs = await SharedPreferences.getInstance();
    final bruto = prefs.getString('dama.copia');
    if (bruto == null || bruto.isEmpty) {
      return;
    }
    decodificarCopia(bruto);
  }
}
