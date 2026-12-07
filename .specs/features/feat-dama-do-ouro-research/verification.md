# Verification

Fase IMPLEMENT de `feat-dama-do-ouro-research`. Os comandos abaixo rodaram neste ambiente depois do código das fatias S1–S5, com o Flutter 3.50.2 e o Dart 3.14.2. O Context7 estourou a cota; as chamadas de Firestore, Auth, `url_launcher` e `shared_preferences` foram conferidas no código dos pacotes instalados (`cloud_firestore` 7.2.0, `firebase_auth` 7.1.0, `url_launcher` 6.3.3, `shared_preferences` 2.5.6).

## Resultado

Verde. `flutter analyze` saiu 0. `flutter test` saiu 0, 76 testes, sem asserção enfraquecida.

A revisão do PR pediu correção. O passe seguinte trata o id por aparelho, o snapshot incompleto, a recusa persistida, o `fromCache` com metadata, o centavo da repartição, a data impossível, o `onError` do listener e o TODO do applicationId. Os testes novos estão em `test/revisao_fix_test.dart`.

| Comando | Resultado |
| --- | --- |
| `flutter analyze` | passou, nenhum issue |
| `flutter test` | passou, 71 testes |
| `flutter test test/sale_screen_test.dart` | passou dentro da suíte (critérios 1, 4, 5, 6, 7, 19, 51) |
| `flutter test test/layout_test.dart` | passou (2, 3, 50) |
| `flutter test test/ledger_rules_test.dart` | passou (8–18, 20–24, 48, 49, 52, 65) |
| `flutter test test/period_test.dart` | passou (25–32, 54, 64) |
| `flutter test test/movement_test.dart` | passou (33–36, 62) |
| `flutter test test/cost_test.dart` | passou (37–39) |
| `flutter test test/sync_test.dart` | passou (40, 41, 53) |
| `flutter test test/correction_and_notice_test.dart` | passou (42, 43, 44, 45, 47, 55, 61, 63) |
| `flutter test test/no_seed_test.dart` | passou (46, 66) |
| `flutter test test/firestore_rules_text_test.dart` | passou (56, 60) |
| `flutter test test/access_test.dart` | passou (57, 58, 59) |

Os critérios 14 e 15 estão no teste `critérios 14, 15, 16, 48 e 49` e no teste de tela `critérios 14 e 15`.

## Regra do Firestore

`firestore.rules` não contém `if true` nem `request.time < timestamp.date`. O único `allow` é `allow read, write: if isContaUnica();`, e `isContaUnica` exige `request.auth != null` e `request.auth.uid` igual ao literal de `lib/auth/conta_unica.dart`. Esse literal está vazio de propósito: não casa com usuário nenhum até o humano colar o uid real nos dois arquivos.

## Pendente, só o humano

| Ponto | Onde ficou |
| --- | --- |
| Projeto Firebase e `google-services.json` | Não há arquivo inventado. Sem eles, `Firebase.initializeApp` falha e o `main` abre a tela que diz que o projeto ainda não está no build. Os testes usam `MemoriaLivro` e `MemoriaAuth`. |
| Uid da conta única | `lib/auth/conta_unica.dart` e o mesmo literal em `firestore.rules`. Vazio até o humano colar o uid do Firebase Auth. |
| Keystore de release | O `applicationId` estável é `app.damadoouro.dama_do_ouro` (AD-024). O release ainda assina com a chave de debug. A chave de distribuição não foi gerada aqui, para não gravar segredo no repositório. |
| APK | Este ambiente não tem Android SDK. `flutter build apk` não rodou. |

A revisão de um subagente fresco, a fase Review da `tlc-spec-lean`, não foi executada nesta fase. O pedido foi implementar e reportar ao Arquiteto.
