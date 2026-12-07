# Dama do Ouro

**Approved**: 2026-12-06 19:59 (America/Bahia) - user: "Após a finalização da fase de plan, pode mandar para a fase de implement"
**Settled mid-build:** 2026-12-06 22:58 - user: "F5, o centavo que sobra no arredondamento fica na fatia Tirar. F6, uma data impossível é recusada com a frase \"Data inválida.\" em compra, custo e correção."
**Review:** sent at 02998ab - GitHub review REQUEST_CHANGES
**Fix pass:** done
**Break the plan:** round 1 - critical: 3 - a regra modelo de 30 dias e a recusa do servidor entram no Q7 e nas criteria 53 e 56, com cópia local que não some; o cache vazio deixa de se chamar Estoque zerado (criterion 51, Q10); o salvar não espera o Task do servidor e o segundo toque não cria outro id (criterion 52). High: Período sem `config/reparticao` em cache não quebra (criterion 54); a correção da venda pode mudar a data civil (criterion 55).

## Decisões na revisão

- F5: o centavo que sobra no arredondamento fica na fatia Tirar.
- F6: uma data impossível é recusada com a frase "Data inválida." em compra, custo e correção.

## Problem

Hoje a conta da feira não fecha no celular na hora do atendimento. A Lorena vende bijuteria sem loja, em feira e avulsa, com peças que entram às centenas e saem no mesmo dia. O valor, a taxa da maquininha, o desconto e a compra do lote mudam o que ela pode tirar, e cadastrar peça por peça não cabe no tempo dela. Quem paga essa conta é ela, e o Elienaldo, quando os dois lançam ao mesmo tempo e o sinal da feira cai.

A síntese de 2026-12-06 é a evidência: a venda guarda valor, quantidades em dourado e prateado, forma e desconto; o lucro do período tira taxa, desconto, custos e compras; o saldo é comprado menos vendido e começa em zero.

Quando isto chega na mão dela, a primeira vez com internet pede um acesso único. Depois disso, os dois celulares abrem direto numa venda nova, com ou sem internet, e a quinzena mostra o líquido, a compra separada da despesa, e quanto investir, reservar e tirar.

## Must never

| Must never | Mechanism | Criterion |
| --- | --- | --- |
| Vender um acabamento acima do estoque daquele acabamento, ou travar a venda inteira por causa de um item | `LedgerRules` recusa quantidade acima do saldo, o + para, o aviso sai, os outros acabamentos seguem | 9, 10, 11 |
| Uma venda salva uma vez virar dois documentos quando o sinal volta | o id nasce uma vez por atendimento, Salvar desliga no primeiro toque, e o segundo toque não grava outro id (AD-013) | 52 |
| Cobrar a taxa sobre o valor já com desconto | `LedgerRules` aplica a taxa ao bruto e guarda `taxaCentavos` na venda (AD-010) | 15 |
| Gravar venda com líquido negativo, sem peça ou com bruto zero | `LedgerRules` recusa e a tela permanece | 17 |
| Usar transação do Firestore no salvar da feira | um `set` do documento inteiro; a documentação de transações diz que a transação falha offline (AD-013) | 21 |
| Os dois celulares calcularem centavos diferentes para a mesma conta | centavos inteiros e half up (AD-010) | 16 |
| Repartir investir, reservar ou tirar quando o lucro é zero ou negativo | `LedgerRules` devolve os três em zero e a tela mostra o aviso | 29 |
| Perder a venda se o app morre antes do sinal voltar, ou se o servidor recusa a escrita depois do aviso | a cópia fica no celular até a usuária ver o aviso de recusa; a próxima venda abre com o snapshot local, sem esperar o Task do servidor (AD-012, AD-013) | 52, 53 |
| Publicar a regra aberta de 30 dias ou `allow read, write: if true` | `firestore.rules` só libera leitura e escrita quando `request.auth.uid` é o da conta única (AD-020), e o arquivo não contém esses dois textos | 56, 60 |
| Chamar de Estoque zerado um celular que ainda não baixou o livro | essa frase só sai depois de um snapshot do servidor; antes, a tela diz que ainda não houve descarga | 51 |
| Fundir duas edições offline do mesmo lançamento num terceiro valor | `set` do documento inteiro; a última escrita do documento prevalece; não há tela para escolher versão | 41 |
| Apagar ou corrigir e deixar o saldo antigo | o saldo é a soma do livro, não um contador guardado | 42 |
| Mostrar aviso de versão sem internet, travar a venda ou pedir conta Google | o aviso só aparece com snapshot `fromCache` false e some com Agora não; a abertura não chama o App Distribution | 43, 44, 46 |
| Oferecer crédito acima de 4x | o controle lista só as sete formas e `LedgerRules` recusa outra | 13 |

## External behavior

