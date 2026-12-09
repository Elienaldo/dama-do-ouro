import 'package:material_ui/material_ui.dart';

import '../auth/auth_session.dart';
import '../domain/catalogo.dart';
import '../domain/data_civil.dart';
import '../domain/dinheiro.dart';
import '../domain/lancamento.dart';
import '../domain/ledger_rules.dart';
import '../store/memoria_livro.dart';
import 'tema.dart';
import 'produto_visual.dart';

class FeiraDeps {
  FeiraDeps({
    required this.store,
    required this.auth,
    required this.agora,
    required this.novoId,
    this.versionCode = 1,
    this.abrirUrl,
    this.firebaseConfigurado = true,
  });

  final MemoriaLivro store;
  final MemoriaAuth auth;
  final DateTime Function() agora;
  final String Function() novoId;
  final int versionCode;
  final void Function(Uri url)? abrirUrl;
  final bool firebaseConfigurado;
  final Set<int> versoesDispensadas = {};

  DataCivil get hoje => DataCivil.doRelogio(agora());
}

class VendaTela extends StatefulWidget {
  const VendaTela({
    super.key,
    required this.deps,
    required this.larga,
    required this.aoAbrirResumo,
    this.edicao,
    this.aoSalvarEdicao,
  });

  final FeiraDeps deps;
  final bool larga;
  final VoidCallback aoAbrirResumo;
  final Lancamento? edicao;
  final VoidCallback? aoSalvarEdicao;

  @override
  State<VendaTela> createState() => VendaTelaState();
}

class VendaTelaState extends State<VendaTela> {
  final _bruto = TextEditingController();
  final _percentual = TextEditingController(text: '0');
  final _fixo = TextEditingController(text: '0,00');
  final _taxa = TextEditingController(text: '3,36');
  final _data = TextEditingController();
  final Map<String, int> _qtd = {};
  String _forma = formaInicial;
  int _taxaBps = taxaInicialBps;
  int _descontoCentavos = 0;
  String? _id;
  bool _ocupado = false;
  String? _aviso;
  final Map<String, String> _avisosPasso = {};

  @override
  void initState() {
    super.initState();
    final edicao = widget.edicao;
    if (edicao != null && edicao.tipo == 'venda') {
      _id = edicao.id;
      _bruto.text = centavosParaCampo(edicao.brutoCentavos ?? 0);
      _descontoCentavos = edicao.descontoCentavos ?? 0;
      _fixo.text = centavosParaCampo(_descontoCentavos);
      _taxaBps = edicao.taxaBps ?? taxaInicialBps;
      _taxa.text = campoPercentual(_taxaBps);
      _forma = edicao.forma ?? formaInicial;
      _data.text = edicao.data.iso;
      for (final item in edicao.itens) {
        _qtd['${item.categoriaId}|${item.acabamento}'] = item.quantidade;
      }
      final bruto = edicao.brutoCentavos ?? 0;
      _percentual.text = campoPercentual(
        bruto == 0 ? 0 : ((_descontoCentavos * 10000 + bruto ~/ 2) ~/ bruto),
      );
    }
  }

  @override
  void dispose() {
    _bruto.dispose();
    _percentual.dispose();
    _fixo.dispose();
    _taxa.dispose();
    _data.dispose();
    super.dispose();
  }

  int _quantidade(String categoriaId, String acabamento) =>
      _qtd['$categoriaId|$acabamento'] ?? 0;

  int get _pecas => _qtd.values.fold(0, (soma, valor) => soma + valor);

  int get _brutoCentavos => centavosDeTexto(_bruto.text) ?? 0;

  ContaVenda get _conta => LedgerRules.contaVenda(
    brutoCentavos: _brutoCentavos,
    descontoCentavos: _descontoCentavos,
    taxaBps: _taxaBps,
    pecas: _pecas,
    forma: _forma,
  );

  void _ajustar(String categoriaId, String acabamento, int delta) {
    final estoque = LedgerRules.saldoAcabamento(
      widget.deps.store.lancamentos,
      categoriaId,
      acabamento,
    );
    final passo = LedgerRules.passo(
      estoque: estoque,
      quantidade: _quantidade(categoriaId, acabamento),
      delta: delta,
      houveDescarga: widget.deps.store.jaHouveDescarga,
    );
    setState(() {
      _qtd['$categoriaId|$acabamento'] = passo.quantidade;
      final chave = '$categoriaId|$acabamento';
      if (passo.aviso == null) {
        _avisosPasso.remove(chave);
      } else {
        _avisosPasso[chave] = passo.aviso!;
      }
    });
  }

