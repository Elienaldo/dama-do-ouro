import 'package:material_ui/material_ui.dart';

import '../domain/data_civil.dart';
import '../domain/dinheiro.dart';
import '../domain/lancamento.dart';
import '../domain/ledger_rules.dart';
import 'campos_intervalo.dart';
import 'tema.dart';
import 'venda_tela.dart';

class PeriodoTela extends StatefulWidget {
  const PeriodoTela({
    super.key,
    required this.deps,
    required this.aoCorrigir,
    required this.aoApagar,
    required this.aoCancelar,
  });

  final FeiraDeps deps;
  final void Function(Lancamento lancamento) aoCorrigir;
  final Future<void> Function(Lancamento lancamento) aoApagar;
  final Future<void> Function(Lancamento lancamento) aoCancelar;

  @override
  State<PeriodoTela> createState() => PeriodoTelaState();
}

class PeriodoTelaState extends State<PeriodoTela> {
  late Intervalo _intervalo;
  late final TextEditingController _de;
  late final TextEditingController _ate;
  final _investir = TextEditingController();
  final _reservar = TextEditingController();
  final _retirar = TextEditingController();
  String? _avisoDatas;
  String? _avisoReparticao;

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
  }

  @override
  void dispose() {
    _de.dispose();
    _ate.dispose();
    _investir.dispose();
    _reservar.dispose();
    _retirar.dispose();
    super.dispose();
  }

  void _preset(PresetPeriodo preset) {
    final proximo = intervaloDoPreset(widget.deps.hoje, preset);
    setState(() {
      _intervalo = proximo;
      _de.text = proximo.de.iso;
      _ate.text = proximo.ate.iso;
      _avisoDatas = null;
    });
  }

  void _aoEditarDatas() {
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

  Future<void> _gravar() async {
    final investir = int.tryParse(_investir.text.trim());
    final reservar = int.tryParse(_reservar.text.trim());
    final retirar = int.tryParse(_retirar.text.trim());
    if (investir == null || reservar == null || retirar == null) {
      setState(() => _avisoReparticao = LedgerRules.frasePercentuais);
      return;
    }
    final erro = await widget.deps.store.salvarReparticao(
      investir,
      reservar,
      retirar,
    );
    if (!mounted) {
      return;
    }
    setState(() => _avisoReparticao = erro);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.deps.store;
    final totais = LedgerRules.totaisDoPeriodo(store.lancamentos, _intervalo);
    final dist = LedgerRules.distribuir(
      lucroCentavos: totais.lucroRealCentavos,
      gravada: store.reparticao,
    );
    final lista = LedgerRules.noIntervalo(store.lancamentos, _intervalo);
    final reparticao = store.reparticao;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Lucro por período', style: tituloDama(context)),
        const SizedBox(height: 14),
        Heroi(
          rotulo: 'Lucro do período',
          valor: reais(totais.lucroRealCentavos),
          sub: '${_curta(_intervalo.de)} a ${_curta(_intervalo.ate)}',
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
                chaveDe: const Key('periodo-de'),
                chaveAte: const Key('periodo-ate'),
                aoAlterar: _aoEditarDatas,
              ),
              if (_avisoDatas != null) Text(_avisoDatas!),
            ],
          ),
        ),
        Cartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Fluxo de caixa',
                style: TextStyle(fontFamily: 'Georgia', fontSize: 25),
              ),
              const SizedBox(height: 18),
              _par(
                'Vendas líquidas',
                reais(totais.vendasLiquidasCentavos),
                const Key('total-vendas'),
              ),
              _par(
                'Compras do período',
                '$menosConta ${reais(totais.comprasCentavos)}',
                const Key('total-compras'),
              ),
              _par(
                'Custos do período',
                '$menosConta ${reais(totais.despesasCentavos)}',
                const Key('total-despesas'),
              ),
              const Divider(color: fio, height: 28),
              _par(
                'Caixa',
                reais(totais.caixaCentavos),
                const Key('total-caixa'),
                destaque: true,
              ),
            ],
          ),
        ),
        Cartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Lucro real por venda',
                style: TextStyle(fontFamily: 'Georgia', fontSize: 25),
              ),
              const SizedBox(height: 18),
              _par(
                'Vendas líquidas',
                reais(totais.vendasLiquidasCentavos),
                const Key('lucro-vendas'),
              ),
              _par(
                'Custo das peças vendidas',
                '$menosConta ${reais(totais.custoPecasCentavos)}',
                const Key('lucro-custo-pecas'),
              ),
              _par(
                'Custos do negócio (frete, embalagem etc.)',
                '$menosConta ${reais(totais.despesasCentavos)}',
                const Key('lucro-custos'),
              ),
              const Divider(color: fio, height: 28),
              _par(
                'Lucro real',
                reais(totais.lucroRealCentavos),
                const Key('total-lucro'),
                destaque: true,
              ),
              const SizedBox(height: 8),
              const Text(
                LedgerRules.fraseLucroReal,
                style: TextStyle(color: muted, fontSize: 13),
              ),
            ],
          ),
        ),
        Cartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Distribuição do lucro',
                style: TextStyle(fontFamily: 'Georgia', fontSize: 25),
              ),
              const SizedBox(height: 8),
              const Text(
                'Percentuais definidos para o lucro',
                style: TextStyle(color: muted, fontSize: 13),
              ),
              if (reparticao != null) ...[
                const SizedBox(height: 22),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Row(
                    children: [
                      if (reparticao.investir > 0)
                        Expanded(
                          flex: reparticao.investir,
                          child: Container(height: 12, color: vinho),
                        ),
                      if (reparticao.reservar > 0)
                        Expanded(
                          flex: reparticao.reservar,
                          child: Container(height: 12, color: ouro),
                        ),
                      if (reparticao.retirar > 0)
                        Expanded(
                          flex: reparticao.retirar,
                          child: Container(
                            height: 12,
                            color: const Color(0xFFD8BCC9),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (totais.lucroRealCentavos <= 0) ...[
                Text('Investir ${reais(0)}'),
                Text('Reservar ${reais(0)}'),
                Text('Retirar ${reais(0)}'),
                const Text(
                  LedgerRules.fraseSemLucro,
                  style: TextStyle(color: muted, fontSize: 13),
                ),
              ] else if (reparticao != null) ...[
                Text('Investir ${reais(dist.investirCentavos)}'),
                Text('Reservar ${reais(dist.reservarCentavos)}'),
                Text('Retirar ${reais(dist.retirarCentavos)}'),
              ],
              if (reparticao == null)
                const Text(LedgerRules.fraseDefinaReparticao),
              CampoTexto(
                rotulo: 'Investir',
                controller: _investir,
                onChanged: (_) {},
                campoKey: const Key('repartir-investir'),
              ),
              CampoTexto(
                rotulo: 'Reservar',
                controller: _reservar,
                onChanged: (_) {},
                campoKey: const Key('repartir-reservar'),
              ),
              CampoTexto(
                rotulo: 'Retirar',
                controller: _retirar,
                onChanged: (_) {},
                campoKey: const Key('repartir-retirar'),
              ),
              ElevatedButton(
                key: const Key('gravar-reparticao'),
                onPressed: _gravar,
                child: const Text('Gravar'),
              ),
              if (_avisoReparticao != null) Text(_avisoReparticao!),
            ],
          ),
        ),
        Cartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Lançamentos do período',
                style: TextStyle(fontFamily: 'Georgia', fontSize: 25),
              ),
              for (final lancamento in lista)
                _LinhaPeriodo(
                  lancamento: lancamento,
                  aoCorrigir: () => widget.aoCorrigir(lancamento),
                  aoApagar: () => widget.aoApagar(lancamento),
                  aoCancelar: () => widget.aoCancelar(lancamento),
                ),
            ],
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
      onPressed: () => _preset(preset),
      style: OutlinedButton.styleFrom(
        backgroundColor: ativo ? vinho : Colors.white,
        foregroundColor: ativo ? Colors.white : tinta,
        side: BorderSide(color: ativo ? vinho : fio),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(rotulo),
    );
  }

  String _curta(DataCivil data) =>
      '${data.dia.toString().padLeft(2, '0')}/${data.mes.toString().padLeft(2, '0')}';
}

