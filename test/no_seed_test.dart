import 'dart:io';

import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';

void main() {
  test('critério 66: o app entregue não leva a semente de dezembro de 2026', () {
    final arquivos = Directory('lib').listSync(recursive: true).whereType<File>();
    for (final arquivo in arquivos) {
      if (!arquivo.path.endsWith('.dart')) {
        continue;
      }
      final texto = arquivo.readAsStringSync();
      expect(texto.contains('2026-12-04'), isFalse, reason: arquivo.path);
      expect(texto.contains('2026-12-06'), isFalse, reason: arquivo.path);
      expect(texto.contains('[[1, 2], [2, 1]'), isFalse, reason: arquivo.path);
      expect(texto.contains('baseSold'), isFalse, reason: arquivo.path);
    }
    final loja = MemoriaLivro();
    expect(loja.lancamentos, isEmpty);
  });

  testWidgets('critério 66: a venda nova não abre com bruto 80', (tester) async {
    await bomba(tester, store: MemoriaLivro(jaHouveDescarga: true));
    expect(tester.widget<TextField>(find.byKey(const Key('venda-unitario-0'))).controller!.text, isEmpty);
    expect(find.text('R\$ 80,00'), findsNothing);
  });

  testWidgets('critério 46: abrir o app não consulta o App Distribution', (tester) async {
    final loja = MemoriaLivro(jaHouveDescarga: true);
    loja.versao = null;
    await bomba(tester, store: loja);
    expect(find.text('Nova venda'), findsOneWidget);
    expect(find.text('Tem versão nova.'), findsNothing);
  });
}
