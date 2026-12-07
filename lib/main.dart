import 'package:material_ui/material_ui.dart';

import 'auth/auth_session.dart';
import 'store/memoria_livro.dart';
import 'ui/feira_app.dart';
import 'ui/venda_tela.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final ids = _Ids();
  runApp(
    FeiraApp(
      deps: FeiraDeps(
        store: MemoriaLivro(jaHouveDescarga: false),
        auth: MemoriaAuth(sessao: false, rede: true),
        agora: DateTime.now,
        novoId: ids.proximo,
        firebaseConfigurado: false,
      ),
    ),
  );
}

class _Ids {
  int _n = 0;

  String proximo() {
    _n += 1;
    return 'atendimento-$_n';
  }
}
