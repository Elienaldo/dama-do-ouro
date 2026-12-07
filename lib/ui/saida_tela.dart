import 'package:material_ui/material_ui.dart';

import 'tema.dart';
import 'venda_tela.dart';

class SaidaTela extends StatelessWidget {
  const SaidaTela({super.key, required this.deps});

  final FeiraDeps deps;

  @override
  Widget build(BuildContext context) {
    return const Text('Saída por categoria', style: estiloTitulo);
  }
}