class _LinhaPeriodo extends StatelessWidget {
  const _LinhaPeriodo({
    required this.lancamento,
    required this.aoCorrigir,
    required this.aoApagar,
    required this.aoCancelar,
  });

  final Lancamento lancamento;
  final VoidCallback aoCorrigir;
  final VoidCallback aoApagar;
  final VoidCallback aoCancelar;

  @override
  Widget build(BuildContext context) {
    final cancelada = lancamento.tipo == 'venda' && lancamento.cancelada;
    final detalhe = switch (lancamento.tipo) {
      'venda' =>
        '${lancamento.data.iso} · venda · ${reais(lancamento.liquidoCentavos ?? 0)}${cancelada ? ' · cancelada · ${lancamento.motivoCancelamento}' : ''}',
      'compra' => '${lancamento.data.iso} · compra',
      _ => '${lancamento.data.iso} · custo · ${reais(lancamento.valorCentavos ?? 0)}',
    };
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            detalhe,
            style: TextStyle(
              color: cancelada ? muted : tinta,
              decoration: cancelada ? TextDecoration.lineThrough : null,
            ),
          ),
          Wrap(
            children: [
              if (!cancelada && lancamento.tipo == 'venda')
                TextButton(
                  key: Key('cancelar-${lancamento.id}'),
                  onPressed: aoCancelar,
                  child: const Text('Cancelar'),
                ),
              if (!cancelada)
                TextButton(
                  key: Key('corrigir-${lancamento.id}'),
                  onPressed: aoCorrigir,
                  child: const Text('Corrigir'),
                ),
              TextButton(
                key: Key('apagar-${lancamento.id}'),
                onPressed: aoApagar,
                child: const Text('Apagar'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Widget _par(String rotulo, String valor, Key chave, {bool destaque = false}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(rotulo)),
        Text(
          valor,
          key: chave,
          style: destaque
              ? const TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 26,
                  color: vinho,
                )
              : const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
