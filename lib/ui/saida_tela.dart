import 'package:material_ui/material_ui.dart';

import '../domain/catalogo.dart';
import '../domain/data_civil.dart';
import '../domain/dinheiro.dart';
import '../domain/ledger_rules.dart';
import 'tema.dart';
import 'icones_prototipo.dart';
import 'venda_tela.dart';

class SaidaTela extends StatefulWidget {
  const SaidaTela({super.key, required this.deps});

  final FeiraDeps deps;

  @override
  State<SaidaTela> createState() => SaidaTelaState();
}

class SaidaTelaState extends State<SaidaTela> {
  late Intervalo _intervalo;
  late final TextEditingController _de;
  late final TextEditingController _ate;
  late final Set<String> _abertas;
  bool _editando = false;
  final _nova = TextEditingController();
  final Map<String, TextEditingController> _nomes = {};
  String? _avisoDatas;

  @override
  void initState() {
    super.initState();
    final hoje = widget.deps.hoje;
    _intervalo = intervaloDoPreset(
      hoje,
      hoje.dia <= 15 ? PresetPeriodo.primeira : PresetPeriodo.segunda,
    );
    _de = TextEditingController(text: _intervalo.de.iso);
    _ate = TextEditingController(text: _intervalo.ate.iso);
    final categorias = widget.deps.store.catalogo.categorias;
    _abertas = {if (categorias.isNotEmpty) categorias.first.id};
    for (final categoria in categorias) {
      _nomes[categoria.id] = TextEditingController(text: categoria.nome);
    }
  }

  @override
  void dispose() {
    _de.dispose();
    _ate.dispose();
    _nova.dispose();
    for (final controller in _nomes.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _datas() {
    final de = DataCivil.analisar(_de.text);
    final ate = DataCivil.analisar(_ate.text);
    if (de == null || ate == null) {
      return;
    }
    final valido = intervaloSeOrdemValida(de, ate);
    setState(() {
      if (valido == null) {
        _avisoDatas = LedgerRules.fraseDatas;
      } else {
        _avisoDatas = null;
        _intervalo = valido;
      }
    });
  }

  void _renomear(Categoria categoria, String nome) {
    final categorias = [
      for (final atual in widget.deps.store.catalogo.categorias)
        atual.id == categoria.id ? atual.comNome(nome) : atual,
    ];
    widget.deps.store.salvarCatalogo(
      Catalogo(categorias: categorias, tipos: widget.deps.store.catalogo.tipos),
    );
  }

  void _acrescentar() {
    final nome = _nova.text.trim();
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
    _nomes[categoria.id] = TextEditingController(text: nome);
    _nova.clear();
    setState(() {});
  }

  void _apagar(Categoria categoria) {
    widget.deps.store.salvarCatalogo(
      Catalogo(
        categorias: [
          for (final atual in widget.deps.store.catalogo.categorias)
            if (atual.id != categoria.id) atual,
        ],
        tipos: widget.deps.store.catalogo.tipos,
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.deps.store;
    final refs = store.lancamentos.map((lancamento) => lancamento.ref);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Saída por categoria', style: tituloDama(context)),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => setState(() => _editando = !_editando),
            child: const Text('Editar lista'),
          ),
        ),
        if (_editando)
          Cartao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final categoria in store.catalogo.categorias)
                  Row(
                    children: [
                      Expanded(
                        child: CampoTexto(
                          rotulo: 'Nome',
                          controller: _nomes.putIfAbsent(
                            categoria.id,
                            () => TextEditingController(text: categoria.nome),
                          ),
                          onChanged: (nome) => _renomear(categoria, nome),
                          campoKey: Key('nome-${categoria.id}'),
                        ),
                      ),
                      if (!categoriaTemLancamento(categoria.id, refs))
                        TextButton(
                          key: Key('apagar-${categoria.id}'),
                          onPressed: () => _apagar(categoria),
                          child: const Text('Apagar'),
                        ),
                    ],
                  ),
                CampoTexto(
                  rotulo: 'Nova categoria',
                  controller: _nova,
                  onChanged: (_) {},
                  campoKey: const Key('nova-categoria'),
                ),
                TextButton(
                  onPressed: _acrescentar,
                  child: const Text('Acrescentar'),
                ),
              ],
            ),
          ),
        grade(
          larga: MediaQuery.sizeOf(context).width > quebraLargura,
          esquerda: Cartao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Movimento das peças',
                  style: TextStyle(fontFamily: 'Georgia', fontSize: 25),
                ),
                const SizedBox(height: 18),
                for (final categoria in store.catalogo.categorias)
                  _CategoriaSaida(
                    categoria: categoria,
                    movimento: LedgerRules.movimento(
                      lancamentos: store.lancamentos,
                      categoriaId: categoria.id,
                      intervalo: _intervalo,
                      hoje: widget.deps.hoje,
                    ),
                    aberta: _abertas.contains(categoria.id),
                    aoAlternar: () => setState(() {
                      if (_abertas.contains(categoria.id)) {
                        _abertas.remove(categoria.id);
                      } else {
                        _abertas.add(categoria.id);
                      }
                    }),
                  ),
              ],
            ),
          ),
          direita: Cartao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Intervalo',
                  style: TextStyle(fontFamily: 'Georgia', fontSize: 25),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    _pill('1ª quinzena', PresetPeriodo.primeira),
                    _pill('2ª quinzena', PresetPeriodo.segunda),
                    _pill('Mês inteiro', PresetPeriodo.mes),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CampoTexto(
                        rotulo: 'De',
                        controller: _de,
                        onChanged: (_) => _datas(),
                        campoKey: const Key('saida-de'),
                        data: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CampoTexto(
                        rotulo: 'Até',
                        controller: _ate,
                        onChanged: (_) => _datas(),
                        campoKey: const Key('saida-ate'),
                        data: true,
                      ),
                    ),
                  ],
                ),
                if (_avisoDatas != null) Text(_avisoDatas!),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _pill(String rotulo, PresetPeriodo preset) {
    final intervalo = intervaloDoPreset(widget.deps.hoje, preset);
    final ativo =
        intervalo.de == _intervalo.de && intervalo.ate == _intervalo.ate;
    return OutlinedButton(
      onPressed: () => setState(() {
        _intervalo = intervalo;
        _de.text = intervalo.de.iso;
        _ate.text = intervalo.ate.iso;
        _avisoDatas = null;
      }),
      style: OutlinedButton.styleFrom(
        backgroundColor: ativo ? vinho : Colors.white,
        foregroundColor: ativo ? Colors.white : tinta,
        side: BorderSide(color: ativo ? vinho : fio),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(rotulo),
    );
  }
}

