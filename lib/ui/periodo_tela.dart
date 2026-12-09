import 'package:material_ui/material_ui.dart';

import '../domain/data_civil.dart';
import '../domain/dinheiro.dart';
import '../domain/lancamento.dart';
import '../domain/ledger_rules.dart';
import 'tema.dart';
import 'venda_tela.dart';

class PeriodoTela extends StatefulWidget {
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
      lucroCentavos: totais.lucroCentavos,
      gravada: store.reparticao,
    );
    final lista = LedgerRules.noIntervalo(store.lancamentos, _intervalo);
    final larga = MediaQuery.sizeOf(context).width > quebraLargura;
    final reparticao = store.reparticao;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Período', style: tituloDama(context)),
        const SizedBox(height: 14),
        Heroi(
          rotulo: 'LUCRO DO PERÍODO',
          valor: reais(totais.lucroCentavos),
          sub: '${_curta(_intervalo.de)} a ${_curta(_intervalo.ate)}',
        ),
        grade(
          larga: larga,
          esquerda: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CampoTexto(
                            rotulo: 'De',
                            controller: _de,
                            onChanged: (_) => _aoEditarDatas(),
                            campoKey: const Key('periodo-de'),
                            data: true,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CampoTexto(
                            rotulo: 'Até',
                            controller: _ate,
                            onChanged: (_) => _aoEditarDatas(),
                            campoKey: const Key('periodo-ate'),
                            data: true,
                          ),
                        ),
                      ],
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
                      'Resultado',
                      style: TextStyle(fontFamily: 'Georgia', fontSize: 25),
                    ),
                    const SizedBox(height: 18),
                    _par(
                      'Vendas líquidas',
                      reais(totais.vendasLiquidasCentavos),
                      const Key('total-vendas'),
                    ),
                    _par(
                      'Despesas',
                      '$menosConta ${reais(totais.despesasCentavos)}',
                      const Key('total-despesas'),
                    ),
                    _par(
                      'Compras de lotes',
                      '$menosConta ${reais(totais.comprasCentavos)}',
                      const Key('total-compras'),
                    ),
                    const Divider(color: fio, height: 28),
                    _par(
                      'Lucro',
                      reais(totais.lucroCentavos),
                      const Key('total-lucro'),
                      destaque: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          direita: Cartao(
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
                if (totais.lucroCentavos <= 0) ...[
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
        ),
        for (final lancamento in lista)
          Row(
            children: [
              Expanded(
                child: Text('${lancamento.data.iso} ${lancamento.tipo}'),
              ),
              TextButton(
                onPressed: () => widget.aoCorrigir(lancamento),
                child: const Text('Corrigir'),
              ),
              TextButton(
                onPressed: () => widget.aoApagar(lancamento),
                child: const Text('Apagar'),
              ),
            ],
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
