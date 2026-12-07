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
    final erro = await widget.deps.store.salvarReparticao(investir, reservar, retirar);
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Período', style: estiloTitulo),
        const SizedBox(height: 12),
        Cartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Intervalo', style: TextStyle(fontFamily: 'Georgia', fontSize: 25)),
              Wrap(
                spacing: 8,
                children: [
                  _pill('1ª quinzena', () => _preset(PresetPeriodo.primeira)),
                  _pill('2ª quinzena', () => _preset(PresetPeriodo.segunda)),
                  _pill('Mês inteiro', () => _preset(PresetPeriodo.mes)),
                ],
              ),
              CampoTexto(
                rotulo: 'De',
                controller: _de,
                onChanged: (_) => _aoEditarDatas(),
                campoKey: const Key('periodo-de'),
              ),
              CampoTexto(
                rotulo: 'Até',
                controller: _ate,
                onChanged: (_) => _aoEditarDatas(),
                campoKey: const Key('periodo-ate'),
              ),
              if (_avisoDatas != null) Text(_avisoDatas!),
            ],
          ),
        ),
        Cartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Resultado', style: TextStyle(fontFamily: 'Georgia', fontSize: 25)),
              _par('Vendas líquidas', reais(totais.vendasLiquidasCentavos), const Key('total-vendas')),
              _par('Despesas', '$menosConta ${reais(totais.despesasCentavos)}', const Key('total-despesas')),
              _par(
                'Compras de lotes',
                '$menosConta ${reais(totais.comprasCentavos)}',
                const Key('total-compras'),
              ),
              _par('Lucro', reais(totais.lucroCentavos), const Key('total-lucro')),
            ],
          ),
        ),
        Cartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Distribuição do lucro', style: TextStyle(fontFamily: 'Georgia', fontSize: 25)),
              if (totais.lucroCentavos <= 0) ...[
                Text('Investir ${reais(0)}'),
                Text('Reservar ${reais(0)}'),
                Text('Retirar ${reais(0)}'),
                const Text(LedgerRules.fraseSemLucro),
              ] else if (store.reparticao != null) ...[
                Text('Investir ${reais(dist.investirCentavos)}'),
                Text('Reservar ${reais(dist.reservarCentavos)}'),
                Text('Retirar ${reais(dist.retirarCentavos)}'),
              ],
              if (store.reparticao == null) const Text(LedgerRules.fraseDefinaReparticao),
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
        for (final lancamento in lista)
          Row(
            children: [
              Expanded(child: Text('${lancamento.data.iso} ${lancamento.tipo}')),
              TextButton(onPressed: () => widget.aoCorrigir(lancamento), child: const Text('Corrigir')),
              TextButton(onPressed: () => widget.aoApagar(lancamento), child: const Text('Apagar')),
            ],
          ),
      ],
    );
  }

  Widget _pill(String rotulo, VoidCallback aoTocar) {
    return OutlinedButton(onPressed: aoTocar, child: Text(rotulo));
  }
}

Widget _par(String rotulo, String valor, Key chave) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(rotulo)),
        Text(valor, key: chave),
      ],
    ),
  );
}
