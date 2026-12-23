import 'package:material_ui/material_ui.dart';

import '../domain/catalogo.dart';
import '../domain/data_civil.dart';
import '../domain/dinheiro.dart';
import '../domain/lancamento.dart';
import '../domain/ledger_rules.dart';
import '../store/memoria_livro.dart';
import 'acoes_lancamento.dart';
import 'tema.dart';
import 'venda_tela.dart';

class CustoTela extends StatefulWidget {
  const CustoTela({
    super.key,
    required this.deps,
    this.edicao,
    this.aoSalvarEdicao,
    this.aoCorrigir,
    this.aoApagar,
  });

  final FeiraDeps deps;
  final Lancamento? edicao;
  final VoidCallback? aoSalvarEdicao;
  final void Function(Lancamento lancamento)? aoCorrigir;
  final Future<void> Function(Lancamento lancamento)? aoApagar;

  @override
  State<CustoTela> createState() => CustoTelaState();
}

class CustoTelaState extends State<CustoTela> {
  String? _tipoId;
  late final TextEditingController _data;
  final _valor = TextEditingController();
  final _nova = TextEditingController();
  final Map<String, TextEditingController> _nomes = {};
  String? _aviso;
  bool _editando = false;
  bool _ocupado = false;
  String? _id;

  @override
  void initState() {
    super.initState();
    final edicao = widget.edicao;
    _data = TextEditingController(text: (edicao?.data ?? widget.deps.hoje).iso);
    if (edicao != null && edicao.tipo == 'custo') {
      _id = edicao.id;
      _tipoId = edicao.tipoDespesaId;
      _valor.text = centavosParaCampo(edicao.valorCentavos ?? 0);
    }
    for (final tipo in widget.deps.store.catalogo.tipos) {
      _nomes[tipo.id] = TextEditingController(text: tipo.nome);
    }
  }

