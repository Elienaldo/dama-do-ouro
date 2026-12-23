import 'package:material_ui/material_ui.dart';

import '../domain/catalogo.dart';
import '../domain/data_civil.dart';
import '../domain/dinheiro.dart';
import '../domain/lancamento.dart';
import '../domain/ledger_rules.dart';
import '../store/memoria_livro.dart';
import 'acoes_lancamento.dart';
import 'produto_visual.dart';
import 'tema.dart';
import 'venda_tela.dart';

class _LoteEdicao {
  _LoteEdicao()
    : busca = TextEditingController(),
      valor = TextEditingController();

  String categoriaId = '';
  final TextEditingController busca;
  final TextEditingController valor;
  int dourado = 0;
  int prateado = 0;
  bool aberto = false;

  void dispose() {
    busca.dispose();
    valor.dispose();
  }
}

class CompraTela extends StatefulWidget {
  const CompraTela({
    super.key,
    required this.deps,
    required this.larga,
    this.edicao,
    this.aoSalvarEdicao,
    this.aoCorrigir,
    this.aoApagar,
  });

  final FeiraDeps deps;
  final bool larga;
  final Lancamento? edicao;
  final VoidCallback? aoSalvarEdicao;
  final void Function(Lancamento lancamento)? aoCorrigir;
  final Future<void> Function(Lancamento lancamento)? aoApagar;

  @override
  State<CompraTela> createState() => CompraTelaState();
}

class CompraTelaState extends State<CompraTela> {
  late final TextEditingController _data;
  final List<_LoteEdicao> _lotes = [];
  String? _aviso;
  bool _ocupado = false;
  String? _id;
  final _listaPecas = GlobalKey();

  @override
  void initState() {
    super.initState();
    _data = TextEditingController(text: widget.deps.hoje.iso);
    final edicao = widget.edicao;
    if (edicao != null && edicao.tipo == 'compra') {
      _id = edicao.id;
      _data.text = edicao.data.iso;
      for (final linha in edicao.linhas) {
        final lote = _LoteEdicao();
        lote.categoriaId = linha.categoriaId;
        lote.busca.text = _nomeDe(linha.categoriaId);
        lote.valor.text = centavosParaCampo(linha.valorUnitarioCentavos);
        lote.dourado = linha.qtdDourado;
        lote.prateado = linha.qtdPrateado;
        _lotes.add(lote);
      }
    }
    if (_lotes.isEmpty) {
      _lotes.add(_LoteEdicao());
    }
  }

  @override
  void dispose() {
    _data.dispose();
    for (final lote in _lotes) {
      lote.dispose();
    }
    super.dispose();
  }

  String _nomeDe(String categoriaId) {
    for (final categoria in widget.deps.store.catalogo.categorias) {
      if (categoria.id == categoriaId) {
        return categoria.nome;
      }
    }
    return categoriaId;
  }

  List<LinhaCompra> get _linhas => [
    for (final lote in _lotes)
      LinhaCompra(
        categoriaId: lote.categoriaId,
        valorUnitarioCentavos: centavosDeTexto(lote.valor.text) ?? 0,
        qtdDourado: lote.dourado,
        qtdPrateado: lote.prateado,
      ),
  ];

  int get _pecas => _linhas.fold(0, (soma, linha) => soma + linha.quantidade);

  int get _totalCentavos =>
      _linhas.fold(0, (soma, linha) => soma + linha.valorTotalCentavos);

  void _escolherTipo(int indice, Categoria categoria) {
    setState(() {
      _lotes[indice].categoriaId = categoria.id;
      _lotes[indice].busca.text = categoria.nome;
      _lotes[indice].aberto = false;
    });
  }

  void _criarTipo(int indice) {
    final nome = _lotes[indice].busca.text.trim();
    if (nome.isEmpty) {
      return;
    }
    final usados = widget.deps.store.catalogo.categorias
        .map((categoria) => categoria.id)
        .toSet();
    final categoria = Categoria(idEstavel(nome, usados), nome);
    widget.deps.store.salvarCatalogo(
      Catalogo(
        categorias: [...widget.deps.store.catalogo.categorias, categoria],
        tipos: widget.deps.store.catalogo.tipos,
      ),
    );
    _escolherTipo(indice, categoria);
  }

