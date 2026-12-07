import 'package:material_ui/material_ui.dart';

import '../domain/catalogo.dart';
import '../domain/data_civil.dart';
import '../domain/dinheiro.dart';
import '../domain/lancamento.dart';
import '../domain/ledger_rules.dart';
import '../store/memoria_livro.dart';
import 'tema.dart';
import 'venda_tela.dart';

class CompraTela extends StatefulWidget {
  const CompraTela({super.key, required this.deps, required this.larga, this.edicao, this.aoSalvarEdicao});

  final FeiraDeps deps;
  final bool larga;
  final Lancamento? edicao;
  final VoidCallback? aoSalvarEdicao;

  @override
  State<CompraTela> createState() => CompraTelaState();
}

class CompraTelaState extends State<CompraTela> {
  final Map<String, TextEditingController> _valores = {};
  final Map<String, int> _qtd = {};
  late final TextEditingController _data;
  String? _aviso;
  bool _ocupado = false;
  String? _id;

  @override
  void initState() {
    super.initState();
    _data = TextEditingController(text: widget.deps.hoje.iso);
    for (final categoria in widget.deps.store.catalogo.categorias) {
      _valores[categoria.id] = TextEditingController(text: '0,00');
    }
    final edicao = widget.edicao;
    if (edicao != null && edicao.tipo == 'compra') {
      _id = edicao.id;
      _data.text = edicao.data.iso;
      for (final linha in edicao.linhas) {
        _valores[linha.categoriaId]?.text = centavosParaCampo(linha.valorCentavos);
        _qtd['${linha.categoriaId}|$acabamentoDourado'] = linha.dourado;
        _qtd['${linha.categoriaId}|$acabamentoPrateado'] = linha.prateado;
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _valores.values) {
      controller.dispose();
    }
    _data.dispose();
    super.dispose();
  }

  int _quantidade(String categoriaId, String acabamento) => _qtd['$categoriaId|$acabamento'] ?? 0;

  int get _totalCentavos => _valores.values.fold(0, (soma, controller) => soma + (centavosDeTexto(controller.text) ?? 0));

  int get _pecas => _qtd.values.fold(0, (soma, valor) => soma + valor);

  List<LinhaCompra> get _linhas => [
    for (final categoria in widget.deps.store.catalogo.categorias)
      LinhaCompra(
        categoriaId: categoria.id,
        valorCentavos: centavosDeTexto(_valores[categoria.id]!.text) ?? 0,
        dourado: _quantidade(categoria.id, acabamentoDourado),
        prateado: _quantidade(categoria.id, acabamentoPrateado),
      ),
  ];

  Future<void> salvar() async {
    if (_ocupado) {
      return;
    }
    final recusa = LedgerRules.recusaCompra(_linhas);
    if (recusa != null) {
      setState(() => _aviso = recusa);
      return;
    }
    final data = DataCivil.analisar(_data.text);
    if (data == null) {
      setState(() => _aviso = LedgerRules.fraseData);
      return;
    }
    _ocupado = true;
    _id ??= widget.deps.novoId();
    setState(() {});
    try {
      await widget.deps.store.salvar(Lancamento.compra(id: _id!, data: data, linhas: _linhas));
      if (!mounted) {
        return;
      }
      setState(() {
        _ocupado = false;
        _id = null;
        _aviso = LedgerRules.fraseCompraSalva;
        _qtd.clear();
        for (final controller in _valores.values) {
          controller.text = '0,00';
        }
        _data.text = widget.deps.hoje.iso;
      });
      widget.aoSalvarEdicao?.call();
    } on FalhaLocal {
      if (!mounted) {
        return;
      }
      setState(() {
        _ocupado = false;
        _aviso = LedgerRules.fraseFalhaLocal;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.deps.store;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!store.jaHouveDescarga)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(LedgerRules.fraseSemDescarga),
          ),
        const Text('Compra do lote', style: estiloTitulo),
        const SizedBox(height: 12),
        Heroi(rotulo: 'Total investido', valor: reais(_totalCentavos), sub: '$_pecas peças no lote'),
        grade(
          larga: widget.larga,
          esquerda: Cartao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Peças do lote', style: TextStyle(fontFamily: 'Georgia', fontSize: 25)),
                for (final categoria in store.catalogo.categorias)
                  _CategoriaCompra(
                    categoria: categoria,
                    valor: _valores[categoria.id]!,
                    dourado: _quantidade(categoria.id, acabamentoDourado),
                    prateado: _quantidade(categoria.id, acabamentoPrateado),
                    aoValor: () => setState(() {}),
                    aoPasso: (acabamento, delta) {
                      final chave = '${categoria.id}|$acabamento';
                      final atual = _qtd[chave] ?? 0;
                      setState(() => _qtd[chave] = atual + delta < 0 ? 0 : atual + delta);
                    },
                  ),
              ],
            ),
          ),
          direita: Cartao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Pagamento do lote', style: TextStyle(fontFamily: 'Georgia', fontSize: 25)),
                CampoTexto(
                  rotulo: 'Data do pagamento',
                  controller: _data,
                  onChanged: (_) => setState(() {}),
                  campoKey: const Key('data-compra'),
                ),
                const Text(
                  'Informe o valor total de cada categoria e distribua as peças entre os acabamentos.',
                ),
                const SizedBox(height: 8),
                Text('Total ${reais(_totalCentavos)}'),
                const SizedBox(height: 12),
                ElevatedButton(
                  key: const Key('salvar-compra'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: vinho,
                    foregroundColor: const Color(0xFFFFFFFF),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _ocupado ? null : salvar,
                  child: const Text('Salvar compra'),
                ),
              ],
            ),
          ),
        ),
        if (_aviso != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_aviso!)),
      ],
    );
  }
}

class _CategoriaCompra extends StatelessWidget {
  const _CategoriaCompra({
    required this.categoria,
    required this.valor,
    required this.dourado,
    required this.prateado,
    required this.aoValor,
    required this.aoPasso,
  });

  final Categoria categoria;
  final TextEditingController valor;
  final int dourado;
  final int prateado;
  final VoidCallback aoValor;
  final void Function(String acabamento, int delta) aoPasso;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(categoria.nome, style: const TextStyle(fontFamily: 'Georgia', fontSize: 16)),
          const Text('Valor da categoria'),
          CampoTexto(
            rotulo: 'Valor em reais',
            controller: valor,
            onChanged: (_) => aoValor(),
            campoKey: Key('valor-${categoria.id}'),
          ),
          Row(
            children: [
              _passo(acabamentoDourado, dourado),
              _passo(acabamentoPrateado, prateado),
            ],
          ),
        ],
      ),
    );
  }

  Widget _passo(String acabamento, int quantidade) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rotuloAcabamento[acabamento]!),
          Row(
            children: [
              TextButton(
                key: Key('compra-menos-${categoria.id}-$acabamento'),
                onPressed: () => aoPasso(acabamento, -1),
                child: Text(menosConta, style: TextStyle(color: quantidade > 0 ? vinho : maisDesligado, fontSize: 22)),
              ),
              Text('$quantidade', key: Key('compra-qtd-${categoria.id}-$acabamento')),
              TextButton(
                key: Key('compra-mais-${categoria.id}-$acabamento'),
                onPressed: () => aoPasso(acabamento, 1),
                child: const Text('+', style: TextStyle(color: vinho, fontSize: 22)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