  void _aoBruto(String texto) {
    setState(() {
      _descontoCentavos = taxaSobreBruto(
        centavosDeTexto(texto) ?? 0,
        bpsDeTexto(_percentual.text),
      );
      _fixo.text = centavosParaCampo(_descontoCentavos);
    });
  }

  void _aoPercentual(String texto) {
    setState(() {
      _descontoCentavos = taxaSobreBruto(_brutoCentavos, bpsDeTexto(texto));
      _fixo.text = centavosParaCampo(_descontoCentavos);
    });
  }

  void _aoFixo(String texto) {
    setState(() {
      _descontoCentavos = centavosDeTexto(texto) ?? 0;
      final bruto = _brutoCentavos;
      final pontos = bruto == 0
          ? 0
          : ((_descontoCentavos * 10000 + bruto ~/ 2) ~/ bruto);
      _percentual.text = campoPercentual(pontos);
    });
  }

  void _aoTaxa(String texto) {
    setState(() => _taxaBps = bpsDeTexto(texto));
  }

  void _limpar() {
    _qtd.clear();
    _avisosPasso.clear();
    _bruto.text = '';
    _percentual.text = '0';
    _fixo.text = '0,00';
    _descontoCentavos = 0;
    _forma = formaInicial;
    _taxaBps = taxaInicialBps;
    _taxa.text = '3,36';
    _data.clear();
    _id = null;
    _ocupado = false;
  }