| Behavior relied on | Verified by | Evidence |
| --- | --- | --- |
| No Android a persistência offline do Firestore vem ligada. Dá para ler, ouvir, consultar e gravar no cache. Ao voltar o sinal, as mudanças locais sobem. Várias mudanças no mesmo documento ficam com a última escrita. | doc | https://firebase.google.com/docs/firestore/manage-data/enable-offline atualizada em 2026-12-03. Frase: "For multiple changes to the same document, it's last write wins." Context7 estourou a cota nesta sessão; a fonte é a página do fornecedor. |
| Consulta de coleção sem documento em cache, offline, devolve vazio. `get` de um documento que não está no cache devolve erro. `fromCache` true pode estar velho ou incompleto; false está igual ao servidor. | doc | A mesma página, seções "Get offline data" e "Listen to offline data", lidas em 2026-12-06. |
| Passado o teto do cache, o SDK limpa documentos antigos não usados. `CACHE_SIZE_UNLIMITED` desliga essa limpeza. O padrão citado é 100 MB. | doc | A mesma página, "Configure cache size", com o exemplo Dart `cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED`, lida em 2026-12-06. |
| Transação falha com o cliente offline. Escrita em lote roda offline. | doc | https://firebase.google.com/docs/firestore/manage-data/transactions lida em 2026-12-06. Frases: "Transactions will fail when the client is offline." e "Batched writes execute even when the user's device is offline." |
| Regra `allow read, write: if true` deixa qualquer pessoa reescrever o banco. A página marca essa regra como NEVER em produção. Regra por usuário exige `request.auth != null`. | doc | https://firebase.google.com/docs/firestore/security/get-started atualizada em 2026-12-03. |
| App Check com Play Integrity atende app distribuído fora da Play Store se o Play Console ligar o projeto e a política for PLAY_RECOGNIZED não exigido, LICENSED não exigido e integridade de dispositivo. | doc | https://firebase.google.com/docs/app-check/android/play-integrity-provider atualizada em 2026-12-03. O passo 2 exige o Play Console. |
| O App Distribution manda e-mail ao convidar a testadora e avisa quando sobe uma build nova. A distribuição em si não exige SDK no app. | doc | https://firebase.google.com/docs/app-distribution atualizada em 2026-12-03. "Testers will receive an email" e "no SDK to install". O SDK de alerta dentro do app não foi lido: a URL tentada devolveu 404. |
| O modelo `firestore.rules` do firebase-tools libera leitura e escrita a quem tem a referência do banco por 30 dias e, depois dessa data, nega todo pedido do cliente. | doc | https://raw.githubusercontent.com/firebase/firebase-tools/master/templates/init/firestore/firestore.rules lido em 2026-12-06. O comentário do arquivo diz que a regra expira em 30 dias e que, aí, todo pedido do cliente é negado. |
| O listener local recebe a escrita enquanto o aparelho está offline. | doc | A página de offline, atualizada em 2026-12-03: "your listeners will receive listen events when the locally cached data changes." |
| O acesso único é e-mail e senha, sem link no e-mail. Na abertura seguinte, getCurrentUser devolve esse usuário. Se a conta foi apagada em outro lugar, getCurrentUser pode vir preenchido e a chamada seguinte ao banco falha. | doc | https://firebase.google.com/docs/auth/android/start mostra createUserWithEmailAndPassword e signInWithEmailAndPassword. https://firebase.google.com/docs/auth/android/manage-users atualizada em 2026-12-03: getCurrentUser devolve null quando ninguém entrou, e o token local pode ficar inválido se o usuário for apagado. |
| A regra do Firestore é avaliada no servidor em todo pedido do cliente. O exemplo com usuário exige request.auth != null. Sem isso, o pedido falha. | doc | https://firebase.google.com/docs/firestore/security/get-started atualizada em 2026-12-03, exemplo "Auth required". O plano restringe ao uid da conta única (AD-020). |

## Shape

O app reusa o protótipo `prototipo/index.html` como desenho das cinco telas, em vez de inventar outra hierarquia. A conta que muda o que a usuária vê, estoque, taxa, desconto, líquido, quinzena e repartição, roda em `LedgerRules`, biblioteca Dart pura que `flutter test` alcança sem Firebase. O comando `flutter test` não foi reconsultado no Context7: a cota estourou.

1. primeira vez com internet, sem sessão -> `AccessScreen` (new) - um e-mail e uma senha, sessão em `AuthSession` (door 7), e só então abre `SaleScreen` (new)
2. abre sem rede, já com sessão -> `SaleScreen` (new) - pinta a venda em branco a partir de `LedgerStore` (door 1), sem esperar o servidor
3. salvar a compra -> `LedgerRules` (new) - um valor por categoria e quantidade por acabamento, grava o documento em `LedgerStore` (door 1)
4. salvar a venda -> `LedgerRules` (new) - limita cada acabamento ao saldo e calcula a taxa sobre o bruto
5. out: a próxima venda em branco, e `PeriodScreen` (new) lê `LedgerStore` (door 1) no intervalo

```mermaid
sequenceDiagram
    participant AccessScreen
    participant AuthSession
    participant SaleScreen
    participant LedgerRules
    participant LedgerStore
    participant PeriodScreen
    AccessScreen->>AuthSession: 1. e-mail e senha, uma vez
    AuthSession-->>SaleScreen: 1. sessão pronta
    SaleScreen->>LedgerStore: 2. abre sem rede
    LedgerStore-->>SaleScreen: 2. livro local
    SaleScreen->>LedgerRules: 3. salvar compra
    LedgerRules->>LedgerStore: 3. documento da compra
    SaleScreen->>LedgerRules: 4. salvar venda
    LedgerRules->>LedgerStore: 4. documento da venda
    SaleScreen-->>SaleScreen: 5. próxima venda em branco
    PeriodScreen->>LedgerStore: 5. lê o intervalo
```

**Changes underneath**

