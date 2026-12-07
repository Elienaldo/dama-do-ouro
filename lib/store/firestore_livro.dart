import 'dart:async';
import 'dart:convert';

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
    _db.collection('lancamentos').snapshots().listen((snap) {
      final remotos = <String, Lancamento>{};
      for (final doc in snap.docs) {
        remotos[doc.id] = Lancamento.fromMap(doc.id, Map<String, Object?>.from(doc.data()));
      }
      aplicarSnapshotRemoto(remotos, vindoDoServidor: !snap.metadata.isFromCache);
    }, onError: (_) {});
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
    _db.doc('config/versao').snapshots().listen((snap) {
      versaoFromCache = snap.metadata.isFromCache;
      if (snap.exists && snap.data() != null) {
        versao = VersaoPublicada.fromMap(Map<String, Object?>.from(snap.data()!));
      }
      notifyListeners();
    }, onError: (_) {});
  }

  @override
  Future<void> salvar(Lancamento lancamento) async {
    await super.salvar(lancamento);
    await _persistirSombra();
    unawaited(
      _db.collection('lancamentos').doc(lancamento.id).set(Map<String, dynamic>.from(lancamento.toMap())).then(
        (_) {},
        onError: (Object _) => aplicarRecusa(lancamento.id),
      ),
    );
  }

  @override
  Future<void> apagar(String id) async {
    await super.apagar(id);
    await _persistirSombra();
    unawaited(_db.collection('lancamentos').doc(id).delete());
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

  Future<void> _persistirSombra() async {
    final prefs = await SharedPreferences.getInstance();
    final lista = [
      for (final lancamento in sombra) {'id': lancamento.id, 'doc': lancamento.toMap()},
    ];
    await prefs.setString('dama.sombra', jsonEncode(lista));
  }

  Future<void> _carregarSombra() async {
    final prefs = await SharedPreferences.getInstance();
    final bruto = prefs.getString('dama.sombra');
    if (bruto == null || bruto.isEmpty) {
      return;
    }
    final lista = jsonDecode(bruto) as List<Object?>;
    final docs = <Lancamento>[];
    for (final item in lista) {
      final mapa = Map<String, Object?>.from(item as Map);
      final id = mapa['id']! as String;
      final doc = Map<String, Object?>.from(mapa['doc']! as Map);
      docs.add(Lancamento.fromMap(id, doc));
    }
    reterSombra(docs);
  }
}
