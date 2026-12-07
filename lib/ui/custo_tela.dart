import 'package:material_ui/material_ui.dart';

import '../domain/lancamento.dart';
import 'tema.dart';
import 'venda_tela.dart';

class CustoTela extends StatelessWidget {
  const CustoTela({super.key, required this.deps, this.edicao, this.aoSalvarEdicao});

  final FeiraDeps deps;
  final Lancamento? edicao;
  final VoidCallback? aoSalvarEdicao;

  @override
  Widget build(BuildContext context) {
    return const Text('Novo custo', style: estiloTitulo);
  }
}