| Front | What changes |
| --- | --- |
| domain | none - o repositório ainda não tem termo de domínio em código |
| stored data | nothing to migrate - não há base |
| readers | none - não há leitor de lançamento |
| shared code | none - nothing existing changes. grep em 2026-12-06 não achou arquivo .dart nem chamada de app |

```mermaid
erDiagram
    Categoria ||--o{ Item : "classifica"
    Lancamento ||--o{ Item : "registra"
    TipoDespesa ||--o| Lancamento : "classifica o custo"
    Reparticao ||--|| Livro : "uma para o livro"
    Livro ||--o{ Lancamento : "guarda"
    Livro ||--o{ Categoria : "guarda"
    Livro ||--o{ TipoDespesa : "guarda"
```

New: `Lancamento`, `Item`, `Categoria`, `TipoDespesa`, `Reparticao` e `Livro`. One-way constraints: id do lançamento único no celular (door 1), dinheiro em centavos e taxa em pontos-base (door 2), data civil (door 3).

```mermaid
stateDiagram-v2
    [*] --> NoCelular
    NoCelular --> NoServidor : o sinal volta e a última escrita do documento sobe
    NoServidor --> NoCelular : correção feita offline
    NoCelular --> Apagado : apagar neste celular
    NoServidor --> Apagado : este celular ou o outro apaga, e o sinal volta
```

## Surface

None - nothing consumed outside. Os dois celulares são o mesmo app. Não há rota HTTP nova.

## Landing

| One-way door | Literal shape | Alternative rejected |
| --- | --- | --- |
| Livro no Firestore, um documento por lançamento, com cópia que o listener não apaga | Coleção `lancamentos`. O id nasce uma vez por atendimento, no primeiro toque, e Salvar desliga. O `set` manda o documento inteiro e a tela não espera o Task do servidor: a próxima venda abre quando o snapshot local contém o id. A cópia permanece no celular se o listener deixar de mostrar o documento. `tipo` é `venda`, `compra` ou `custo`. Venda guarda `data`, `brutoCentavos`, `descontoCentavos`, `taxaBps`, `taxaCentavos`, `liquidoCentavos`, `forma` e itens. Compra guarda `data` e, por categoria, um `valorCentavos` e duas quantidades. Custo guarda `data`, `tipoDespesaId`, `valorCentavos` e nenhum item. A correção de uma venda pode gravar outra `data`. | Um contador de estoque mutável por categoria: a última escrita do mesmo documento, descrita na documentação, perderia a quantidade do outro celular. Esperar o Task do `set` também não serve: a próxima venda não abriria sem sinal. |
| Dinheiro em centavos e taxa em pontos-base na própria venda | Inteiros. 3,36% = 336. Centavo half up: `floor(brutoCentavos * taxaBps / 10000 + 1/2)` para valor positivo. A venda guarda a taxa aplicada, não a tabela vigente. | Número de ponto flutuante, como o `Math.round(gross * fee) / 100` do protótipo: os dois celulares podem divergir no centavo. |
| Data civil do aparelho | Campo `data` com `YYYY-MM-DD` do calendário local. A venda nasce com o dia do salvamento. Compra e custo nascem com o dia local e têm campo de data. | `Timestamp` UTC: 23:30 em Brasília cairia no dia seguinte e na quinzena errada. |
| Cache local sem descarte | `Settings(persistenceEnabled: true, cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED)` no cliente Android, como o exemplo Dart da documentação de 2026-12-03. | Teto padrão de 100 MB: a mesma página diz que a limpeza remove documentos antigos, e o saldo é a soma do livro. |
| Listas com id estável | Categorias `brincos`, `braceletes`, `correntes`, `aneis`. Acabamentos `dourado` e `prateado`. Tipos `frete`, `material`, `taxa-feira`, `embalagem`, `transporte`, `alimentacao`. A repartição é um documento `config/reparticao` com três inteiros. | Enum só no código: renomear a lista, que a síntese deixa editável, reescreveria cada lançamento. |
| Mesma chave do APK | Um keystore e um `applicationId` para toda build enviada ao App Distribution. | Chave nova a cada build: o Android não atualiza o ícone que já está na tela inicial. |
| Acesso único (door 7) | Uma conta Firebase Auth, e-mail e senha, sem link. Os dois celulares entram nela na primeira vez com internet. A sessão fica no aparelho. A regra é `allow read, write: if request.auth.uid == uidDaConta`. A url de instalar mora no mesmo livro. | `allow read, write: if true` e o modelo de 30 dias do firebase-tools: qualquer pessoa com a referência do APK reescreve o livro e a url. Auth anônimo por celular também não serve: cada aparelho seria outro uid e a regra fechada não compartilharia o livro. |

- Nothing else in this change is hard to reverse.

## Criteria

### S1: Compra e venda no celular sem rede (P1)

Uma compra sobe o estoque, uma venda tira, a conta da taxa aparece, e a próxima venda abre em branco.

**Acceptance Criteria**