  void _resolverTipos() {
    for (final lote in _lotes) {
      if (lote.categoriaId.isNotEmpty) {
        continue;
      }
      final busca = lote.busca.text.trim().toLowerCase();
      if (busca.isEmpty) {
        continue;
      }
      final achados = LedgerRules.buscarTipos(
        widget.deps.store.catalogo,
        lote.busca.text,
      );
      if (achados.length == 1) {
        lote.categoriaId = achados.single.id;
        lote.busca.text = achados.single.nome;
        lote.aberto = false;
      }
    }
  }

  void _mostrar(String texto) {
    setState(() => _aviso = texto);
    if (mounted) {
      avisar(context, texto);
    }
  }

  Future<void> salvar() async {
    if (_ocupado) {
      return;
    }
    _resolverTipos();
    final edicao = widget.edicao;
    if (edicao != null && !widget.deps.store.contemId(edicao.id)) {
      _mostrar(LedgerRules.fraseFalhaLocal);
      return;
    }
    final recusa = LedgerRules.recusaCompra(_linhas);
    if (recusa != null) {
      _mostrar(recusa);
      return;
    }
    final data = DataCivil.analisar(_data.text);
    if (data == null) {
      _mostrar(LedgerRules.fraseData);
      return;
    }
    _ocupado = true;
    _id ??= widget.deps.novoId();
    setState(() {});
    try {
      await widget.deps.store.salvar(
        Lancamento.compra(id: _id!, data: data, linhas: _linhas),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _ocupado = false;
        _id = null;
        _aviso = LedgerRules.fraseCompraSalva;
        for (final lote in _lotes) {
          lote.dispose();
        }
        _lotes
          ..clear()
          ..add(_LoteEdicao());
        _data.text = widget.deps.hoje.iso;
      });
      avisar(context, LedgerRules.fraseCompraSalva);
      widget.aoSalvarEdicao?.call();
      prepararProximoLancamento(chavePecas: _listaPecas);
    } on FalhaLocal {
      if (!mounted) {
        return;
      }
      setState(() => _ocupado = false);
      _mostrar(LedgerRules.fraseFalhaLocal);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _ocupado = false);
      _mostrar(LedgerRules.fraseFalhaLocal);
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
        Text('Compra do lote', style: tituloDama(context)),
        const SizedBox(height: 12),
        Heroi(
          rotulo: 'Total investido',
          valor: reais(_totalCentavos),
          sub: '$_pecas peças no lote',
        ),
        CampoTexto(
          rotulo: 'Data da compra',
          controller: _data,
          onChanged: (_) => setState(() {}),
          campoKey: const Key('data-compra'),
          data: true,
        ),
        for (var i = 0; i < _lotes.length; i++) _cartaoLote(i, store.catalogo),
        OutlinedButton(
          key: const Key('adicionar-lote'),
          onPressed: () => setState(() => _lotes.add(_LoteEdicao())),
          style: OutlinedButton.styleFrom(
            foregroundColor: vinho,
            side: const BorderSide(color: vinho, style: BorderStyle.solid),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('+ Adicionar lote'),
        ),
        const SizedBox(height: 12),
        Cartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Total de peças')),
                  Text('$_pecas', key: const Key('compra-total-pecas')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Expanded(child: Text('Valor total da compra')),
                  Text(
                    reais(_totalCentavos),
                    key: const Key('compra-valor-total'),
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 26,
                      color: vinho,
                    ),
                  ),
                ],
              ),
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
        if (_aviso != null)
          Padding(padding: const EdgeInsets.only(top: 8), child: Text(_aviso!)),
        const SizedBox(height: 16),
        Cartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Compras salvas',
                style: TextStyle(fontFamily: 'Georgia', fontSize: 25),
              ),
              if (store.compras.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Nenhuma compra salva ainda.'),
                ),
              for (final compra in store.compras)
                AcoesLancamento(
                  chaveCartao: Key('compra-salva-${compra.id}'),
                  lancamento: compra.lancamento,
                  prefixo: 'compra-',
                  aoCorrigir: () => widget.aoCorrigir?.call(compra.lancamento),
                  aoApagar: () => widget.aoApagar?.call(compra.lancamento),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cartaoLote(int indice, Catalogo catalogo) {
    final lote = _lotes[indice];
    final achados = LedgerRules.buscarTipos(catalogo, lote.busca.text);
    final criar = LedgerRules.oferecerCriarTipo(catalogo, lote.busca.text);
    final unitario = centavosDeTexto(lote.valor.text) ?? 0;
    final qtd = lote.dourado + lote.prateado;
    return Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Lote ${indice + 1}',
                  style: const TextStyle(fontFamily: 'Georgia', fontSize: 25),
                ),
              ),
              TextButton(
                onPressed: () => setState(() {
                  if (_lotes.length == 1) {
                    _lotes.first.categoriaId = '';
                    _lotes.first.busca.clear();
                    _lotes.first.valor.clear();
                    _lotes.first.dourado = 0;
                    _lotes.first.prateado = 0;
                    _lotes.first.aberto = false;
                  } else {
                    _lotes.removeAt(indice).dispose();
                  }
                }),
                child: const Text('remover'),
              ),
            ],
          ),
          KeyedSubtree(
            key: indice == 0 ? _listaPecas : null,
            child: CampoTexto(
              rotulo: 'Tipo de peça (seletor com busca)',
              controller: lote.busca,
              teclado: TextInputType.text,
              onChanged: (_) => setState(() => lote.aberto = true),
              campoKey: Key('lote-busca-$indice'),
            ),
          ),
          if (lote.aberto) ...[
            for (final categoria in achados)
              TextButton(
                key: Key('lote-opcao-$indice-${categoria.id}'),
                onPressed: () => _escolherTipo(indice, categoria),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(categoria.nome),
                ),
              ),
            if (criar)
              TextButton(
                key: Key('lote-criar-$indice'),
                onPressed: () => _criarTipo(indice),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Criar “${lote.busca.text.trim()}”'),
                ),
              ),
          ],
          CampoTexto(
            rotulo: 'Valor unitário de compra (R\$)',
            controller: lote.valor,
            onChanged: (_) => setState(() {}),
            campoKey: Key('lote-unitario-$indice'),
          ),
          Row(
            children: [
              Expanded(
                child: VarianteProduto(
                  acabamento: acabamentoDourado,
                  rotulo: 'Qtd Dourado',
                  quantidade: lote.dourado,
                  menosKey: Key('compra-menos-$indice-dourado'),
                  maisKey: Key('compra-mais-$indice-dourado'),
                  quantidadeKey: Key('compra-qtd-$indice-dourado'),
                  aoMenos: () => setState(() {
                    lote.dourado = lote.dourado > 0 ? lote.dourado - 1 : 0;
                  }),
                  aoMais: () => setState(() => lote.dourado += 1),
                  aoDigitar: (valor) => setState(() {
                    lote.dourado = valor < 0 ? 0 : valor;
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VarianteProduto(
                  acabamento: acabamentoPrateado,
                  rotulo: 'Qtd Prateado',
                  quantidade: lote.prateado,
                  menosKey: Key('compra-menos-$indice-prateado'),
                  maisKey: Key('compra-mais-$indice-prateado'),
                  quantidadeKey: Key('compra-qtd-$indice-prateado'),
                  aoMenos: () => setState(() {
                    lote.prateado = lote.prateado > 0 ? lote.prateado - 1 : 0;
                  }),
                  aoMais: () => setState(() => lote.prateado += 1),
                  aoDigitar: (valor) => setState(() {
                    lote.prateado = valor < 0 ? 0 : valor;
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Total do lote: $qtd peças · ${reais(qtd * unitario)}',
            key: Key('lote-total-$indice'),
          ),
        ],
      ),
    );
  }
}
