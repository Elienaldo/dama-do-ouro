import 'package:material_ui/material_ui.dart';

import 'tema.dart';

class CamposIntervalo extends StatelessWidget {
  const CamposIntervalo({
    super.key,
    required this.de,
    required this.ate,
    required this.chaveDe,
    required this.chaveAte,
    required this.aoAlterar,
  });

  final TextEditingController de;
  final TextEditingController ate;
  final Key chaveDe;
  final Key chaveAte;
  final VoidCallback aoAlterar;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final texto = TextPainter(
          text: const TextSpan(text: '8888-88-88', style: estiloCorpo),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final larguraCampo = texto.width + 80;
        texto.dispose();
        final campoDe = CampoTexto(
          rotulo: 'De',
          controller: de,
          onChanged: (_) => aoAlterar(),
          campoKey: chaveDe,
          data: true,
        );
        final campoAte = CampoTexto(
          rotulo: 'Até',
          controller: ate,
          onChanged: (_) => aoAlterar(),
          campoKey: chaveAte,
          data: true,
        );
        if (constraints.maxWidth < 2 * larguraCampo + 10) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [campoDe, campoAte],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: campoDe),
            const SizedBox(width: 10),
            Expanded(child: campoAte),
          ],
        );
      },
    );
  }
}
