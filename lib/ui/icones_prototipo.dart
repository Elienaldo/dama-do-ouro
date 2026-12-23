import 'package:material_ui/material_ui.dart';

/// Ícones do protótipo, desenhados no mesmo espaço de 24 × 24 dos SVGs.
class IconePrototipo extends StatelessWidget {
  const IconePrototipo.navegacao(
    int indice, {
    super.key,
    this.cor,
    this.tamanho = 22,
  }) : _indice = indice;

  IconePrototipo.categoria(
    String categoria, {
    super.key,
    this.cor,
    this.tamanho = 28,
  }) : _indice = _indiceDaCategoria(categoria);

  static int _indiceDaCategoria(String categoria) {
    final nome = categoria.toLowerCase();
    if (nome.contains('pulseira') || nome.contains('bracelete')) {
      return 6;
    }
    if (nome.contains('brinco')) {
      return 5;
    }
    if (nome.contains('corrente')) {
      return 7;
    }
    if (nome.contains('anel') || nome.contains('anéis') || nome.contains('aneis')) {
      return 8;
    }
    return 8;
  }

  final int _indice;
  final Color? cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(tamanho),
        painter: _DesenhoIcone(
          _indice,
          cor ?? IconTheme.of(context).color ?? tintaPadrao,
        ),
      ),
    );
  }
}

const tintaPadrao = Color(0xFF2C252A);

class _DesenhoIcone extends CustomPainter {
  const _DesenhoIcone(this.indice, this.cor);

  final int indice;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final p = Path();
    switch (indice) {
      case 0:
        p.moveTo(4, 8);
        p.lineTo(20, 8);
        p.lineTo(19, 21);
        p.lineTo(5, 21);
        p.close();
        p.moveTo(8, 9);
        p.lineTo(8, 6);
        p.arcToPoint(const Offset(16, 6), radius: const Radius.circular(4));
        p.lineTo(16, 9);
      case 1:
        p.moveTo(3, 20);
        p.lineTo(21, 20);
        p.moveTo(5, 16);
        p.lineTo(5, 11);
        p.moveTo(11, 16);
        p.lineTo(11, 4);
        p.moveTo(17, 16);
        p.lineTo(17, 8);
      case 2:
        p.moveTo(4, 6);
        p.lineTo(20, 6);
        p.moveTo(4, 12);
        p.lineTo(16, 12);
        p.moveTo(4, 18);
        p.lineTo(12, 18);
      case 3:
        p.moveTo(3, 7);
        p.lineTo(12, 3);
        p.lineTo(21, 7);
        p.lineTo(12, 11);
        p.close();
        p.moveTo(3, 7);
        p.lineTo(3, 17);
        p.lineTo(12, 22);
        p.lineTo(21, 17);
        p.lineTo(21, 7);
        p.moveTo(12, 11);
        p.lineTo(12, 22);
      case 4:
        p.moveTo(5, 3);
        p.lineTo(7, 4);
        p.lineTo(9, 3);
        p.lineTo(12, 4);
        p.lineTo(15, 3);
        p.lineTo(17, 4);
        p.lineTo(19, 3);
        p.lineTo(19, 21);
        p.lineTo(16, 19);
        p.lineTo(12, 21);
        p.lineTo(8, 19);
        p.lineTo(5, 21);
        p.close();
        p.moveTo(9, 9);
        p.lineTo(15, 9);
        p.moveTo(9, 13);
        p.lineTo(13, 13);
      case 5:
        p.moveTo(7, 4);
        p.cubicTo(0, 6, 2, 20, 8, 19);
        p.cubicTo(14, 18, 13, 7, 8, 6);
        p.moveTo(16, 3);
        p.cubicTo(11, 4, 12, 12, 15, 16);
        p.cubicTo(18, 20, 23, 15, 22, 9);
        p.cubicTo(21.5, 6, 20, 4, 18, 4);
      case 6:
        p.moveTo(3, 13);
        p.cubicTo(3, 7, 20, 0, 21, 7);
        p.cubicTo(23, 14, 4, 24, 3, 16);
        p.close();
        p.moveTo(4, 15);
        p.cubicTo(8, 16, 17, 11, 20, 6);
      case 7:
        p.moveTo(3, 4);
        p.cubicTo(4, 13, 8, 19, 12, 19);
        p.cubicTo(16, 19, 21, 10, 22, 4);
        p.moveTo(2, 4);
        p.cubicTo(3, 12, 7, 16, 12, 16);
        p.cubicTo(17, 16, 20, 11, 21, 4);
        p.moveTo(10, 18);
        p.lineTo(12, 22);
        p.lineTo(14, 18);
      case 8:
        p.moveTo(7, 11);
        p.arcToPoint(
          const Offset(17, 11),
          radius: const Radius.circular(7),
          largeArc: true,
          clockwise: false,
        );
        p.moveTo(7, 6);
        p.lineTo(10, 3);
        p.lineTo(14, 3);
        p.lineTo(17, 6);
        p.lineTo(12, 12);
        p.close();
        p.moveTo(7, 6);
        p.lineTo(17, 6);
    }
    canvas.drawPath(
      p,
      Paint()
        ..color = cor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DesenhoIcone oldDelegate) =>
      oldDelegate.indice != indice || oldDelegate.cor != cor;
}