  Future<void> salvar() async {
    if (_ocupado) {
      return;
    }
    final conta = _conta;
    if (!conta.podeGravar) {
      setState(() => _aviso = conta.recusa);
      return;
    }
    final DataCivil data;
    if (widget.edicao == null) {
      data = widget.deps.hoje;
    } else {
      final lida = DataCivil.analisar(_data.text);
      if (lida == null) {
        setState(() => _aviso = LedgerRules.fraseData);
        return;
      }
      data = lida;
    }
    _ocupado = true;
    _id ??= widget.deps.novoId();
    final id = _id!;
    setState(() {});
    final itens = [
      for (final categoria in widget.deps.store.catalogo.categorias)
        for (final acabamento in acabamentos)
          if (_quantidade(categoria.id, acabamento) > 0)
            ItemVenda(
              categoriaId: categoria.id,
              acabamento: acabamento,
              quantidade: _quantidade(categoria.id, acabamento),
            ),
    ];
    final lancamento = Lancamento.venda(
      id: id,
      data: data,
      brutoCentavos: conta.brutoCentavos,
      descontoCentavos: conta.descontoCentavos,
      taxaBps: conta.taxaBps,
      taxaCentavos: conta.taxaCentavos,
      liquidoCentavos: conta.liquidoCentavos,
      forma: _forma,
      itens: itens,
    );
    try {
      await widget.deps.store.salvar(lancamento);
      if (!mounted) {
        return;
      }
      setState(() {
        _limpar();
        _aviso = LedgerRules.fraseVendaSalva;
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
    final conta = _conta;
    final avisoVersao = LedgerRules.mostrarAvisoDeVersao(
      temRede: widget.deps.auth.temRede && store.temRede,
      fromCache: store.versaoFromCache,
      versionCodeServidor: store.versao?.versionCode,
      versionCodeApp: widget.deps.versionCode,
      dispensadas: widget.deps.versoesDispensadas,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!store.jaHouveDescarga)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(LedgerRules.fraseSemDescarga),
          ),
        if (avisoVersao) _AvisoVersao(deps: widget.deps),
        if (store.avisoRecusa != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(store.avisoRecusa!),
          ),
        Row(
          children: [
            const Expanded(child: Text('Nova venda', style: estiloTitulo)),
            TextButton(
              onPressed: widget.aoAbrirResumo,
              child: const Text(
                'Resumo do dia',
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  decorationColor: vinho,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Heroi(
          rotulo: 'Valor da venda',
          valor: reais(_brutoCentavos),
          sub: '$_pecas peças selecionadas',
        ),
        grade(
          larga: widget.larga,
          esquerda: Cartao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Peças da venda',
                        style: TextStyle(fontFamily: 'Georgia', fontSize: 25),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1ECF0),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$_pecas peças',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B5762),
                        ),
                      ),
                    ),
                  ],
                ),
                for (final categoria in store.catalogo.categorias)
                  _ProdutoVenda(
                    categoria: categoria,
                    quantidadeDe: (acabamento) =>
                        _quantidade(categoria.id, acabamento),
                    estoqueDe: (acabamento) => LedgerRules.saldoAcabamento(
                      store.lancamentos,
                      categoria.id,
                      acabamento,
                    ),
                    houveDescarga: store.jaHouveDescarga,
                    avisoDe: (acabamento) =>
                        _avisosPasso['${categoria.id}|$acabamento'],
                    aoPasso: (acabamento, delta) =>
                        _ajustar(categoria.id, acabamento, delta),
                    restantes: LedgerRules.restantesDepoisDaVenda(
                      store.lancamentos,
                      categoria.id,
                      _qtd,
                    ),
                  ),
              ],
            ),
          ),
          direita: Cartao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Fechamento',
                  style: TextStyle(fontFamily: 'Georgia', fontSize: 25),
                ),
                CampoTexto(
                  rotulo: 'Valor desta cliente (R\$)',
                  controller: _bruto,
                  onChanged: _aoBruto,
                  campoKey: const Key('valor-cliente'),
                ),
                const Text(
                  'Pagamento',
                  style: TextStyle(fontSize: 14, color: Color(0xFF554B51)),
                ),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCFAFB),
                    border: Border.all(color: const Color(0xFFD7CED2)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      key: const Key('forma'),
                      isExpanded: true,
                      value: _forma,
                      items: [
                        for (final forma in formasPagamento)
                          DropdownMenuItem(
                            value: forma.nome,
                            child: Text(forma.nome),
                          ),
                      ],
                      onChanged: _ocupado
                          ? null
                          : (valor) {
                              if (valor == null) {
                                return;
                              }
                              final forma = formaPorNome(valor);
                              setState(() {
                                _forma = valor;
                                if (forma != null) {
                                  _taxaBps = forma.taxaBps;
                                  _taxa.text = campoPercentual(forma.taxaBps);
                                }
                              });
                            },
                    ),
                  ),
                ),
                if (widget.edicao != null)
                  CampoTexto(
                    rotulo: 'Data da venda',
                    controller: _data,
                    onChanged: (_) => setState(() {}),
                    campoKey: const Key('data-venda'),
                    data: true,
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CampoTexto(
                        rotulo: 'Desconto do dia (%)',
                        controller: _percentual,
                        onChanged: _aoPercentual,
                        campoKey: const Key('desconto-percentual'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoTexto(
                        rotulo: 'Taxa aplicada (%)',
                        controller: _taxa,
                        onChanged: _aoTaxa,
                        campoKey: const Key('taxa-aplicada'),
                      ),
                    ),
                  ],
                ),
                CampoTexto(
                  rotulo: 'Desconto fixo (R\$)',
                  controller: _fixo,
                  onChanged: _aoFixo,
                  campoKey: const Key('desconto-fixo'),
                ),
                Text(
                  percentualDeBps(bpsDeTexto(_percentual.text)),
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
                Text(
                  reais(_descontoCentavos),
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
                _linha('Bruto', reais(conta.brutoCentavos)),
                _linha(
                  'Desconto',
                  '$menosConta ${reais(conta.descontoCentavos)}',
                ),
                _linha('Taxa', '$menosConta ${reais(conta.taxaCentavos)}'),
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.only(top: 14),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: fio)),
                  ),
                  child: TotalLiquidoVenda(valor: reais(conta.liquidoCentavos)),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Taxa sobre o valor cheio. Confira a taxa da maquininha para este pagamento.',
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  key: const Key('salvar-venda'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: vinho,
                    foregroundColor: const Color(0xFFFFFFFF),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _ocupado ? null : salvar,
                  child: const Text('Salvar e abrir a próxima'),
                ),
              ],
            ),
          ),
        ),
        if (_aviso != null)
          Padding(padding: const EdgeInsets.only(top: 8), child: Text(_aviso!)),
      ],
    );
  }
}

