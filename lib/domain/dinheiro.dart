const menosConta = '\u2212';

int taxaSobreBruto(int brutoCentavos, int taxaBps) {
  if (brutoCentavos <= 0 || taxaBps <= 0) {
    return 0;
  }
  return (brutoCentavos * taxaBps + 5000) ~/ 10000;
}

int? centavosDeTexto(String bruto) {
  var texto = bruto.trim().replaceAll('R\$', '').replaceAll(' ', '');
  if (texto.isEmpty) {
    return 0;
  }
  if (texto.contains(',') && texto.contains('.')) {
    if (texto.lastIndexOf(',') > texto.lastIndexOf('.')) {
      texto = texto.replaceAll('.', '').replaceAll(',', '.');
    } else {
      texto = texto.replaceAll(',', '');
    }
  } else if (texto.contains(',')) {
    texto = texto.replaceAll(',', '.');
  }
  final partes = texto.split('.');
  if (partes.length > 2) {
    return null;
  }
  final reaisParte = partes[0].isEmpty ? '0' : partes[0];
  if (!RegExp(r'^\d+$').hasMatch(reaisParte)) {
    return null;
  }
  var fracao = partes.length == 2 ? partes[1] : '';
  if (fracao.isNotEmpty && !RegExp(r'^\d+$').hasMatch(fracao)) {
    return null;
  }
  var centavos = int.parse(reaisParte) * 100;
  if (fracao.isEmpty) {
    return centavos;
  }
  if (fracao.length == 1) {
    return centavos + int.parse(fracao) * 10;
  }
  centavos += int.parse(fracao.substring(0, 2));
  if (fracao.length > 2 && int.parse(fracao.substring(2, 3)) >= 5) {
    centavos += 1;
  }
  return centavos;
}

String reais(int centavos) {
  final negativo = centavos < 0;
  final valor = centavos.abs();
  final inteiro = valor ~/ 100;
  final frac = (valor % 100).toString().padLeft(2, '0');
  final digitos = inteiro.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digitos[i]);
  }
  final texto = 'R\$ $buffer,$frac';
  return negativo ? '-$texto' : texto;
}

String centavosParaCampo(int centavos) {
  final valor = centavos.abs();
  final inteiro = valor ~/ 100;
  final frac = (valor % 100).toString().padLeft(2, '0');
  return '$inteiro,$frac';
}

int bpsDeTexto(String texto) {
  var s = texto.trim().replaceAll('%', '').replaceAll(' ', '');
  if (s.isEmpty) {
    return 0;
  }
  s = s.replaceAll(',', '.');
  final partes = s.split('.');
  if (partes.length > 2) {
    return 0;
  }
  final inteiroTexto = partes[0].isEmpty ? '0' : partes[0];
  if (!RegExp(r'^\d+$').hasMatch(inteiroTexto)) {
    return 0;
  }
  final inteiro = int.parse(inteiroTexto);
  var fracao = partes.length == 2 ? partes[1] : '';
  if (fracao.isNotEmpty && !RegExp(r'^\d+$').hasMatch(fracao)) {
    return 0;
  }
  if (fracao.length > 2) {
    final extra = int.parse(fracao.substring(2, 3)) >= 5 ? 1 : 0;
    fracao = fracao.substring(0, 2);
    return inteiro * 100 + int.parse(fracao) + extra;
  }
  while (fracao.length < 2) {
    fracao = '${fracao}0';
  }
  return inteiro * 100 + int.parse(fracao);
}

String percentualDeBps(int bps) {
  final sinal = bps < 0 ? '-' : '';
  final valor = bps.abs();
  final inteiro = valor ~/ 100;
  final frac = valor % 100;
  if (frac == 0) {
    return '$sinal$inteiro%';
  }
  return '$sinal$inteiro,${frac.toString().padLeft(2, '0')}%';
}

String campoPercentual(int bps) {
  final valor = bps.abs();
  final inteiro = valor ~/ 100;
  final frac = valor % 100;
  if (frac == 0) {
    return '$inteiro';
  }
  final fracTexto = frac.toString().padLeft(2, '0').replaceFirst(RegExp(r'0$'), '');
  return '$inteiro,$fracTexto';
}

int parteDoLucro(int lucroCentavos, int percentual) {
  if (lucroCentavos <= 0 || percentual <= 0) {
    return 0;
  }
  return (lucroCentavos * percentual + 50) ~/ 100;
}