1. WHEN a usuária abre o app sem rede, já recebeu um snapshot do servidor com a coleção vazia, e o livro local está vazio THEN the system SHALL mostrar Nova venda, fundo #F6F1E7, desconto 0, forma Crédito à vista, taxa 3,36, as quatro categorias com Dourado e Prateado em 0, e o texto Estoque zerado em cada acabamento.
2. WHEN a largura é 390 px THEN the system SHALL mostrar as abas Venda, Período, Saída, Compra e Custo na barra inferior, em uma coluna, com a aba ativa em fundo #f6eff4 e risco superior de 3 px em #502a41.
3. WHEN a largura é 1080 px THEN the system SHALL mostrar as mesmas abas na barra superior, em duas colunas, com a aba ativa em risco inferior de 3 px em #502a41.
4. The system SHALL pintar o fundo da tela #F6F1E7, o texto #2c252a, a ação #502a41, o foco e o ouro #ad8745, o fio #e6dfe0, o cabeçalho #30212e, o corpo em 16 px system-ui com entrelinha 1,5, e os títulos em Georgia.
5. WHEN a tela abre THEN the system SHALL mostrar a marca dama-do-ouro.png a 50 por 35 px com object-fit contain, o cabeçalho a 61 px de altura em largura até 740 px e a 69 px acima de 740 px, e a data civil local no formato do protótipo, como 20 dez 2026.
6. WHEN a usuária toca Venda, Período, Saída, Compra ou Custo THEN the system SHALL mostrar, nesta ordem, os títulos Nova venda, Período, Saída por categoria, Compra do lote e Novo custo.
7. WHEN Nova venda está aberta THEN the system SHALL mostrar os textos Nova venda, Resumo do dia, Valor da venda, Peças da venda, Fechamento, Valor desta cliente (R$), Pagamento, Desconto do dia (%), Taxa aplicada (%), Taxa sobre o valor cheio. Confira a taxa da maquininha para este pagamento., Salvar e abrir a próxima, Bruto, Desconto, Taxa, Você recebe, Dourado, Prateado, Brincos, Braceletes, Correntes e Anéis.
8. WHEN a usuária toca + ou − num acabamento com estoque THEN the system SHALL mudar a quantidade em 1, sem passar de 0 nem do estoque, e SHALL deixar os outros acabamentos como estavam.
9. WHEN o estoque do acabamento é 0 e ela toca + THEN the system SHALL manter 0, desligar o +, e mostrar Estoque zerado.
10. WHEN o estoque do acabamento é 1, a quantidade está em 1 e ela toca + THEN the system SHALL manter 1 e mostrar Só tem 1 em estoque. Dá para vender até 1.
11. WHEN um acabamento está no teto THEN the system SHALL continuar aceitando + nos outros acabamentos da mesma venda.
12. WHEN ela digita 90,00 em Valor desta cliente (R$) THEN the system SHALL mostrar R$ 90,00 em Valor da venda e SHALL NOT mostrar setas de mais e menos nesse campo. 90 e 90.00 são os mesmos 9000 centavos.
13. WHEN ela escolhe a forma THEN the system SHALL preencher a taxa com Dinheiro 0%, Pix 0,49%, Débito 1,43%, Crédito à vista 3,36%, Crédito 2x 7,38%, Crédito 3x 8,97% ou Crédito 4x 9,63%, e SHALL NOT oferecer outra forma. IF a forma não é uma dessas sete THEN the system SHALL recusar o salvamento.
14. WHEN o bruto é R$ 100,00, o desconto é R$ 0,00 e a forma é Crédito à vista THEN the system SHALL mostrar Taxa − R$ 3,36 e Você recebe R$ 96,64.
15. WHEN o bruto é R$ 100,00, o desconto é R$ 10,00 e a forma é Crédito à vista THEN the system SHALL mostrar Taxa − R$ 3,36 e Você recebe R$ 86,64.
16. WHEN o bruto é R$ 10,00, o desconto é R$ 0,00 e a forma é Pix THEN the system SHALL mostrar Taxa − R$ 0,05.
17. IF não há peça, ou o bruto é 0, ou o líquido é negativo THEN the system SHALL NOT gravar e SHALL mostrar Confira as peças, o valor e os descontos.
18. WHEN ela salva uma venda válida THEN the system SHALL abrir outra venda com quantidades 0, desconto 0, Crédito à vista, taxa 3,36 e SHALL mostrar Venda salva. Próxima venda aberta.
19. WHEN ela toca Resumo do dia depois de uma venda de 2 peças e líquido R$ 96,64 THEN the system SHALL mostrar Vendas registradas 1, Peças vendidas 2 e Vendas líquidas R$ 96,64. O título do diálogo é Resumo do dia. Fechar, com aria-label Fechar, fecha o diálogo e deixa a venda na tela.
20. WHEN a mesma venda é enviada de novo com o mesmo id THEN the system SHALL deixar um documento. WHILE o aparelho está sem rede e o snapshot local já contém a venda, the system SHALL incluir essa venda no Resumo do dia desse aparelho.
21. WHEN ela salva THEN the system SHALL NOT chamar transação do Firestore nesse caminho.
22. WHEN ela salva uma compra de Brincos com 12 dourados, 8 prateados e R$ 400,00 THEN the system SHALL somar essas quantidades ao saldo e SHALL guardar um valor só para Brincos, sem valor de dourado nem de prateado.
23. IF uma categoria da compra tem quantidade e valor 0, ou valor e quantidade 0 THEN the system SHALL NOT gravar e SHALL mostrar Preencha peças e valor em cada categoria comprada.
24. WHEN a venda tira 1 brinco dourado de um saldo 1 dourado e 3 prateados THEN the system SHALL mostrar 3 restantes após a venda sob Brincos e 0 rest. no Dourado.

