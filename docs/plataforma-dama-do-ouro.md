# Plataforma do Dama do Ouro

O Dama do Ouro é um aplicativo Android feito em Flutter e Dart, distribuído como APK assinado. A decisão é manter o APK para registrar vendas e consultar o movimento nos aparelhos Android atuais. O aplicativo já grava lançamentos sem internet e os sincroniza depois, o que atende à rotina da feira. [Diagrama da decisão](plataforma-dama-do-ouro-visual.html)

## Termos

- **APK** é o pacote que o Android instala. Neste projeto, contém o aplicativo Flutter compilado. Evite chamar o link de download de “versão web”.
- **PWA** é um aplicativo web que abre por um endereço e pode ser instalado por navegadores compatíveis. Evite usar “instalável” como sinônimo de “funciona sem internet”. [Guia de instalação de PWAs](https://developer.mozilla.org/en-US/docs/Web/Progressive_web_apps/Guides/Making_PWAs_installable)

## Motivo da análise

O projeto tem um protótipo em HTML e distribui o app por um link que pode ser enviado pelo WhatsApp. A dúvida era se a pessoa usa um site instalado ou um aplicativo mobile e qual formato atende melhor ao trabalho na feira.

## Decisão

**Manter o APK para venda e consulta nos Androids atuais.** Essa foi a opção aceita na entrevista. A compra de outro aparelho, a consulta em um computador ou uma dificuldade recorrente com atualizações podem mudar a escolha.

| Alternativa | Experiência de uso | Adequação técnica | Risco | Custo recorrente |
| --- | --- | --- | --- | --- |
| **A. Manter o APK atual** | Favorável | Favorável | Favorável | Favorável |
| B. APK para vender e web para consultar | Favorável | Favorável | Intermediário | Intermediário |
| C. Vender também pelo navegador, inclusive sem rede | Favorável | Intermediária | Intermediário | Intermediário |
| D. Priorizar a instalação e a atualização por link no Android | Favorável | Intermediária | Intermediário | Intermediário |

A avaliação de experiência considera a pessoa atendida por cada opção. A avaliação de custo considera operação e manutenção após a entrega. O principal limite do APK é o alcance: ele atende os aparelhos Android.

- **Consulta pela web.** Faz sentido se alguém precisar acompanhar o movimento em um iPhone ou computador. Hoje essa necessidade não justifica manter uma segunda interface. A consulta exibiria apenas vendas já sincronizadas. Se houver um perfil de consulta, a permissão de leitura deverá ser aplicada no Firestore.
- **Caixa completo como PWA.** Permitiria vender em mais aparelhos e reaproveitar as regras escritas em Dart. Exigiria adaptar a verificação de rede, configurar o Firebase para web e garantir que as telas e os dados necessários continuem disponíveis depois de fechar e reabrir o navegador sem conexão. [Peculiaridades do Flutter Web](https://docs.flutter.dev/platform-integration/web/faq) · [Persistência offline do Firestore](https://firebase.google.com/docs/firestore/manage-data/enable-offline)
- **Instalação e atualização por link.** O APK já é distribuído por link. Na primeira instalação pode ser preciso autorizar a origem, e as atualizações exigem instalar a nova versão. Se esse passar a ser o único incômodo, vale avaliar o canal de distribuição antes de migrar o caixa. [Fluxo atual](../README.md)

## Escolhas operacionais

A venda e a consulta continuam no mesmo aplicativo. A entrevista tratou da escolha de plataforma e não definiu outras mudanças operacionais.

## Fatos verificados no projeto

- A integração contínua executa `flutter build apk --release`, confere a assinatura e publica o arquivo Android. O repositório contém o projeto `android/`; não há alvo `web/` ou `ios/` versionado. [Fluxo de distribuição](../.github/workflows/android-release.yml)
- O HTML em `.specs/` é a referência visual para as telas Flutter. Os lançamentos de produção passam pelo código Dart e pelo Firestore. [Guia do protótipo](../.specs/features/feat-dama-do-ouro-research/prototipo/design-system.md) · [Inicialização do aplicativo](../lib/main.dart)
- Ao salvar, o aplicativo grava uma cópia local do lançamento e envia o documento ao Firestore com o mesmo ID. A verificação atual de rede usa `InternetAddress.lookup`, de `dart:io`. [Gravação e sincronização](../lib/store/firestore_livro.dart) · [Verificação de rede](../lib/main.dart)

## Riscos e condições para reavaliar

Uma venda ainda pendente no APK só aparece em outro aparelho depois da sincronização. Se o navegador passar a ser usado como caixa, o teste decisivo será registrar uma venda em modo avião, fechar e reabrir o aplicativo ainda offline, reconectar e confirmar que o lançamento aparece uma única vez no outro aparelho. Esta análise verificou o código e a documentação. O teste de uma futura PWA dependerá de uma implementação web.

## Pendências

Nenhuma questão foi adiada e nenhuma discussão ficou em aberto na entrevista.
