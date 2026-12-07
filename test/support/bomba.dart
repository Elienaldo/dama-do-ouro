import 'package:dama_do_ouro/auth/auth_session.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:dama_do_ouro/ui/feira_app.dart';
import 'package:dama_do_ouro/ui/venda_tela.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class SequenciaIds {
  int n = 0;

  String proximo() {
    n += 1;
    return 'id-$n';
  }
}

Future<FeiraDeps> bomba(
  WidgetTester tester, {
  MemoriaLivro? store,
  MemoriaAuth? auth,
  DateTime Function()? agora,
  String Function()? novoId,
  Size size = const Size(390, 844),
  void Function(Uri url)? abrirUrl,
  int versionCode = 1,
  bool firebaseConfigurado = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final deps = FeiraDeps(
    store: store ?? MemoriaLivro(jaHouveDescarga: true),
    auth: auth ?? MemoriaAuth(sessao: true, rede: true),
    agora: agora ?? () => DateTime(2026, 12, 20, 12),
    novoId: novoId ?? SequenciaIds().proximo,
    abrirUrl: abrirUrl,
    versionCode: versionCode,
    firebaseConfigurado: firebaseConfigurado,
  );
  await tester.pumpWidget(FeiraApp(deps: deps));
  await tester.pump();
  return deps;
}