### S2: Período, lucro e repartição (P1)

A quinzena, o mês e um intervalo livre mostram vendas líquidas, despesas, compras e o que fazer com o lucro.

**Acceptance Criteria**

25. WHEN o dia local é 2026-12-20 e ela toca 1ª quinzena, 2ª quinzena ou Mês inteiro THEN the system SHALL usar 2026-12-01 a 2026-12-15, 2026-12-16 a 2026-12-31, ou 2026-12-01 a 2026-12-31.
26. WHEN o dia local é 2026-02-10 e ela toca 2ª quinzena THEN the system SHALL usar 2026-02-16 a 2026-02-28.
27. IF a data De é posterior à data Até THEN the system SHALL mostrar Confira a ordem das datas. e SHALL NOT trocar o intervalo.
28. WHEN o intervalo contém uma venda líquida de R$ 3.000,00, um custo de R$ 400,00 e uma compra de R$ 1.600,00, e deixa de fora uma venda do dia anterior ao De THEN the system SHALL mostrar Vendas líquidas R$ 3.000,00, Despesas − R$ 400,00, Compras de lotes − R$ 1.600,00 e Lucro R$ 1.000,00. Uma venda na data De e outra na data Até entram.
29. WHEN o lucro do intervalo é negativo ou zero THEN the system SHALL mostrar Investir, Reservar e Retirar em R$ 0,00 e o texto Sem lucro disponível para distribuir.
30. WHEN ela grava a repartição 50, 30 e 20 e o lucro é R$ 100,00 THEN the system SHALL mostrar Investir R$ 50,00, Reservar R$ 30,00 e Retirar R$ 20,00.
31. IF os três percentuais não somam 100 THEN the system SHALL NOT substituir os percentuais gravados e SHALL mostrar Os três percentuais precisam somar 100.
32. WHEN não há lançamento no intervalo THEN the system SHALL mostrar os quatro totais em R$ 0,00 e o aviso de lucro indisponível.

### S3: Saída por categoria (P1)

O período mostra o que saiu, o que entrou, o valor do tipo e os dois saldos.

**Acceptance Criteria**

33. WHEN ela abre Saída THEN the system SHALL abrir o detalhe de Brincos e deixar Braceletes, Correntes e Anéis fechados, com as colunas Dour., Prat. e Total e as linhas Vendas, Compras, Saldo final e Saldo hoje.
34. WHEN até a data final houve 12 compras e 10 vendas de brinco dourado, e até hoje houve mais 1 venda THEN the system SHALL mostrar Saldo final 2 e Saldo hoje 1 nesse acabamento, com o total do tipo acima da quebra.
35. WHEN no intervalo um tipo comprou 10 e vendeu 1 THEN the system SHALL mostrar Pouca saída no intervalo. WHEN comprou 10 e vendeu 2 THEN the system SHALL NOT mostrar esse aviso.
36. WHEN a compra do tipo no intervalo é R$ 400,00 THEN the system SHALL mostrar Valor das compras R$ 400,00 uma vez, e SHALL NOT repetir esse valor em Dourado nem em Prateado. The system SHALL NOT mostrar quanto dinheiro a categoria rendeu.

### S4: Custo do dia (P1)

O custo entra inteiro na data, com a lista inicial, sem ligação com Uber ou 99.

**Acceptance Criteria**

37. WHEN ela abre Novo custo THEN the system SHALL oferecer, nesta ordem, Frete, Material, Taxa de feira, Embalagem, Transporte e Alimentação, e SHALL NOT abrir o Uber nem o 99.
38. WHEN ela lança R$ 180,00 em 2026-12-20 THEN the system SHALL somar R$ 180,00 na 2ª quinzena de dezembro de 2026 e SHALL NOT somar esse valor na 1ª quinzena. O texto O valor integral entra na quinzena desta data. permanece na tela.
39. WHEN ela abre Novo custo pela primeira vez no dia THEN the system SHALL mostrar o tipo sem seleção, a data civil de hoje e o valor por último. IF ela salva sem tipo ou com valor 0 THEN the system SHALL NOT gravar e SHALL mostrar Informe o valor da despesa.

### S5: Dois celulares, correção e aviso de versão (P1)

O que cada um lançou se encontra quando o sinal volta. Corrigir e apagar refazem o saldo. O aviso de versão não atravessa a venda.

**Acceptance Criteria**

