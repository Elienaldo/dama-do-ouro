import 'package:material_ui/material_ui.dart';

import '../auth/auth_session.dart';
import '../domain/catalogo.dart';
import '../domain/data_civil.dart';
import '../domain/dinheiro.dart';
import '../domain/lancamento.dart';
import '../domain/ledger_rules.dart';
import '../store/memoria_livro.dart';
import 'acoes_lancamento.dart';
import 'produto_visual.dart';
import 'tema.dart';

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

class _PecaEdicao {
  _PecaEdicao();

  String chave = '';
  int dourado = 0;
  int prateado = 0;
  final unitario = TextEditingController();

  void dispose() => unitario.dispose();
}

class VendaTela extends StatefulWidget {
  const VendaTela({
    super.key,
    required this.deps,
    required this.larga,
    required this.aoAbrirResumo,
    this.edicao,
    this.aoSalvarEdicao,
    this.aoCorrigir,
    this.aoCancelar,
    this.aoApagar,
  });

  final FeiraDeps deps;
  final bool larga;
  final VoidCallback aoAbrirResumo;
  final Lancamento? edicao;
  final VoidCallback? aoSalvarEdicao;
  final void Function(Lancamento lancamento)? aoCorrigir;
  final Future<void> Function(Lancamento lancamento)? aoCancelar;
  final Future<void> Function(Lancamento lancamento)? aoApagar;

  @override
  State<VendaTela> createState() => VendaTelaState();
}

class VendaTelaState extends State<VendaTela> {
  final _percentual = TextEditingController(text: '0');
  final _fixo = TextEditingController(text: '0,00');
  final _taxa = TextEditingController(text: '3,36');
  late final TextEditingController _data;
  final List<_PecaEdicao> _pecas = [];
  String _forma = formaInicial;
  int _taxaBps = taxaInicialBps;
  int _descontoCentavos = 0;
  String? _id;
  bool _ocupado = false;
  String? _aviso;
  final Map<String, String> _avisosPasso = {};
  final _listaPecas = GlobalKey();
  final _focoPecas = FocusNode();

  @override
  void initState() {
    super.initState();
    _data = TextEditingController(text: widget.deps.hoje.iso);
    final edicao = widget.edicao;
    if (edicao != null && edicao.tipo == 'venda') {
      _id = edicao.id;
      _descontoCentavos = edicao.descontoCentavos ?? 0;
      _fixo.text = centavosParaCampo(_descontoCentavos);
      _taxaBps = edicao.taxaBps ?? taxaInicialBps;
      _taxa.text = campoPercentual(_taxaBps);
      _forma = edicao.forma ?? formaInicial;
      _data.text = edicao.data.iso;
      final porGrupo = <String, _PecaEdicao>{};
      for (final item in edicao.itens) {
        final chave = '${item.categoriaId}|${item.valorCompraUnitarioCentavos}';
        final peca = porGrupo.putIfAbsent(chave, () {
          final nova = _PecaEdicao();
          nova.chave = chave;
          nova.unitario.text = centavosParaCampo(
            item.valorVendaUnitarioCentavos,
          );
          return nova;
        });
        if (item.acabamento == acabamentoDourado) {
          peca.dourado = item.quantidade;
        } else {
          peca.prateado = item.quantidade;
        }
      }
      _pecas.addAll(porGrupo.values);
      final bruto = edicao.brutoCentavos ?? 0;
      _percentual.text = campoPercentual(
        bruto == 0 ? 0 : ((_descontoCentavos * 10000 + bruto ~/ 2) ~/ bruto),
      );
    }
    if (_pecas.isEmpty) {
      _pecas.add(_PecaEdicao());
    }
  }

  @override
  void dispose() {
    _percentual.dispose();
    _fixo.dispose();
    _taxa.dispose();
    _data.dispose();
    _focoPecas.dispose();
    for (final peca in _pecas) {
      peca.dispose();
    }
    super.dispose();
  }

  int get _quantidadePecas =>
      _pecas.fold(0, (soma, peca) => soma + peca.dourado + peca.prateado);

  int get _brutoCentavos {
    var bruto = 0;
    for (final peca in _pecas) {
      final unitario = centavosDeTexto(peca.unitario.text) ?? 0;
      bruto += unitario * (peca.dourado + peca.prateado);
    }
    return bruto;
  }

  ContaVenda get _conta => LedgerRules.contaVenda(
    brutoCentavos: _brutoCentavos,
    descontoCentavos: _descontoCentavos,
    taxaBps: _taxaBps,
    pecas: _quantidadePecas,
    forma: _forma,
  );