  @override
  void dispose() {
    _data.dispose();
    _valor.dispose();
    _nova.dispose();
    for (final controller in _nomes.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> salvar() async {
    if (_ocupado) {
      return;
    }
    final valor = centavosDeTexto(_valor.text) ?? 0;
    final recusa = LedgerRules.recusaCusto(
      tipoDespesaId: _tipoId,
      valorCentavos: valor,
    );
    if (recusa != null) {
      setState(() => _aviso = recusa);
      avisar(context, recusa);
      return;
    }
    final data = DataCivil.analisar(_data.text);
    if (data == null) {
      setState(() => _aviso = LedgerRules.fraseData);
      avisar(context, LedgerRules.fraseData);
      return;
    }
    _ocupado = true;
    _id ??= widget.deps.novoId();
    setState(() {});
    try {
      await widget.deps.store.salvar(
        Lancamento.custo(
          id: _id!,
          data: data,
          tipoDespesaId: _tipoId!,
          valorCentavos: valor,
        ),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _ocupado = false;
        _id = null;
        _tipoId = null;
        _valor.clear();
        _data.text = widget.deps.hoje.iso;
        _aviso = LedgerRules.fraseCustoSalvo;
      });
      avisar(context, LedgerRules.fraseCustoSalvo);
      widget.aoSalvarEdicao?.call();
    } on FalhaLocal {
      if (!mounted) {
        return;
      }
      setState(() {
        _ocupado = false;
        _aviso = LedgerRules.fraseFalhaLocal;
      });
      avisar(context, LedgerRules.fraseFalhaLocal);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _ocupado = false;
        _aviso = LedgerRules.fraseFalhaLocal;
      });
      avisar(context, LedgerRules.fraseFalhaLocal);
    }
  }

  void _renomear(TipoDespesa tipo, String nome) {
    final tipos = [
      for (final atual in widget.deps.store.catalogo.tipos)
        atual.id == tipo.id ? atual.comNome(nome) : atual,
    ];
    widget.deps.store.salvarCatalogo(
      Catalogo(categorias: widget.deps.store.catalogo.categorias, tipos: tipos),
    );
  }

  void _acrescentar() {
    final nome = _nova.text.trim();
    if (nome.isEmpty) {
      avisar(context, LedgerRules.fraseNomeVazio);
      return;
    }
    final usados = widget.deps.store.catalogo.tipos
        .map((tipo) => tipo.id)
        .toSet();
    final tipo = TipoDespesa(idEstavel(nome, usados), nome);
    widget.deps.store.salvarCatalogo(
      Catalogo(
        categorias: widget.deps.store.catalogo.categorias,
        tipos: [...widget.deps.store.catalogo.tipos, tipo],
      ),
    );
    _nomes[tipo.id] = TextEditingController(text: nome);
    _nova.clear();
    setState(() {});
    avisar(context, LedgerRules.fraseCatalogoSalvo);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.deps.store;
    final tipos = store.catalogo.tipos;
    final refs = store.lancamentos.map((lancamento) => lancamento.ref);
    var subtitulo = '';
    for (final tipo in tipos) {
      if (tipo.id == _tipoId) {
        subtitulo = tipo.nome;
      }
    }
    return Column(
      key: const Key('custo-ordem'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Novo custo', style: tituloDama(context)),
        const SizedBox(height: 12),
        Heroi(
          rotulo: 'VALOR DA DESPESA',
          valor: reais(centavosDeTexto(_valor.text) ?? 0),
          sub: subtitulo,
        ),
        grade(
          larga: MediaQuery.sizeOf(context).width > quebraLargura,
          esquerda: Cartao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Tipo de despesa',
                        key: Key('custo-tipo-rotulo'),
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontFamilyFallback: ['serif'],
                          fontSize: 25,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _editando = !_editando),
                      child: const Text('Editar lista'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  key: const Key('custo-tipos'),
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (final tipo in tipos)
                      ChoiceChip(
                        key: Key('tipo-${tipo.id}'),
                        label: Text(tipo.nome),
                        labelStyle: TextStyle(
                          fontSize: 14,
                          color: _tipoId == tipo.id
                              ? const Color(0xFFFFFFFF)
                              : tinta,
                        ),
                        selected: _tipoId == tipo.id,
                        showCheckmark: false,
                        selectedColor: vinho,
                        backgroundColor: const Color(0xFFFFFFFF),
                        side: BorderSide(
                          color: _tipoId == tipo.id ? vinho : fio,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        onSelected: (_) => setState(() => _tipoId = tipo.id),
                      ),
                  ],
                ),
                if (_editando) ...[
                  const SizedBox(height: 16),
                  for (final tipo in tipos)
                    Row(
                      children: [
                        Expanded(
                          child: CampoTexto(
                            rotulo: 'Nome',
                            controller: _nomes.putIfAbsent(
                              tipo.id,
                              () => TextEditingController(text: tipo.nome),
                            ),
                            teclado: TextInputType.text,
                            onChanged: (nome) => _renomear(tipo, nome),
                            campoKey: Key('nome-tipo-${tipo.id}'),
                          ),
                        ),
                        if (!tipoTemLancamento(tipo.id, refs))
                          TextButton(
                            key: Key('apagar-tipo-${tipo.id}'),
                            onPressed: () {
                              widget.deps.store.salvarCatalogo(
                                Catalogo(
                                  categorias:
                                      widget.deps.store.catalogo.categorias,
                                  tipos: [
                                    for (final atual in tipos)
                                      if (atual.id != tipo.id) atual,
                                  ],
                                ),
                              );
                              setState(() {});
                            },
                            child: const Text('Apagar'),
                          ),
                      ],
                    ),
                  CampoTexto(
                    rotulo: 'Novo tipo',
                    controller: _nova,
                    teclado: TextInputType.text,
                    onChanged: (_) {},
                    campoKey: const Key('novo-tipo'),
                  ),
                  TextButton(
                    onPressed: _acrescentar,
                    child: const Text('Acrescentar'),
                  ),
                ],
              ],
            ),
          ),
          direita: Cartao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Lançamento',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontFamilyFallback: ['serif'],
                    fontSize: 25,
                  ),
                ),
                const SizedBox(height: 4),
                CampoTexto(
                  rotulo: 'Data da despesa',
                  controller: _data,
                  onChanged: (_) => setState(() {}),
                  campoKey: const Key('custo-data'),
                  data: true,
                ),
                CampoTexto(
                  rotulo: 'Valor (R\$)',
                  controller: _valor,
                  onChanged: (_) => setState(() {}),
                  campoKey: const Key('custo-valor'),
                ),
                const SizedBox(height: 12),
                const Text(
                  LedgerRules.fraseCustoNaData,
                  style: TextStyle(color: muted, fontSize: 13),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  key: const Key('salvar-custo'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _ocupado ? null : salvar,
                  child: const Text('Salvar custo'),
                ),
                if (_aviso != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(_aviso!),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Cartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Custos salvos',
                style: TextStyle(fontFamily: 'Georgia', fontSize: 25),
              ),
              if (store.custos.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Nenhum custo salvo ainda.'),
                ),
              for (final custo in store.custos)
                AcoesLancamento(
                  chaveCartao: Key('custo-salvo-${custo.id}'),
                  lancamento: custo.lancamento,
                  prefixo: 'custo-',
                  aoCorrigir: () => widget.aoCorrigir?.call(custo.lancamento),
                  aoApagar: () => widget.aoApagar?.call(custo.lancamento),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
