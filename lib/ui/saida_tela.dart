import 'package:material_ui/material_ui.dart';

import '../domain/catalogo.dart';
import '../domain/data_civil.dart';
import '../domain/dinheiro.dart';
import '../domain/ledger_rules.dart';
import 'campos_intervalo.dart';
import 'icones_prototipo.dart';
import 'tema.dart';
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
  final Set<String> _fechadas = {};
  bool _editando = false;
  String _filtroTipo = 'todos';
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
    for (final categoria in widget.deps.store.catalogo.categorias) {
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
      avisar(context, LedgerRules.fraseNomeVazio);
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
    avisar(context, LedgerRules.fraseCatalogoSalvo);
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

  String _nomeDe(String categoriaId) {
    for (final categoria in widget.deps.store.catalogo.categorias) {
      if (categoria.id == categoriaId) {
        return categoria.nome;
      }
    }
    return categoriaId;
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.deps.store;
    final refs = store.lancamentos.map((lancamento) => lancamento.ref);
    final grupos = [
      for (final grupo in LedgerRules.gruposDisponiveis(store.lancamentos))
        if (_filtroTipo == 'todos' || grupo.categoriaId == _filtroTipo) grupo,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Movimentação', style: tituloDama(context))),
            OutlinedButton(
              onPressed: () => setState(() => _editando = !_editando),
              child: const Text('Editar lista'),
            ),
          ],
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
                          teclado: TextInputType.text,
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
                  teclado: TextInputType.text,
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
        Cartao(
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
              CamposIntervalo(
                de: _de,
                ate: _ate,
                chaveDe: const Key('saida-de'),
                chaveAte: const Key('saida-ate'),
                aoAlterar: _datas,
              ),
              if (_avisoDatas != null) Text(_avisoDatas!),
              Text(
                'Período livre: de ${_intervalo.de.iso} a ${_intervalo.ate.iso}. Vale qualquer intervalo, inclusive maior que a quinzena ou o mês.',
                style: const TextStyle(color: muted, fontSize: 13),
              ),
            ],
          ),
        ),
        const Text('Ir para o tipo', style: TextStyle(color: muted)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            _chipTipo('Todos', 'todos'),
            for (final categoria in store.catalogo.categorias)
              _chipTipo(
                '${categoria.nome} (${LedgerRules.gruposDisponiveis(store.lancamentos).where((grupo) => grupo.categoriaId == categoria.id).length})',
                categoria.id,
              ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
            'Toque num tipo para filtrar ou pular direto aos grupos dele.',
            style: TextStyle(color: muted, fontSize: 13),
          ),
        ),
        const SizedBox(height: 12),
        Cartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Movimento das peças',
                style: TextStyle(fontFamily: 'Georgia', fontSize: 25),
              ),
              const SizedBox(height: 8),
              const Text(
                'Agrupado por tipo de peça + valor de compra',
                style: TextStyle(color: muted, fontSize: 13),
              ),
              if (grupos.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text('Nenhum grupo neste filtro.'),
                ),
              for (final grupo in grupos)
                _GrupoMovimento(
                  nome: _nomeDe(grupo.categoriaId),
                  grupo: grupo,
                  movimento: LedgerRules.movimento(
                    lancamentos: store.lancamentos,
                    categoriaId: grupo.categoriaId,
                    valorCompraUnitarioCentavos:
                        grupo.valorCompraUnitarioCentavos,
                    intervalo: _intervalo,
                    hoje: widget.deps.hoje,
                  ),
                  aberto: !_fechadas.contains(grupo.chave),
                  aoAlternar: () => setState(() {
                    if (_fechadas.contains(grupo.chave)) {
                      _fechadas.remove(grupo.chave);
                    } else {
                      _fechadas.add(grupo.chave);
                    }
                  }),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chipTipo(String rotulo, String id) {
    final ativo = _filtroTipo == id;
    return OutlinedButton(
      key: Key('chip-$id'),
      onPressed: () => setState(() => _filtroTipo = id),
      style: OutlinedButton.styleFrom(
        backgroundColor: ativo ? vinho : Colors.white,
        foregroundColor: ativo ? Colors.white : tinta,
        side: BorderSide(color: ativo ? vinho : fio),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(rotulo),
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

class _GrupoMovimento extends StatelessWidget {
  const _GrupoMovimento({
    required this.nome,
    required this.grupo,
    required this.movimento,
    required this.aberto,
    required this.aoAlternar,
  });

  final String nome;
  final GrupoDisponivel grupo;
  final MovimentoGrupo movimento;
  final bool aberto;
  final VoidCallback aoAlternar;

  @override
  Widget build(BuildContext context) {
    final chave = grupo.chave;
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: fio)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton(
            key: Key('grupo-$chave'),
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
                      grupo.categoriaId,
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
                        '$nome · ${reais(grupo.valorCompraUnitarioCentavos)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        aberto
                            ? '${movimento.vendas} vendidas · ${movimento.compras} compradas'
                            : '${movimento.vendas} vendidas · ${movimento.compras} compradas · Saldo hoje: ${movimento.dourado.saldoHoje + movimento.prateado.saldoHoje}',
                        style: const TextStyle(color: muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Text(
                  aberto ? '−' : '+',
                  style: const TextStyle(color: vinho, fontSize: 22),
                ),
              ],
            ),
          ),
          if (aberto) ...[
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
              chave,
              'vendas',
            ),
            _linha(
              'Compras',
              movimento.dourado.compras,
              movimento.prateado.compras,
              chave,
              'compras',
            ),
            _linha(
              'Saldo final',
              movimento.dourado.saldoFinal,
              movimento.prateado.saldoFinal,
              chave,
              'saldo-final',
            ),
            _linha(
              'Saldo hoje',
              movimento.dourado.saldoHoje,
              movimento.prateado.saldoHoje,
              chave,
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
                  key: Key('valor-compras-$chave'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (movimento.poucaSaida)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E8),
                  border: Border.all(color: const Color(0xFF934E22)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  '⚠ Pouca saída neste período',
                  style: TextStyle(color: Color(0xFF934E22), fontSize: 13),
                ),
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
    String chave,
    String prefixo,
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
              key: Key('$prefixo-$chave-dourado'),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              '$prateado',
              key: Key('$prefixo-$chave-prateado'),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              '${dourado + prateado}',
              key: Key('$prefixo-$chave-total'),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