40. WHEN cada celular, sem rede, grava uma venda diferente e os dois voltam a ter sinal THEN the system SHALL mostrar as duas vendas no período, uma vez cada.
41. WHEN os dois celulares, sem rede, gravam o mesmo lançamento com valores diferentes e depois sincronizam THEN the system SHALL ficar com o documento inteiro da escrita que o servidor aplicou por último e SHALL NOT pedir para escolher uma versão.
42. WHEN ela confirma apagar uma venda de 2 brincos dourados THEN the system SHALL remover o lançamento, devolver 2 ao saldo e SHALL NOT guardar quem apagou nem o conteúdo anterior.
43. WHILE o aparelho está sem rede THEN the system SHALL NOT mostrar aviso de versão.
44. WHEN o snapshot do servidor, com fromCache false, traz versionCode maior que o do app THEN the system SHALL mostrar Tem versão nova., Instalar e Agora não, sem cobrir Salvar e abrir a próxima e sem pedir conta Google. WHEN ela toca Agora não THEN the system SHALL esconder o aviso dessa versionCode e a venda continua salvando.
45. WHEN ela toca Instalar THEN the system SHALL abrir a url dessa versão.
46. WHEN ela abre o app e o link de uma versão antiga já expirou THEN the system SHALL mostrar Nova venda e SHALL NOT consultar o App Distribution na abertura.
47. WHEN ela pede para apagar um lançamento THEN the system SHALL mostrar Apagar este lançamento? Não tem como desfazer. com Apagar e Cancelar. Cancelar deixa o lançamento.
48. WHEN o bruto é R$ 80,00 e ela informa desconto fixo de R$ 10,00 no Crédito à vista THEN the system SHALL mostrar Desconto − R$ 10,00, Taxa − R$ 2,69 e Você recebe R$ 67,31. 10% de R$ 80,00 seria R$ 8,00, e não é este caso.
49. WHEN ela muda Taxa aplicada (%) de 3,36 para 0 num bruto de R$ 100,00 sem desconto THEN the system SHALL mostrar Você recebe R$ 100,00.
50. WHEN a lista de lançamentos passa da altura da tela em 390 px THEN the system SHALL rolar a página, manter a barra inferior fixa, e pintar o botão + desligado em #c9c3c5. O foco visível usa contorno de 3 px em #ad8745.
51. WHEN o celular ainda não recebeu um snapshot com fromCache false da coleção lancamentos THEN the system SHALL mostrar Sem descarga ainda. O número pode não ser o da mesa. Não lance de novo uma compra que já está no outro celular. e SHALL NOT mostrar Estoque zerado por causa dessa coleção vazia. O + do acabamento com quantidade local 0 permanece desligado. Salvar compra continua disponível.
52. WHEN ela toca Salvar e abrir a próxima THEN the system SHALL desligar o botão, usar um único id para esse atendimento e abrir a próxima venda quando o snapshot local contiver esse id, sem esperar a confirmação do servidor. O segundo toque SHALL NOT criar outro id.
53. WHEN o servidor recusa uma escrita que já entrou no snapshot local THEN the system SHALL manter a cópia neste celular e mostrar Esta venda não ficou no servidor.
54. WHEN a repartição ainda não foi gravada neste celular THEN the system SHALL mostrar Defina investir, reservar e tirar. e SHALL NOT derrubar a tela Período. A tela lê o valor local e SHALL NOT fazer get de um documento que não está no cache.
55. WHEN ela corrige a data de uma venda de 2026-12-16 para 2026-12-15 THEN the system SHALL contar essa venda na 1ª quinzena de dezembro de 2026 e SHALL NOT contá-la na 2ª.
56. The system SHALL NOT ship a file `firestore.rules` whose text contains `if true` or `request.time < timestamp.date`.
57. WHEN o celular não tem sessão e não tem rede THEN the system SHALL mostrar Precisa de internet nesta primeira vez. e SHALL NOT abrir Nova venda.
58. WHEN o celular tem rede e não tem sessão THEN the system SHALL mostrar um e-mail e uma senha, sem link no e-mail. WHEN o acesso dá certo THEN the system SHALL abrir Nova venda.
59. WHEN a sessão já existe THEN the system SHALL abrir Nova venda, com ou sem rede, e SHALL NOT pedir o acesso de novo.
60. The system SHALL allow a client read or write only when `request.auth.uid` equals the single account uid.
61. WHEN a gravação local falha THEN the system SHALL manter o formulário e mostrar Não foi possível salvar neste celular.
62. WHEN ela abre Editar lista na Saída THEN the system SHALL deixar renomear e acrescentar categoria. WHEN ela abre Editar lista no Custo THEN the system SHALL deixar renomear e acrescentar tipo. IF a categoria ou o tipo já tem lançamento THEN the system SHALL NOT oferecer apagar.
63. WHEN ela abre Resumo do dia ou Período THEN the system SHALL listar os lançamentos daquele dia ou daquele intervalo, e cada um oferece Corrigir e Apagar.
64. WHEN a repartição nunca foi gravada THEN the system SHALL mostrar três campos vazios, Investir, Reservar e Retirar, e SHALL NOT mostrar 50, 30 nem 20.
65. WHEN o bruto é R$ 100,00 e ela informa 10% THEN the system SHALL mostrar o desconto como R$ 10,00. WHEN ela informa R$ 10,00 nesse bruto THEN the system SHALL mostrar o desconto como 10%. Os dois modos ficam visíveis no fechamento.
66. The system SHALL NOT include the prototype seed of December 2026: bruto 80, as quantidades iniciais do app.js, nem lançamentos em 2026-12-04 ou 2026-12-06.

## Out of scope