  int _saldoLivre(String chave, String acabamento, int indice) {
    if (chave.isEmpty) {
      return 0;
    }
    final partes = chave.split('|');
    final categoriaId = partes[0];
    final unitario = int.parse(partes[1]);
    var saldo = LedgerRules.saldoGrupo(
      widget.deps.store.lancamentos,
      categoriaId,
      unitario,
      acabamento,
      ignorarVendaId: widget.edicao?.id,
    );
    for (var i = 0; i < _pecas.length; i++) {
      if (i == indice || _pecas[i].chave != chave) {
        continue;
      }
      saldo -= acabamento == acabamentoDourado
          ? _pecas[i].dourado
          : _pecas[i].prateado;
    }
    return saldo;
  }

  void _ajustar(int indice, String acabamento, int delta) {
    final peca = _pecas[indice];
    final estoque = _saldoLivre(peca.chave, acabamento, indice);
    final atual = acabamento == acabamentoDourado
        ? peca.dourado
        : peca.prateado;
    final passo = LedgerRules.passo(
      estoque: estoque,
      quantidade: atual,
      delta: delta,
      houveDescarga: widget.deps.store.jaHouveDescarga,
    );
    _gravarQuantidade(indice, acabamento, passo.quantidade, passo.aviso);
  }

  void _definirQuantidade(int indice, String acabamento, int pedido) {
    final peca = _pecas[indice];
    final estoque = _saldoLivre(peca.chave, acabamento, indice);
    final teto = estoque < 0 ? 0 : estoque;
    final houveDescarga = widget.deps.store.jaHouveDescarga;
    var quantidade = pedido < 0 ? 0 : pedido;
    String? aviso;
    if (quantidade > teto) {
      quantidade = teto;
      if (!houveDescarga && teto <= 0) {
        aviso = null;
      } else if (teto <= 0) {
        aviso = LedgerRules.fraseEstoqueZerado;
      } else if (teto == 1) {
        aviso = LedgerRules.fraseSoTemUm;
      }
    }
    _gravarQuantidade(indice, acabamento, quantidade, aviso);
  }

