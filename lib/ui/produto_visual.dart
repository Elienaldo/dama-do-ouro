import 'package:material_ui/material_ui.dart';

import '../domain/catalogo.dart';
import 'tema.dart';
import 'icones_prototipo.dart';

class IdentidadeProduto extends StatelessWidget {
  const IdentidadeProduto({
    super.key,
    required this.nome,
    required this.categoriaId,
    required this.detalhe,
  });

  final String nome;
  final String categoriaId;
  final String detalhe;

  @override
  Widget build(BuildContext context) {
    final rosa = categoriaId == 'braceletes' || categoriaId == 'aneis';
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: rosa ? const Color(0xFFF4EAF0) : const Color(0xFFF6EFDF),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Center(
            child: IconePrototipo.categoria(
              categoriaId,
              cor: rosa ? const Color(0xFF8C5870) : const Color(0xFF886125),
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
                nome,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(detalhe, style: const TextStyle(fontSize: 13, color: muted)),
            ],
          ),
        ),
      ],
    );
  }
}

class VarianteProduto extends StatefulWidget {
  const VarianteProduto({
    super.key,
    required this.acabamento,
    required this.quantidade,
    required this.menosKey,
    required this.maisKey,
    required this.quantidadeKey,
    required this.aoMenos,
    required this.aoMais,
    required this.aoDigitar,
    this.maisLigado = true,
    this.detalhe,
    this.aviso,
    this.rotulo,
  });

  final String acabamento;
  final int quantidade;
  final Key menosKey, maisKey, quantidadeKey;
  final VoidCallback aoMenos, aoMais;
  final ValueChanged<int> aoDigitar;
  final bool maisLigado;
  final String? detalhe, aviso, rotulo;

  @override
  State<VarianteProduto> createState() => _VarianteProdutoState();
}

class _VarianteProdutoState extends State<VarianteProduto> {
  late final TextEditingController _quantidade;

  @override
  void initState() {
    super.initState();
    _quantidade = TextEditingController(text: '${widget.quantidade}');
  }

  @override
  void didUpdateWidget(covariant VarianteProduto oldWidget) {
    super.didUpdateWidget(oldWidget);
    final texto = '${widget.quantidade}';
    if (_quantidade.text != texto) {
      _quantidade.value = TextEditingValue(
        text: texto,
        selection: TextSelection.collapsed(offset: texto.length),
      );
    }
  }

  @override
  void dispose() {
    _quantidade.dispose();
    super.dispose();
  }

  void _aoDigitar(String texto) {
    if (texto.trim().isEmpty) {
      widget.aoDigitar(0);
      return;
    }
    final valor = int.tryParse(texto.trim());
    if (valor == null) {
      return;
    }
    widget.aoDigitar(valor < 0 ? 0 : valor);
  }

  @override
  Widget build(BuildContext context) {
    final prata = widget.acabamento == acabamentoPrateado;
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 5, 7, 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFDFA), Colors.white],
        ),
        border: Border.all(color: fio),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: prata
                        ? [const Color(0xFFEFF2F5), const Color(0xFF9099A6)]
                        : [const Color(0xFFF7E3A4), const Color(0xFFAA7A28)],
                  ),
                  border: Border.all(
                    color: prata
                        ? const Color(0xFFABB0B6)
                        : const Color(0xFFBD9850),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.rotulo ?? rotuloAcabamento[widget.acabamento]!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF5C5357),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.detalhe != null && !widget.detalhe!.contains('Estoque'))
                Flexible(
                  child: Text(
                    widget.detalhe!,
                    style: const TextStyle(fontSize: 12, color: muted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
          if (widget.detalhe != null && widget.detalhe!.contains('Estoque'))
            Text(widget.detalhe!, style: const TextStyle(fontSize: 12, color: muted)),
          if (widget.aviso != null)
            Text(
              widget.aviso!,
              style: const TextStyle(fontSize: 12, color: Color(0xFF934E22)),
            ),
          Row(
            children: [
              _botao(widget.menosKey, '−', widget.quantidade > 0, widget.aoMenos),
              Expanded(
                child: TextField(
                  key: widget.quantidadeKey,
                  controller: _quantidade,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w700, color: tinta),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                    focusedBorder: focoBorda,
                  ),
                  onChanged: _aoDigitar,
                ),
              ),
              _botao(widget.maisKey, '+', widget.maisLigado, widget.aoMais),
            ],
          ),
        ],
      ),
    );
  }

  Widget _botao(Key key, String texto, bool ligado, VoidCallback acao) =>
      TextButton(
        key: key,
        style: TextButton.styleFrom(
          minimumSize: const Size(42, 42),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: acao,
        child: Text(
          texto,
          style: TextStyle(fontSize: 22, color: ligado ? vinho : maisDesligado),
        ),
      );
}