class TotalLiquidoVenda extends StatelessWidget {
  const TotalLiquidoVenda({super.key, required this.valor});

  final String valor;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, restricoes) {
        return Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            const Text(
              'Você recebe',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: restricoes.maxWidth),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  valor,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 26,
                    color: vinho,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AvisoVersao extends StatelessWidget {
  const _AvisoVersao({required this.deps});

  final FeiraDeps deps;

  @override
  Widget build(BuildContext context) {
    final versao = deps.store.versao;
    final mostrar = LedgerRules.mostrarAvisoDeVersao(
      temRede: deps.auth.temRede && deps.store.temRede,
      fromCache: deps.store.versaoFromCache,
      versionCodeServidor: versao?.versionCode,
      versionCodeApp: deps.versionCode,
      dispensadas: deps.versoesDispensadas,
    );
    if (versao == null || !mostrar) {
      return const SizedBox.shrink();
    }
    return Container(
      key: const Key('aviso-versao'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        border: Border.all(color: fio),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Expanded(child: Text(LedgerRules.fraseVersao)),
          TextButton(
            onPressed: () {
              final uri = Uri.tryParse(versao.url);
              if (uri != null) {
                deps.abrirUrl?.call(uri);
              }
            },
            child: const Text('Instalar'),
          ),
          TextButton(
            onPressed: () {
              deps.versoesDispensadas.add(versao.versionCode);
              (context as Element).markNeedsBuild();
            },
            child: const Text('Agora não'),
          ),
        ],
      ),
    );
  }
}

class _ProdutoVenda extends StatelessWidget {
  const _ProdutoVenda({
    required this.categoria,
    required this.quantidadeDe,
    required this.estoqueDe,
    required this.houveDescarga,
    required this.avisoDe,
    required this.aoPasso,
    required this.restantes,
  });

  final Categoria categoria;
  final int Function(String acabamento) quantidadeDe;
  final int Function(String acabamento) estoqueDe;
  final bool houveDescarga;
  final String? Function(String acabamento) avisoDe;
  final void Function(String acabamento, int delta) aoPasso;
  final int restantes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: fio)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IdentidadeProduto(
            categoriaId: categoria.id,
            nome: categoria.nome,
            detalhe: '$restantes restantes após a venda',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < acabamentos.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _Acabamento(
                    categoriaId: categoria.id,
                    acabamento: acabamentos[i],
                    quantidade: quantidadeDe(acabamentos[i]),
                    estoque: estoqueDe(acabamentos[i]),
                    houveDescarga: houveDescarga,
                    aviso: avisoDe(acabamentos[i]),
                    aoPasso: (delta) => aoPasso(acabamentos[i], delta),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Acabamento extends StatelessWidget {
  const _Acabamento({
    required this.categoriaId,
    required this.acabamento,
    required this.quantidade,
    required this.estoque,
    required this.houveDescarga,
    required this.aviso,
    required this.aoPasso,
  });

  final String categoriaId;
  final String acabamento;
  final int quantidade;
  final int estoque;
  final bool houveDescarga;
  final String? aviso;
  final ValueChanged<int> aoPasso;

  @override
  Widget build(BuildContext context) {
    final ligado = LedgerRules.passo(
      estoque: estoque,
      quantidade: quantidade,
      delta: 0,
      houveDescarga: houveDescarga,
    ).maisLigado;
    return VarianteProduto(
      acabamento: acabamento,
      quantidade: quantidade,
      menosKey: Key('menos-$categoriaId-$acabamento'),
      maisKey: Key('mais-$categoriaId-$acabamento'),
      quantidadeKey: Key('qtd-$categoriaId-$acabamento'),
      aoMenos: () => aoPasso(-1),
      aoMais: () => aoPasso(1),
      maisLigado: ligado,
      detalhe:
          LedgerRules.mostrarEstoqueZerado(
            houveDescarga: houveDescarga,
            estoque: estoque,
          )
          ? LedgerRules.fraseEstoqueZerado
          : '${estoque - quantidade} rest.',
      aviso: aviso,
    );
  }
}

Widget _linha(String rotulo, String valor) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(rotulo)),
        Text(valor),
      ],
    ),
  );
}
