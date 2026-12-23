import 'package:material_ui/material_ui.dart';

import '../auth/auth_session.dart';
import '../domain/data_civil.dart';
import '../domain/dinheiro.dart';
import '../domain/lancamento.dart';
import '../domain/ledger_rules.dart';
import 'compra_tela.dart';
import 'custo_tela.dart';
import 'periodo_tela.dart';
import 'saida_tela.dart';
import 'tema.dart';
import 'icones_prototipo.dart';
import 'venda_tela.dart';

const abas = ['Venda', 'Lucro', 'Movimentação', 'Compra', 'Custo'];
const abasCurtas = ['Venda', 'Lucro', 'Movim.', 'Compra', 'Custo'];
const titulos = [
  'Nova venda',
  'Lucro por período',
  'Movimentação',
  'Compra do lote',
  'Novo custo',
];

class FeiraApp extends StatelessWidget {
  const FeiraApp({super.key, required this.deps});

  final FeiraDeps deps;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dama do Ouro',
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: temaDama(),
      home: FeiraShell(deps: deps),
    );
  }
}

class FeiraShell extends StatefulWidget {
  const FeiraShell({super.key, required this.deps});

  final FeiraDeps deps;

  @override
  State<FeiraShell> createState() => FeiraShellState();
}

class FeiraShellState extends State<FeiraShell> {
  int _pagina = 0;
  Lancamento? _edicao;

  FeiraDeps get deps => widget.deps;

  @override
  void initState() {
    super.initState();
    deps.store.addListener(_atualizar);
    deps.auth.addListener(_atualizar);
  }

  @override
  void dispose() {
    deps.store.removeListener(_atualizar);
    deps.auth.removeListener(_atualizar);
    super.dispose();
  }

  void _atualizar() {
    if (mounted) {
      setState(() {});
    }
  }

  void abrirPagina(int indice) {
    setState(() {
      _pagina = indice;
      if (indice != 0 && indice != 3 && indice != 4) {
        _edicao = null;
      }
    });
  }

  void corrigir(Lancamento lancamento) {
    if (lancamento.tipo == 'venda' && lancamento.cancelada) {
      return;
    }
    setState(() {
      _edicao = lancamento;
      if (lancamento.tipo == 'compra') {
        _pagina = 3;
      } else if (lancamento.tipo == 'custo') {
        _pagina = 4;
      } else {
        _pagina = 0;
      }
    });
  }

