import 'package:material_ui/material_ui.dart';

import '../domain/lancamento.dart';
import 'tema.dart';
import 'venda_tela.dart';

class PeriodoTela extends StatelessWidget {
  const PeriodoTela({
    super.key,
    required this.deps,
    required this.aoCorrigir,
    required this.aoApagar,
  });

  final FeiraDeps deps;
  final void Function(Lancamento lancamento) aoCorrigir;
  final Future<void> Function(Lancamento lancamento) aoApagar;

  @override
  Widget build(BuildContext context) {
    return const Text('Período', style: estiloTitulo);
  }
}