class _CategoriaSaida extends StatelessWidget {
  const _CategoriaSaida({
    required this.categoria,
    required this.movimento,
    required this.aberta,
    required this.aoAlternar,
  });

  final Categoria categoria;
  final MovimentoCategoria movimento;
  final bool aberta;
  final VoidCallback aoAlternar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: fio)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton(
            key: Key('saida-${categoria.id}'),
            onPressed: aoAlternar,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              foregroundColor: tinta,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6EFDF),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Center(
                    child: IconePrototipo.categoria(
                      categoria.id,
                      cor: const Color(0xFF886125),
                      tamanho: 28,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        categoria.nome,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '${movimento.vendas} vendidas · ${movimento.compras} compradas',
                        style: const TextStyle(color: muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Text(
                  aberta ? '−' : '+',
                  style: const TextStyle(color: vinho, fontSize: 22),
                ),
              ],
            ),
          ),
          if (aberta) ...[
            const SizedBox(height: 12),
            const Row(
              children: [
                Expanded(
                  child: Text(
                    'Movimento',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Dour.',
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Prat.',
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Total',
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            _linha(
              'Vendas',
              movimento.dourado.vendas,
              movimento.prateado.vendas,
              categoria.id,
              'vendas',
            ),
            _linha(
              'Compras',
              movimento.dourado.compras,
              movimento.prateado.compras,
              categoria.id,
              'compras',
            ),
            _linha(
              'Saldo final',
              movimento.dourado.saldoFinal,
              movimento.prateado.saldoFinal,
              categoria.id,
              'saldo-final',
            ),
            _linha(
              'Saldo hoje',
              movimento.dourado.saldoHoje,
              movimento.prateado.saldoHoje,
              categoria.id,
              'saldo-hoje',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Valor das compras',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
                Text(
                  reais(movimento.valorComprasCentavos),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (movimento.poucaSaida)
              const Text(
                LedgerRules.frasePoucaSaida,
                style: TextStyle(color: Color(0xFF934E22), fontSize: 13),
              ),
          ],
        ],
      ),
    );
  }

  Widget _linha(
    String rotulo,
    int dourado,
    int prateado,
    String categoriaId,
    String chave,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: fio)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              rotulo,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Text(
              '$dourado',
              key: Key('$chave-$categoriaId-dourado'),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              '$prateado',
              key: Key('$chave-$categoriaId-prateado'),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              '${dourado + prateado}',
              key: Key('$chave-$categoriaId-total'),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