  Future<void> pedirCancelar(Lancamento lancamento) async {
    if (lancamento.tipo != 'venda' || lancamento.cancelada) {
      return;
    }
    final motivo = TextEditingController();
    String? aviso;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogo) {
            return AlertDialog(
              title: const Text('Cancelar venda'),
              content: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Motivo e observação'),
                    TextField(
                      key: const Key('motivo-cancelamento'),
                      controller: motivo,
                      maxLines: 3,
                    ),
                    if (aviso != null) Text(aviso!),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Voltar'),
                ),
                TextButton(
                  key: const Key('confirmar-cancelamento'),
                  onPressed: () {
                    final recusa = LedgerRules.recusaCancelamento(
                      venda: lancamento,
                      motivo: motivo.text,
                    );
                    if (recusa != null) {
                      setDialogo(() => aviso = recusa);
                      return;
                    }
                    Navigator.pop(context, true);
                  },
                  child: const Text('Confirmar cancelamento'),
                ),
              ],
            );
          },
        );
      },
    );
    final texto = motivo.text.trim();
    if (confirmar == true) {
      await deps.store.salvar(lancamento.comoVenda.cancelar(texto).lancamento);
    }
  }

  Future<void> pedirApagar(Lancamento lancamento) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: const Text(LedgerRules.fraseApagar),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Apagar'),
            ),
          ],
        );
      },
    );
    if (confirmar == true) {
      await deps.store.apagar(lancamento.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!deps.firebaseConfigurado) {
      return const Scaffold(
        backgroundColor: papel,
        body: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Este aparelho ainda não tem o projeto Firebase. O acesso único fica para quando o google-services.json estiver no build.',
          ),
        ),
      );
    }
    if (!deps.auth.temSessao) {
      return Scaffold(
        backgroundColor: papel,
        body: AcessoTela(deps: deps),
      );
    }
    final largura = MediaQuery.sizeOf(context).width;
    final estreita = largura <= quebraLargura;
    final larga = !estreita;
    return Scaffold(
      backgroundColor: papel,
      body: DefaultTextStyle(
        style: estiloCorpo,
        child: Column(
          children: [
            _Cabecalho(altura: estreita ? 61 : 69, data: deps.hoje),
            if (!estreita)
              _Barra(pagina: _pagina, inferior: false, aoTocar: abrirPagina),
            Expanded(
              child: SingleChildScrollView(
                key: const Key('miolo'),
                padding: EdgeInsets.fromLTRB(
                  estreita ? 14 : 20,
                  estreita ? 20 : 28,
                  estreita ? 14 : 20,
                  estreita ? 16 : 60,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: _paginaDe(larga),
                  ),
                ),
              ),
            ),
            if (estreita)
              _Barra(pagina: _pagina, inferior: true, aoTocar: abrirPagina),
          ],
        ),
      ),
    );
  }

  Widget _paginaDe(bool larga) {
    final edicao = _edicao;
    switch (_pagina) {
      case 0:
        return VendaTela(
          key: ValueKey(edicao?.tipo == 'venda' ? edicao!.id : 'nova-venda'),
          deps: deps,
          larga: larga,
          edicao: edicao?.tipo == 'venda' ? edicao : null,
          aoAbrirResumo: _abrirResumo,
          aoSalvarEdicao: () => setState(() => _edicao = null),
        );
      case 1:
        return PeriodoTela(
          deps: deps,
          aoCorrigir: corrigir,
          aoApagar: pedirApagar,
          aoCancelar: pedirCancelar,
        );
      case 2:
        return SaidaTela(deps: deps);
      case 3:
        return CompraTela(
          key: ValueKey(edicao?.tipo == 'compra' ? edicao!.id : 'nova-compra'),
          deps: deps,
          larga: larga,
          edicao: edicao?.tipo == 'compra' ? edicao : null,
          aoSalvarEdicao: () => setState(() => _edicao = null),
        );
      case 4:
        return CustoTela(
          deps: deps,
          edicao: edicao?.tipo == 'custo' ? edicao : null,
          aoSalvarEdicao: () => setState(() => _edicao = null),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Future<void> _abrirResumo() async {
    final dia = deps.hoje;
    await showDialog<void>(
      context: context,
      builder: (context) {
        return ListenableBuilder(
          listenable: deps.store,
          builder: (context, _) {
            final resumo = LedgerRules.resumoDoDia(deps.store.lancamentos, dia);
            return AlertDialog(
              title: const Text('Resumo do dia'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _par('Vendas registradas', '${resumo.vendas}'),
                    _par('Peças vendidas', '${resumo.pecas}'),
                    _par('Vendas líquidas', reais(resumo.liquidasCentavos)),
                    for (final lancamento in resumo.lancamentos)
                      _LinhaLancamento(
                        lancamento: lancamento,
                        aoCorrigir: () {
                          Navigator.pop(context);
                          corrigir(lancamento);
                        },
                        aoCancelar: () async {
                          Navigator.pop(context);
                          await pedirCancelar(lancamento);
                        },
                        aoApagar: () async {
                          Navigator.pop(context);
                          await pedirApagar(lancamento);
                        },
                      ),
                  ],
                ),
              ),
              actions: [
                Semantics(
                  label: 'Fechar',
                  button: true,
                  excludeSemantics: true,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Fechar'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _Cabecalho extends StatelessWidget {
  const _Cabecalho({required this.altura, required this.data});

  final double altura;
  final DataCivil data;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('cabecalho'),
      height: altura,
      color: cabecalhoCor,
      padding: EdgeInsets.symmetric(
        horizontal: MediaQuery.sizeOf(context).width <= quebraLargura ? 18 : 20,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Row(
            children: [
              Image.asset(
                'assets/dama-do-ouro.png',
                key: const Key('marca'),
                width: 50,
                height: 35,
                fit: BoxFit.contain,
              ),
              const Spacer(),
              Text(
                data.curta,
                style: TextStyle(
                  color: const Color(0xFFEDE2DA),
                  fontSize: altura == 61 ? 12 : 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Barra extends StatelessWidget {
  const _Barra({
    required this.pagina,
    required this.inferior,
    required this.aoTocar,
  });

  final int pagina;
  final bool inferior;
  final ValueChanged<int> aoTocar;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('barra'),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        border: Border(
          top: BorderSide(color: inferior ? fio : const Color(0x00000000)),
          bottom: BorderSide(color: inferior ? const Color(0x00000000) : fio),
        ),
      ),
      child: SafeArea(
        top: false,
        bottom: inferior,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < abas.length; i++)
              if (inferior) Expanded(child: item(i)) else item(i),
          ],
        ),
      ),
    );
  }

  Widget item(int i) {
    final ativo = pagina == i;
    return DecoratedBox(
      key: Key('tab-decor-${abas[i]}'),
      decoration: BoxDecoration(
        color: ativo && inferior ? abaAtivaFundo : null,
        border: Border(
          top: inferior
              ? BorderSide(color: ativo ? vinho : Colors.transparent, width: 3)
              : BorderSide.none,
          bottom: !inferior
              ? BorderSide(color: ativo ? vinho : Colors.transparent, width: 3)
              : BorderSide.none,
        ),
      ),
      child: TextButton(
        key: Key('tab-${abas[i]}'),
        onPressed: () => aoTocar(i),
        style: TextButton.styleFrom(
          foregroundColor: ativo ? vinho : const Color(0xFF6A6065),
          padding: EdgeInsets.symmetric(
            horizontal: inferior ? 1 : 20,
            vertical: inferior ? 9 : 13,
          ),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: const RoundedRectangleBorder(),
        ),
        child: Flex(
          direction: inferior ? Axis.vertical : Axis.horizontal,
          mainAxisSize: MainAxisSize.min,
          children: [
            IconePrototipo.navegacao(
              i,
              cor: ativo ? vinho : const Color(0xFF6A6065),
              tamanho: 22,
            ),
            SizedBox(width: inferior ? 0 : 8, height: inferior ? 3 : 0),
            Text(
              inferior ? abasCurtas[i] : abas[i],
              style: TextStyle(
                fontSize: inferior ? 12 : 16,
                fontWeight: ativo ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinhaLancamento extends StatelessWidget {
  const _LinhaLancamento({
    required this.lancamento,
    required this.aoCorrigir,
    required this.aoCancelar,
    required this.aoApagar,
  });

  final Lancamento lancamento;
  final VoidCallback aoCorrigir;
  final VoidCallback aoCancelar;
  final VoidCallback aoApagar;

  @override
  Widget build(BuildContext context) {
    final cancelada = lancamento.tipo == 'venda' && lancamento.cancelada;
    final detalhe = switch (lancamento.tipo) {
      'venda' =>
        '${lancamento.data.iso} · ${reais(lancamento.liquidoCentavos ?? 0)}${cancelada ? ' · cancelada · ${lancamento.motivoCancelamento}' : ''}',
      'compra' => '${lancamento.data.iso} · compra',
      _ => '${lancamento.data.iso} · ${reais(lancamento.valorCentavos ?? 0)}',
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
              if (!cancelada)
                TextButton(onPressed: aoCorrigir, child: const Text('Corrigir')),
              if (!cancelada && lancamento.tipo == 'venda')
                TextButton(onPressed: aoCancelar, child: const Text('Cancelar')),
              TextButton(onPressed: aoApagar, child: const Text('Apagar')),
            ],
          ),
        ],
      ),
    );
  }
}

Widget _par(String rotulo, String valor) {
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

class AcessoTela extends StatefulWidget {
  const AcessoTela({super.key, required this.deps});

  final FeiraDeps deps;

  @override
  State<AcessoTela> createState() => _AcessoTelaState();
}

class _AcessoTelaState extends State<AcessoTela> {
  final _email = TextEditingController();
  final _senha = TextEditingController();
  String? _aviso;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    try {
      await widget.deps.auth.entrar(_email.text, _senha.text);
    } on FalhaRede {
      setState(() => _aviso = LedgerRules.fraseSemInternet);
    } on FalhaAcesso {
      setState(() => _aviso = LedgerRules.fraseFalhaLocal);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.deps.auth.temRede) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text(LedgerRules.fraseSemInternet),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Acesso', style: estiloTitulo),
          const SizedBox(height: 12),
          CampoTexto(
            rotulo: 'E-mail',
            controller: _email,
            onChanged: (_) {},
            campoKey: const Key('acesso-email'),
            teclado: TextInputType.emailAddress,
          ),
          CampoTexto(
            rotulo: 'Senha',
            controller: _senha,
            onChanged: (_) {},
            campoKey: const Key('acesso-senha'),
            teclado: TextInputType.visiblePassword,
            oculto: true,
          ),
          ElevatedButton(onPressed: _entrar, child: const Text('Entrar')),
          if (_aviso != null) Text(_aviso!),
        ],
      ),
    );
  }
}
