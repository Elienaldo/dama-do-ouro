import 'package:dama_do_ouro/auth/auth_session.dart';
import 'package:dama_do_ouro/domain/ledger_rules.dart';
import 'package:dama_do_ouro/store/memoria_livro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/bomba.dart';

void main() {
  testWidgets('critério 57: sem sessão e sem rede não abre a venda', (tester) async {
    await bomba(
      tester,
      store: MemoriaLivro(),
      auth: MemoriaAuth(sessao: false, rede: false),
    );
    expect(find.text(LedgerRules.fraseSemInternet), findsOneWidget);
    expect(find.text('Nova venda'), findsNothing);
  });

  testWidgets('critério 58: com rede, e-mail e senha, sem link, e a venda abre', (tester) async {
    final auth = MemoriaAuth(sessao: false, rede: true);
    await bomba(tester, store: MemoriaLivro(jaHouveDescarga: true), auth: auth);
    expect(find.byKey(const Key('acesso-email')), findsOneWidget);
    expect(find.byKey(const Key('acesso-senha')), findsOneWidget);
    expect(find.textContaining('link'), findsNothing);
    expect(auth.pedidosDeLink, 0);
    expect(find.text('Nova venda'), findsNothing);
    await tester.enterText(find.byKey(const Key('acesso-email')), 'lorena@dama.test');
    await tester.enterText(find.byKey(const Key('acesso-senha')), 'segredo');
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('Nova venda'), findsOneWidget);
    expect(auth.pedidosDeLink, 0);
  });

  testWidgets('critério 59: sessão existente abre a venda com ou sem rede', (tester) async {
    await bomba(
      tester,
      store: MemoriaLivro(jaHouveDescarga: true),
      auth: MemoriaAuth(sessao: true, rede: false),
    );
    expect(find.text('Nova venda'), findsOneWidget);
    expect(find.byKey(const Key('acesso-email')), findsNothing);

    await bomba(
      tester,
      store: MemoriaLivro(jaHouveDescarga: true),
      auth: MemoriaAuth(sessao: true, rede: true),
    );
    expect(find.text('Nova venda'), findsOneWidget);
    expect(find.byKey(const Key('acesso-email')), findsNothing);
  });
}
