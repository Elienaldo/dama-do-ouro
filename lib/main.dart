import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'auth/auth_session.dart';
import 'auth/firebase_acesso.dart';
import 'store/firestore_livro.dart';
import 'store/gerador_de_ids.dart';
import 'store/memoria_livro.dart';
import 'ui/feira_app.dart';
import 'ui/venda_tela.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final ids = await _idsDoCelular();
  final firebase = await _tentarFirebase();
  if (firebase == null) {
    runApp(
      FeiraApp(
        deps: FeiraDeps(
          store: MemoriaLivro(),
          auth: MemoriaAuth(sessao: false, rede: false),
          agora: DateTime.now,
          novoId: ids.proximo,
          abrirUrl: _abrirUrl,
          firebaseConfigurado: false,
        ),
      ),
    );
    return;
  }
  final loja = await FirestoreLivro.abrir(firebase);
  final acesso = FirebaseAcesso(FirebaseAuth.instance);
  acesso.rede = await _temRede();
  runApp(
    FeiraApp(
      deps: FeiraDeps(
        store: loja,
        auth: acesso,
        agora: DateTime.now,
        novoId: ids.proximo,
        abrirUrl: _abrirUrl,
      ),
    ),
  );
}

Future<FirebaseFirestore?> _tentarFirebase() async {
  try {
    await Firebase.initializeApp();
    return FirebaseFirestore.instance;
  } catch (_) {
    return null;
  }
}

Future<bool> _temRede() async {
  try {
    final resposta = await InternetAddress.lookup('firebase.google.com');
    return resposta.isNotEmpty && resposta.first.rawAddress.isNotEmpty;
  } on SocketException {
    return false;
  }
}

Future<void> _abrirUrl(Uri url) async {
  await launchUrl(url, mode: LaunchMode.externalApplication);
}

Future<GeradorDeIds> _idsDoCelular() async {
  final prefs = await SharedPreferences.getInstance();
  return GeradorDeIds.abrir(
    {
      'aparelho': prefs.getString('dama.aparelho') ?? '',
      'proximo': prefs.getInt('dama.proximoId') ?? 1,
    },
    gravar: (aparelho, proximo) {
      unawaited(prefs.setString('dama.aparelho', aparelho));
      unawaited(prefs.setInt('dama.proximoId', proximo));
    },
  );
}