| Excluded | Why |
| --- | --- |
| Modelo da peça | A síntese deixa o modelo fora. Dourado e prateado não são modelo. |
| Peças que já estavam na mala | O saldo começa em zero. Não há carga. |
| iPhone, conta Apple e loja paga | A primeira entrega é o APK Android. O Dart da conta não usa API só de Android. |
| Login por link de e-mail, e senha ou PIN em toda abertura da venda | O acesso é único, na primeira vez com internet (AD-020). A venda seguinte abre sem pedir de novo. |
| Histórico de quem alterou ou apagou | A correção é lançar de novo ou editar o documento. Não há trilha. |
| Importar caderno ou planilha | Começa no dia em que ela usa. |
| Usuária que só consulta | Lorena e Elienaldo lançam, corrigem e apagam. |
| Aviso de versão que trava, pede conta Google ou aparece offline | A síntese. |
| Crédito acima de 4x e troca da tabela global | A matriz deixa isso aberto. A taxa da venda fica no documento. |
| Ligação com Uber ou 99 | Transporte é só o tipo de custo. |
| Detectar a mesma cliente lançada nos dois celulares | O combinado é entre eles. O app soma os dois lançamentos. |
| Dividir custo fixo entre as quinzenas | O valor cai no dia do lançamento. |
| Margem ou preço por peça | A saída não mostra o dinheiro da categoria. |
| Dados de demonstração de dezembro de 2026 dentro do app entregue | O humano fechou em 2026-12-06: o app entregue não leva dados de exemplo. |

## Assumptions

| Assumption | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Fundo da tela | #F6F1E7 | O protótipo usa --paper e o pedido desta fase repete a cor | y |
| Qual protótipo vale | prototipo/index.html com design-system.md e style.css | O pedido nomeia o arquivo e tira os cenários | y |
| Plataforma | Flutter, Android primeiro, Firestore offline. Depois da sessão, a abertura não pede login | Pedido desta fase e ajustes 01. AD-020 cobre a primeira vez | y |
| Desconto da venda nova | 0, sem herdar a venda anterior | Ajustes 01, contra o app.js que guarda a variável | y |
| Forma da venda nova | Crédito à vista e 3,36%, também depois de salvar | Ajustes 02, contra o app.js que não restaura a forma | y |
| Taxa ao trocar a forma | A tabela da Mastercard no mesmo dia, campo ainda editável | Ajustes 02 dão a tabela; o protótipo desenha o campo | y |
| Teto do estoque | Para no saldo e usa as duas frases do ajuste | Ajustes 01; o protótipo só desliga o + | y |
| Campo do valor | Livre, 90,00, sem setas | Ajustes 01; o protótipo é input number | y |
| Saldo inicial | Zero, comprado menos vendido | Síntese; o protótipo semeia números | y |
| Desconto também em reais | Percentual ou valor fixo, com conversão, no fechamento | O humano: "Desconto: percentual ou valor fixo, com conversão." O protótipo só desenha % | y |
| Onde corrigir e apagar | Lista no Resumo do dia e no Período, com confirmação | O humano: "Corrigir e apagar: no Resumo do dia e no Período, com confirmação." | y |
| Percentuais | Três campos vazios, soma 100 | O humano: "Investir, reservar e tirar: três campos vazios, soma 100." | y |
| Editar categorias e tipos | Editáveis na Saída e no Custo; não apaga o que já tem lançamento | O humano: "Categorias e tipos editáveis na Saída e no Custo, sem apagar o que já tem lançamento." | y |
| Ordem do custo | Tipo, depois data, valor por último, nenhum tipo pré-selecionado | O humano: "Custo na ordem tipo, data e valor, sem tipo pré-selecionado." | y |
| Dados de exemplo no app entregue | Não leva o dezembro do protótipo | O humano: "App entregue sem dados de exemplo." | y |
| Acesso ao Firestore | Acesso único na primeira vez com internet. Nunca regra aberta | O humano: "Acesso ao Firestore: acesso único na primeira vez com internet. Nunca regra aberta." | y |
| Frase do aviso de versão | Tem versão nova., Instalar, Agora não | O humano aceitou as frases recomendadas | y |
| Toast quando o celular não grava | Não foi possível salvar neste celular. | O humano aceitou as frases recomendadas | y |
| Celular sem descarga | Compra liberada, com aviso de não lançar de novo. O + local continua no teto | O humano: "Compra antes da primeira descarga: liberada, com aviso de não lançar de novo." | y |
| Data na correção da venda | A correção pode mudar a data. A venda nova continua no dia do salvamento | O humano: "A correção pode mudar a data da venda." | y |
| O que nunca pode acontecer | A lista de Must never fica fechada | O humano: "Lista do que nunca pode acontecer: recomendação aceita, fechar." | y |

**Open questions:** none - all resolved or logged above.

## Answers

