import 'package:material_ui/material_ui.dart';

import '../domain/dinheiro.dart';
import '../domain/lancamento.dart';
import 'tema.dart';

class AcoesLancamento extends StatelessWidget {
  const AcoesLancamento({
    super.key,
    required this.lancamento,
    required this.aoCorrigir,
    required this.aoApagar,
    this.aoCancelar,
    this.prefixo = '',
    this.chaveCartao,
  });

  final Lancamento lancamento;
  final VoidCallback aoCorrigir;
  final VoidCallback aoApagar;
  final VoidCallback? aoCancelar;
  final String prefixo;
  final Key? chaveCartao;

  @override
  Widget build(BuildContext context) {
    final cancelada = lancamento.tipo == 'venda' && lancamento.cancelada;
    return Padding(
      key: chaveCartao,
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            detalheLancamento(lancamento),
            style: TextStyle(
              color: cancelada ? muted : tinta,
              decoration: cancelada ? TextDecoration.lineThrough : null,
            ),
          ),
          if (cancelada)
            Text(
              'Cancelada · ${lancamento.motivoCancelamento}',
              style: const TextStyle(color: muted),
            ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (!cancelada &&
                  lancamento.tipo == 'venda' &&
                  aoCancelar != null)
                _botao(
                  chave: Key('${prefixo}cancelar-${lancamento.id}'),
                  rotulo: 'Cancelar',
                  aoTocar: aoCancelar!,
                ),
              if (!cancelada)
                _botao(
                  chave: Key('${prefixo}corrigir-${lancamento.id}'),
                  rotulo: 'Corrigir',
                  aoTocar: aoCorrigir,
                ),
              _botao(
                chave: Key('${prefixo}apagar-${lancamento.id}'),
                rotulo: 'Apagar',
                aoTocar: aoApagar,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _botao({
    required Key chave,
    required String rotulo,
    required VoidCallback aoTocar,
  }) {
    return OutlinedButton(
      key: chave,
      onPressed: aoTocar,
      style: OutlinedButton.styleFrom(
        foregroundColor: vinho,
        minimumSize: const Size(96, 48),
        side: const BorderSide(color: vinho),
      ),
      child: Text(rotulo),
    );
  }
}

String detalheLancamento(Lancamento lancamento) {
  switch (lancamento.tipo) {
    case 'venda':
      return '${lancamento.data.iso} · venda · ${reais(lancamento.liquidoCentavos ?? 0)}';
    case 'compra':
      final pecas = lancamento.comoCompra.pecas;
      return '${lancamento.data.iso} · compra · $pecas peças · ${reais(lancamento.comoCompra.valorTotalCentavos)}';
    default:
      return '${lancamento.data.iso} · custo · ${reais(lancamento.valorCentavos ?? 0)}';
  }
}
