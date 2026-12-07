import 'package:firebase_auth/firebase_auth.dart';

import 'auth_session.dart';
import 'conta_unica.dart';

class FirebaseAcesso extends MemoriaAuth {
  FirebaseAcesso(this._auth)
    : super(sessao: _auth.currentUser != null, rede: true);

  final FirebaseAuth _auth;

  @override
  bool get temSessao => _auth.currentUser != null;

  @override
  Future<void> entrar(String email, String senha) async {
    if (!rede) {
      throw const FalhaRede();
    }
    final limpo = email.trim();
    try {
      await _auth.signInWithEmailAndPassword(email: limpo, password: senha);
    } on FirebaseAuthException catch (erro) {
      if (erro.code == 'invalid-credential' ||
          erro.code == 'user-not-found' ||
          erro.code == 'invalid-login-credentials' ||
          erro.code == 'wrong-password') {
        await _auth.createUserWithEmailAndPassword(
          email: limpo,
          password: senha,
        );
      } else if (erro.code == 'network-request-failed') {
        rede = false;
        throw const FalhaRede();
      } else {
        rethrow;
      }
    }
    final uid = _auth.currentUser?.uid ?? '';
    if (uidsLiberados.isNotEmpty && !uidsLiberados.contains(uid)) {
      await _auth.signOut();
      throw const FalhaAcesso();
    }
    sessao = temSessao;
    notifyListeners();
  }
}