- Q fundo: "o fundo das telas mantém o creme #F6F1E7 dos cenários visuais." - AD-001, criteria 4
- Q protótipo: "o protótipo aprovado pela Lorena em 06/12/2026 é `.specs/features/feat-dama-do-ouro-research/prototipo/index.html`" - AD-002, criteria 7
- Q cenários: "cenários visuais não são o protótipo" - AD-002, Out of scope
- Q plataforma: "app Flutter, Android primeiro, Firebase/Firestore offline" - AD-003, criteria 1
- Q desconto zero: "Cada venda nova abre com desconto 0. Não herda o desconto da venda anterior." - AD-004, criteria 18
- Q valor livre: "Ela digita 90,00 direto, no teclado numérico, e avança." - AD-008, criteria 12
- Q estoque: "Se ela pede 2 e só tem 1, o contador fica no 1 e avisa: Só tem 1 em estoque. Dá para vender até 1." - AD-007, criteria 10
- Q crédito: "Toda venda nova abre com Crédito à vista já selecionado." - AD-005, criteria 18
- Q taxas: "Cada forma aplica sozinha a taxa da maquininha, bandeira Mastercard, recebimento no mesmo dia" - AD-006, criteria 13, 14, 15, 16
- Q zero: "Começa do zero no dia em que ela passar a usar." - AD-009, criteria 1, 22
- Q último sync: "Se os dois mudarem o mesmo registro sem internet, fica o último que sincronizar." - AD-013, criteria 41
- Q1 desconto: "Desconto: percentual ou valor fixo, com conversão." - AD-015, criteria 48, 65
- Q2 corrigir e apagar: "Corrigir e apagar: no Resumo do dia e no Período, com confirmação." - AD-016, criteria 47, 63
- Q3 percentuais: "Investir, reservar e tirar: três campos vazios, soma 100." - AD-017, criteria 30, 31, 64
- Q4 listas: "Categorias e tipos editáveis na Saída e no Custo, sem apagar o que já tem lançamento." - AD-018, criteria 62
- Q5 custo: "Custo na ordem tipo, data e valor, sem tipo pré-selecionado." - AD-019, criteria 39
- Q6 exemplo: "App entregue sem dados de exemplo." - AD-009, criteria 66, Out of scope
- Q7 acesso: "Acesso ao Firestore: acesso único na primeira vez com internet. Nunca regra aberta." - AD-020, criteria 56, 57, 58, 59, 60
- Q8 frases: "Frases recomendadas aceitas: \"Tem versão nova.\" (Instalar / Agora não) e \"Não foi possível salvar neste celular.\"" - AD-021, criteria 44, 61
- Q9 nunca: "Lista do que nunca pode acontecer: recomendação aceita, fechar." - Assumptions, criteria 9, 10, 11, 13, 15, 16, 17, 21, 29, 41, 42, 43, 44, 46, 51, 52, 53, 56, 60
- Q10 descarga: "Compra antes da primeira descarga: liberada, com aviso de não lançar de novo." - AD-022, criteria 51
- Q11 data: "A correção pode mudar a data da venda." - AD-023, criteria 55
- Aprovação: "Após a finalização da fase de plan, pode mandar para a fase de implement" - Assumptions

## Differences from the source

| Source shows | Product shows | Confirmed |
| --- | --- | --- |
| O app.js guarda o desconto de uma venda para a seguinte | Cada venda nova abre com desconto 0 | y - AD-004 |
| Depois de salvar, a forma de pagamento continua a da venda anterior | A venda nova volta a Crédito à vista e 3,36% | y - AD-005 |
| Trocar a forma para Pix, débito, dinheiro ou parcelado zera a taxa, exceto Crédito à vista em 3,36% | A forma preenche a tabela da Mastercard no mesmo dia. O campo Taxa aplicada (%) continua na tela | y - AD-006 |
| O + desliga no teto e não há frase | Estoque zerado, ou Só tem 1 em estoque. Dá para vender até 1. | y - AD-007 |
| O valor é um input number | Campo livre 90,00, sem setas de mais e menos | y - AD-008 |
| A primeira tela traz quantidades, bruto 80 e estoque semeado de dezembro de 2026 | A primeira tela abre em zero, sem essa semente. O app entregue não leva esses dados | y - AD-009 |
| O fechamento só tem Desconto do dia (%) | Percentual ou valor fixo, e um preenche o outro | y - AD-015 |
| Não há lista para corrigir nem apagar | Resumo do dia e Período listam os lançamentos, com Corrigir e Apagar, e apagar pede confirmação | y - AD-016 |
| A repartição mostra 50/30/20 como simulação | Três campos vazios, Investir, Reservar e Retirar, que precisam somar 100 | y - AD-017 |
| Categorias e tipos não se editam | Editar lista na Saída e no Custo. O que já tem lançamento não se apaga | y - AD-018 |
| No custo, o valor vem antes da data, e Taxa de feira começa marcada | Tipo, depois data, valor por último, sem tipo pré-selecionado | y - AD-019 |
| Não há tela de acesso | Acesso único na primeira vez com internet. Depois, a venda abre sem pedir de novo | y - AD-020 |
| A falha de gravar diz que o navegador não permitiu | Não foi possível salvar neste celular. O aviso de versão diz Tem versão nova., com Instalar e Agora não | y - AD-021 |
| Não há aviso de descarga | Sem descarga, a compra segue liberada com o aviso de não lançar de novo | y - AD-022 |
| A venda não tem campo de data | A correção pode mudar a data da venda. A venda nova continua no dia em que foi salva | y - AD-023 |

## Sources

- `.specs/features/feat-dama-do-ouro-research/prototipo/index.html`, `prototipo/app.js`, `prototipo/style.css`, `prototipo/design-system.md` e `prototipo/dama-do-ouro.png` - binding - telas Venda, Período, Saída, Compra e Custo aprovadas em 2026-12-06. Números e a data 20 dez 2026 desse arquivo são amostra.
- `.specs/features/feat-dama-do-ouro-research/sintese.md`, `matriz-de-objecoes.md`, `ajustes-prototipo-01.md` e `ajustes-prototipo-02.md` - binding - comportamento que a Lorena e o Elienaldo fecharam em 2026-12-06.
- `.specs/features/feat-dama-do-ouro-research/cenarios-visuais.html` - non-binding - user: "cenários visuais não são o protótipo" - a cor #F6F1E7 desse arquivo já está no --paper do protótipo.
