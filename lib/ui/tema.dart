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
  fontFamilyFallback: ['serif'],
  fontSize: 36,
  height: 1.12,
  color: tinta,
  letterSpacing: -1.2,
);

TextStyle tituloDama(BuildContext context) => estiloTitulo.copyWith(
  fontSize: MediaQuery.sizeOf(context).width <= quebraLargura ? 31 : 36,
);

const estiloCorpo = TextStyle(
  fontFamily: 'system-ui',
  fontSize: 16,
  height: 1.5,
  color: tinta,
);

const focoBorda = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(10)),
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
      filled: true,
      fillColor: Color(0xFFFCFAFB),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: Color(0xFFD7CED2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: Color(0xFFD7CED2)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: vinho,
        foregroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
  );
}

class Cartao extends StatelessWidget {
  const Cartao({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final estreita = MediaQuery.sizeOf(context).width <= quebraLargura;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(estreita ? 18 : 24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        border: Border.all(color: fio),
        borderRadius: BorderRadius.circular(estreita ? 16 : 19),
      ),
      child: child,
    );
  }
}

class Heroi extends StatelessWidget {
  const Heroi({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.sub,
  });

  final String rotulo;
  final String valor;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final estreita = MediaQuery.sizeOf(context).width <= quebraLargura;
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: estreita ? 16 : 22),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF392437), Color(0xFF61354B), Color(0xFF6E4152)],
          stops: [0, .78, 1],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            right: estreita ? -70 : 0,
            top: -69,
            child: const _Ornamento(),
          ),
          Positioned(
            right: estreita ? -5 : 65,
            top: 66,
            child: const _Ornamento(),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: estreita ? 20 : 30,
              vertical: estreita ? 20 : 26,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rotulo.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFFF3DBBA),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.7,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  valor,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontFamilyFallback: const ['serif'],
                    fontSize: estreita ? 40 : 48,
                    height: 1.17,
                    color: const Color(0xFFFFFFFF),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  sub,
                  style: const TextStyle(
                    color: Color(0xFFEFDEE4),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Ornamento extends StatelessWidget {
  const _Ornamento();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.rotate(
        angle: .75,
        child: Container(
          width: 155,
          height: 220,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(110),
            border: Border.all(
              color: const Color(0xFFCAA978).withValues(alpha: .85),
              width: 3,
            ),
          ),
          child: Container(
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(110),
              border: Border.all(
                color: const Color(0xFFCAA978).withValues(alpha: .85),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget grade({
  required bool larga,
  required Widget esquerda,
  required Widget direita,
}) {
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

void avisar(BuildContext context, String texto) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) {
    return;
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(texto), behavior: SnackBarBehavior.floating),
    );
}

void prepararProximoLancamento({
  required GlobalKey chavePecas,
  FocusNode? focoPecas,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    FocusManager.instance.primaryFocus?.unfocus();
    final contexto = chavePecas.currentContext;
    if (contexto != null && contexto.mounted) {
      Scrollable.ensureVisible(contexto, alignment: 0);
    }
    if (focoPecas != null && focoPecas.canRequestFocus) {
      focoPecas.requestFocus();
    }
  });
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
    this.data = false,
  });

  final String rotulo;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final Key? campoKey;
  final TextInputType teclado;
  final bool oculto;
  final bool data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rotulo,
            style: const TextStyle(fontSize: 14, color: Color(0xFF554B51)),
          ),
          const SizedBox(height: 5),
          TextField(
            key: campoKey,
            controller: controller,
            keyboardType: data ? TextInputType.datetime : teclado,
            obscureText: oculto,
            style: estiloCorpo,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              focusedBorder: focoBorda,
              suffixIcon: data
                  ? IconButton(
                      tooltip: 'Escolher data',
                      icon: const Icon(Icons.calendar_today_outlined, size: 19),
                      onPressed: () async {
                        final lida = DateTime.tryParse(controller.text);
                        final inicial =
                            lida == null || lida.year < 1 || lida.year > 9999
                            ? DateTime.now()
                            : lida;
                        final escolhida = await showDatePicker(
                          context: context,
                          initialDate: inicial,
                          firstDate: DateTime(1),
                          lastDate: DateTime(9999),
                        );
                        if (escolhida != null && context.mounted) {
                          final texto =
                              '${escolhida.year.toString().padLeft(4, '0')}-${escolhida.month.toString().padLeft(2, '0')}-${escolhida.day.toString().padLeft(2, '0')}';
                          controller.text = texto;
                          onChanged(texto);
                        }
                      },
                    )
                  : null,
            ),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
