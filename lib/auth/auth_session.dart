import 'package:flutter/foundation.dart';

class FalhaAcesso implements Exception {
  const FalhaAcesso();
}

class FalhaRede implements Exception {
  const FalhaRede();
}

class MemoriaAuth extends ChangeNotifier {
  MemoriaAuth({this.sessao = false, this.rede = true});

  bool sessao;
  bool rede;
  int pedidosDeLink = 0;

  bool get temSessao => sessao;
  bool get temRede => rede;

  Future<void> entrar(String email, String senha) async {
    if (!rede) {
      throw const FalhaRede();
    }
    final limpo = email.trim();
    final arroba = limpo.indexOf('@');
    if (arroba <= 0 || !limpo.substring(arroba).contains('.') || senha.isEmpty) {
      throw const FalhaAcesso();
    }
    sessao = true;
    notifyListeners();
  }

  void sair() {
    sessao = false;
    notifyListeners();
  }
}