  void _gravarQuantidade(
    int indice,
    String acabamento,
    int quantidade,
    String? aviso,
  ) {
    final peca = _pecas[indice];
    setState(() {
      if (acabamento == acabamentoDourado) {
        peca.dourado = quantidade;
      } else {
        peca.prateado = quantidade;
      }
      final chave = '$indice|$acabamento';
      if (aviso == null) {
        _avisosPasso.remove(chave);
      } else {
        _avisosPasso[chave] = aviso;
      }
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
    for (final peca in _pecas) {
      peca.dispose();
    }
    _pecas
      ..clear()
      ..add(_PecaEdicao());
    _avisosPasso.clear();
    _percentual.text = '0';
    _fixo.text = '0,00';
    _descontoCentavos = 0;
    _forma = formaInicial;
    _taxaBps = taxaInicialBps;
    _taxa.text = '3,36';
    _data.text = widget.deps.hoje.iso;
    _id = null;
    _ocupado = false;
  }

  List<ItemVenda> _itens() {
    final itens = <ItemVenda>[];
    for (final peca in _pecas) {
      if (peca.chave.isEmpty) {
        continue;
      }
      final partes = peca.chave.split('|');
      final unitarioVenda = centavosDeTexto(peca.unitario.text) ?? 0;
      if (peca.dourado > 0) {
        itens.add(
          ItemVenda(
            categoriaId: partes[0],
            valorCompraUnitarioCentavos: int.parse(partes[1]),
            acabamento: acabamentoDourado,
            quantidade: peca.dourado,
            valorVendaUnitarioCentavos: unitarioVenda,
          ),
        );
      }
      if (peca.prateado > 0) {
        itens.add(
          ItemVenda(
            categoriaId: partes[0],
            valorCompraUnitarioCentavos: int.parse(partes[1]),
            acabamento: acabamentoPrateado,
            quantidade: peca.prateado,
            valorVendaUnitarioCentavos: unitarioVenda,
          ),
        );
      }
    }
    return itens;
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
    final edicao = widget.edicao;
    if (edicao != null) {
      Lancamento? atual;
      for (final lancamento in widget.deps.store.lancamentos) {
        if (lancamento.id == edicao.id) {
          atual = lancamento;
          break;
        }
      }
      if (atual == null || atual.cancelada) {
        _mostrar(LedgerRules.fraseFalhaLocal);
        return;
      }
    }
    for (final peca in _pecas) {
      final unitario = centavosDeTexto(peca.unitario.text) ?? 0;
      if (peca.chave.isEmpty ||
          (peca.dourado <= 0 && peca.prateado <= 0) ||
          unitario <= 0) {
        _mostrar(LedgerRules.fraseVendaIncompleta);
        return;
      }
    }
    final conta = _conta;
    if (!conta.podeGravar) {
      _mostrar(conta.recusa ?? LedgerRules.fraseVendaIncompleta);
      return;
    }
    final itens = _itens();
    final recusaSaldo = LedgerRules.recusaSaldoVenda(
      lancamentos: widget.deps.store.lancamentos,
      itens: itens,
      ignorarVendaId: widget.edicao?.id,
    );
    if (recusaSaldo != null) {
      _mostrar(recusaSaldo);
      return;
    }
    final data = DataCivil.analisar(_data.text);
    if (data == null) {
      _mostrar(LedgerRules.fraseData);
      return;
    }
    _ocupado = true;
    _id ??= widget.deps.novoId();
    final id = _id!;
    setState(() {});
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
      avisar(context, LedgerRules.fraseVendaSalva);
      widget.aoSalvarEdicao?.call();
      prepararProximoLancamento(chavePecas: _listaPecas, focoPecas: _focoPecas);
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

  String _nomeGrupo(GrupoDisponivel grupo) {
    var nome = grupo.categoriaId;
    for (final categoria in widget.deps.store.catalogo.categorias) {
      if (categoria.id == grupo.categoriaId) {
        nome = categoria.nome;
      }
    }
    return '$nome · ${reais(grupo.valorCompraUnitarioCentavos)}';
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
    final grupos = LedgerRules.gruposDisponiveis(store.lancamentos);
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
          sub: '$_quantidadePecas peças selecionadas',
        ),
        CampoTexto(
          rotulo: 'Data da venda',
          controller: _data,
          onChanged: (_) => setState(() {}),
          campoKey: const Key('data-venda'),
          data: true,
        ),
        grade(
          larga: widget.larga,
          esquerda: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _pecas.length; i++) _cartaoPeca(i, grupos),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                  key: const Key('adicionar-peca'),
                  onPressed: () => setState(() => _pecas.add(_PecaEdicao())),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: vinho,
                    side: const BorderSide(color: vinho),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('+ Adicionar peça'),
                ),
              ),
            ],
          ),
          direita: Cartao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Fechamento',
                  style: TextStyle(fontFamily: 'Georgia', fontSize: 25),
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
        const SizedBox(height: 16),
        Cartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _diaDaLista == widget.deps.hoje
                    ? 'Vendas de hoje'
                    : 'Vendas de ${_diaDaLista.iso}',
                style: const TextStyle(fontFamily: 'Georgia', fontSize: 25),
              ),
              if (_vendasDaData(store).isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _diaDaLista == widget.deps.hoje
                        ? 'Nenhuma venda salva hoje.'
                        : 'Nenhuma venda salva nesta data.',
                  ),
                ),
              for (final venda in _vendasDaData(store))
                AcoesLancamento(
                  chaveCartao: Key('venda-salva-${venda.id}'),
                  lancamento: venda,
                  aoCorrigir: () => widget.aoCorrigir?.call(venda),
                  aoCancelar: () => widget.aoCancelar?.call(venda),
                  aoApagar: () => widget.aoApagar?.call(venda),
                ),
            ],
          ),
        ),
      ],
    );
  }

  DataCivil get _diaDaLista =>
      DataCivil.analisar(_data.text) ?? widget.deps.hoje;

  List<Lancamento> _vendasDaData(MemoriaLivro store) {
    final dia = _diaDaLista;
    return [
      for (final lancamento in store.lancamentos)
        if (lancamento.tipo == 'venda' && lancamento.data == dia) lancamento,
    ];
  }

  Widget _cartaoPeca(int indice, List<GrupoDisponivel> grupos) {
    final peca = _pecas[indice];
    final unitario = centavosDeTexto(peca.unitario.text) ?? 0;
    final qtd = peca.dourado + peca.prateado;
    final saldoD = _saldoLivre(peca.chave, acabamentoDourado, indice);
    final saldoP = _saldoLivre(peca.chave, acabamentoPrateado, indice);
    final tetoD = saldoD < 0 ? 0 : saldoD;
    final tetoP = saldoP < 0 ? 0 : saldoP;
    int? compraUnit;
    if (peca.chave.isNotEmpty) {
      compraUnit = int.parse(peca.chave.split('|')[1]);
    }
    return Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Peça ${indice + 1}',
                  style: const TextStyle(fontFamily: 'Georgia', fontSize: 25),
                ),
              ),
              if (_pecas.length > 1)
                TextButton(
                  onPressed: () => setState(() {
                    _pecas.removeAt(indice).dispose();
                  }),
                  child: const Text('remover'),
                ),
            ],
          ),
          const Text(
            'Peça (tipo + valor de compra)',
            style: TextStyle(fontSize: 14, color: Color(0xFF554B51)),
          ),
          const SizedBox(height: 5),
          Focus(
            key: indice == 0 ? _listaPecas : null,
            focusNode: indice == 0 ? _focoPecas : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFCFAFB),
                border: Border.all(color: const Color(0xFFD7CED2)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  key: Key('peca-grupo-$indice'),
                  isExpanded: true,
                  value: peca.chave.isEmpty ? '' : peca.chave,
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Escolher')),
                    for (final grupo in grupos)
                      DropdownMenuItem(
                        value: grupo.chave,
                        child: Text(_nomeGrupo(grupo)),
                      ),
                  ],
                  onChanged: (valor) {
                    setState(() {
                      peca.chave = valor ?? '';
                      peca.dourado = 0;
                      peca.prateado = 0;
                    });
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _acabamento(
                  indice,
                  acabamentoDourado,
                  peca.dourado,
                  tetoD,
                  saldoD,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _acabamento(
                  indice,
                  acabamentoPrateado,
                  peca.prateado,
                  tetoP,
                  saldoP,
                ),
              ),
            ],
          ),
          if (peca.chave.isNotEmpty) ...[
            Text(
              'Dourado: tinha $tetoD · vendendo ${peca.dourado} · Restam ${tetoD - peca.dourado < 0 ? 0 : tetoD - peca.dourado}',
              key: Key('saldo-dourado-$indice'),
            ),
            Text(
              'Prateado: tinha $tetoP · vendendo ${peca.prateado} · Restam ${tetoP - peca.prateado < 0 ? 0 : tetoP - peca.prateado}',
              key: Key('saldo-prateado-$indice'),
            ),
          ] else
            const Text('Escolha a peça para ver o saldo.'),
          CampoTexto(
            rotulo: 'Valor de venda unitário (R\$)',
            controller: peca.unitario,
            onChanged: (_) => setState(() {
              _descontoCentavos = taxaSobreBruto(
                _brutoCentavos,
                bpsDeTexto(_percentual.text),
              );
              _fixo.text = centavosParaCampo(_descontoCentavos);
            }),
            campoKey: Key('venda-unitario-$indice'),
          ),
          Text(
            'Subtotal do item: $qtd × ${reais(unitario)} = ${reais(qtd * unitario)}',
            key: Key('subtotal-$indice'),
          ),
          if (compraUnit != null && unitario > 0)
            Text(
              'Margem por peça: ${reais(LedgerRules.margemPeca(valorVendaUnitarioCentavos: unitario, valorCompraUnitarioCentavos: compraUnit))}',
              key: Key('margem-$indice'),
            ),
        ],
      ),
    );
  }

  Widget _acabamento(
    int indice,
    String acabamento,
    int quantidade,
    int estoque,
    int saldoBruto,
  ) {
    final ligado = LedgerRules.passo(
      estoque: estoque,
      quantidade: quantidade,
      delta: 0,
      houveDescarga: widget.deps.store.jaHouveDescarga,
    ).maisLigado;
    return VarianteProduto(
      acabamento: acabamento,
      rotulo: acabamento == acabamentoDourado ? 'Qtd Dourado' : 'Qtd Prateado',
      quantidade: quantidade,
      menosKey: Key('menos-$indice-$acabamento'),
      maisKey: Key('mais-$indice-$acabamento'),
      quantidadeKey: Key('qtd-$indice-$acabamento'),
      aoMenos: () => _ajustar(indice, acabamento, -1),
      aoMais: () => _ajustar(indice, acabamento, 1),
      aoDigitar: (valor) => _definirQuantidade(indice, acabamento, valor),
      maisLigado: ligado,
      detalhe: _pecas[indice].chave.isEmpty
          ? null
          : LedgerRules.mostrarEstoqueZerado(
              houveDescarga: widget.deps.store.jaHouveDescarga,
              estoque: saldoBruto,
            )
          ? LedgerRules.fraseEstoqueZerado
          : '${estoque - quantidade} rest.',
      aviso: _avisosPasso['$indice|$acabamento'],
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
