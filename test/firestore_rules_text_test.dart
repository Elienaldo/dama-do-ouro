import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('critério 56 e 60: a regra só libera o uid da conta única', () {
    final rules = File('firestore.rules').readAsStringSync();
    final conta = File('lib/auth/conta_unica.dart').readAsStringSync();
    final uid = RegExp(r"const String uidDaContaUnica = '(.*)';").firstMatch(conta)!.group(1)!;
    expect(rules.contains('if true'), isFalse);
    expect(rules.contains('request.time < timestamp.date'), isFalse);
    expect(rules.contains('request.auth != null'), isTrue);
    expect(rules.contains('request.auth.uid == "$uid"'), isTrue);
    final allows = RegExp(r'allow\s+[^;]+;').allMatches(rules).map((match) => match.group(0)!).toList();
    expect(allows, ['allow read, write: if isContaUnica();']);
  });

  test('o cliente usa cache ilimitado, set, e não transação nem get', () {
    final fonte = File('lib/store/firestore_livro.dart').readAsStringSync();
    expect(fonte.contains('persistenceEnabled: true'), isTrue);
    expect(fonte.contains('Settings.CACHE_SIZE_UNLIMITED'), isTrue);
    expect(fonte.contains('runTransaction'), isFalse);
    expect(fonte.contains('.get('), isFalse);
    expect(fonte.contains('.set('), isTrue);
    expect(fonte.contains('confirmarNoServidor'), isTrue);
    expect(fonte.contains("snapshots(includeMetadataChanges: true)"), isTrue);
    expect('onError'.allMatches(fonte).length, greaterThanOrEqualTo(4));
    final acesso = File('lib/auth/firebase_acesso.dart').readAsStringSync();
    expect(acesso.contains('signInWithEmailAndPassword'), isTrue);
    expect(acesso.contains('sendSignInLinkToEmail'), isFalse);
    expect(acesso.contains('signInWithEmailLink'), isFalse);
    final biblioteca = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((arquivo) => arquivo.path.endsWith('.dart'))
        .map((arquivo) => arquivo.readAsStringSync())
        .join('\n');
    expect(biblioteca.contains('firebase_app_distribution'), isFalse);
    expect(biblioteca.contains('AppDistribution'), isFalse);
    expect(biblioteca.contains('runTransaction'), isFalse);
  });
}
