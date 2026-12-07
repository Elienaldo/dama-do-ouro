import 'package:material_ui/material_ui.dart';

const papel = Color(0xFFF6F1E7);
const tinta = Color(0xFF2C252A);
const vinho = Color(0xFF502A41);
const ouro = Color(0xFFAD8745);
const fio = Color(0xFFE6DFE0);
const cabecalhoCor = Color(0xFF30212E);
const abaAtivaFundo = Color(0xFFF6EFF4);
const maisDesligado = Color(0xFFC9C3C5);
const muted = Color(0xFF71666A);

const quebraLargura = 740.0;

const estiloTitulo = TextStyle(
  fontFamily: 'Georgia',
  fontSize: 36,
  height: 1.12,
  color: tinta,
  letterSpacing: -1.2,
);

const estiloCorpo = TextStyle(
  fontFamily: 'system-ui',
  fontSize: 16,
  height: 1.5,
  color: tinta,
);

const focoBorda = OutlineInputBorder(
  borderSide: BorderSide(color: ouro, width: 3),
);

ThemeData temaDama() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: papel,
    fontFamily: 'system-ui',
    colorScheme: ColorScheme.fromSeed(seedColor: vinho, surface: papel),
    textTheme: const TextTheme(
      bodyLarge: estiloCorpo,
      bodyMedium: estiloCorpo,
      titleLarge: estiloTitulo,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      focusedBorder: focoBorda,
      border: OutlineInputBorder(borderSide: BorderSide(color: fio)),
    ),
  );
}

class Cartao extends StatelessWidget {
  const Cartao({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        border: Border.all(color: fio),
        borderRadius: BorderRadius.circular(19),
      ),
      child: child,
    );
  }
}

class Heroi extends StatelessWidget {
  const Heroi({super.key, required this.rotulo, required this.valor, required this.sub});

  final String rotulo;
  final String valor;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.fromLTRB(30, 26, 30, 26),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF392437), Color(0xFF61354B)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rotulo,
            style: const TextStyle(color: Color(0xFFF3DBBA), fontSize: 12, letterSpacing: 1.7),
          ),
          const SizedBox(height: 8),
          Text(
            valor,
            style: const TextStyle(fontFamily: 'Georgia', fontSize: 48, height: 1.17, color: Color(0xFFFFFFFF)),
          ),
          Text(sub, style: const TextStyle(color: Color(0xFFEFDEE4), fontSize: 13)),
        ],
      ),
    );
  }
}

Widget grade({required bool larga, required Widget esquerda, required Widget direita}) {
  if (!larga) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [esquerda, direita],
    );
  }
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(flex: 5, child: esquerda),
      const SizedBox(width: 22),
      Expanded(flex: 4, child: direita),
    ],
  );
}

class CampoTexto extends StatelessWidget {
  const CampoTexto({
    super.key,
    required this.rotulo,
    required this.controller,
    required this.onChanged,
    this.campoKey,
    this.teclado = TextInputType.number,
    this.oculto = false,
  });

  final String rotulo;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final Key? campoKey;
  final TextInputType teclado;
  final bool oculto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rotulo, style: const TextStyle(fontSize: 14, color: Color(0xFF554B51))),
          const SizedBox(height: 5),
          TextField(
            key: campoKey,
            controller: controller,
            keyboardType: teclado,
            obscureText: oculto,
            style: estiloCorpo,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              focusedBorder: focoBorda,
            ),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
