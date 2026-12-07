import 'dart:math';

class GeradorDeIds {
  GeradorDeIds({
    required this.aparelho,
    required int proximoNumero,
    this.aoAvancar,
  }) : _proximo = proximoNumero;

  final String aparelho;
  int _proximo;
  final void Function(int proximo)? aoAvancar;

  String proximo() {
    final id = '$aparelho-$_proximo';
    _proximo += 1;
    aoAvancar?.call(_proximo);
    return id;
  }

  static GeradorDeIds abrir(
    Map<String, Object?> memoria, {
    String Function()? aleatorio,
    void Function(String aparelho, int proximo)? gravar,
  }) {
    var aparelho = memoria['aparelho'] as String? ?? '';
    if (aparelho.isEmpty) {
      aparelho = (aleatorio ?? aparelhoAleatorio)();
      memoria['aparelho'] = aparelho;
    }
    final numero = memoria['proximo'] as int? ?? 1;
    gravar?.call(aparelho, numero);
    return GeradorDeIds(
      aparelho: aparelho,
      proximoNumero: numero,
      aoAvancar: (proximo) {
        memoria['proximo'] = proximo;
        gravar?.call(aparelho, proximo);
      },
    );
  }
}

String aparelhoAleatorio() {
  final aleatorio = Random.secure();
  final parte = aleatorio.nextInt(1 << 32).toRadixString(16).padLeft(8, '0');
  final outra = aleatorio.nextInt(1 << 32).toRadixString(16).padLeft(8, '0');
  return 'cel-$parte$outra';
}
