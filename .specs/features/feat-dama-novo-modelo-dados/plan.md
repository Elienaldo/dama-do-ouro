# Novo modelo de dados

**Approved**: 2026-12-23 - user: "A + Os testes relacionados as telas que serão alteradas, devem ser recriados pois os existentes não devem ser efetivos."
**Settled mid-build:** none
**Review:** sent at 31c82e1
**Fix pass:** done - soma o saldo do grupo no salvar, mantém o grupo com saldo negativo depois de apagar a compra, tira Estoque zerado antes de escolher a peça e aproxima as telas das capturas
**Break the plan:** round 1 - critical: 4 - repartição passa a usar lucro real (critério 52); correção devolve o saldo da própria venda e o salvar revalida o grupo (critérios 29 e 39); compras do período multiplicam unitário pela quantidade (critério 50); sombra e descarga cobrem as três coleções (critérios 64 e 77). High: venda recusada continua na cópia local com o aviso, como hoje; catálogo inteiro segue última escrita; `lancamentos` antigo não é apagado nem lido.

## Problem

Hoje a compra grava um valor total por categoria, sem custo unitário, e a venda pede o valor total da cliente. A Lorena não consegue lançar o mesmo tipo com preços diferentes na mesma compra, nem ler a margem da peça. O lucro do período mistura caixa e custo das peças. Quem paga é ela, na feira, quando o preço de compra muda e o aplicativo ainda trata a categoria como um bloco só.

A evidência está em `docs/solicitacao-dama-do-ouro-v1.md`: "Na compra, o app grava apenas um valor total por categoria fixa e as quantidades de dourado e prateado, sem custo unitário por peça" e "Na venda, não há vínculo com o custo unitário de compra da peça". O código atual confirma: `lib/ui/compra_tela.dart` pede o valor da categoria; `lib/ui/venda_tela.dart` pede `Valor desta cliente (R$)`; `lib/store/firestore_livro.dart` grava tudo em `lancamentos`.

Quando isto chega na mão dela, a compra lança vários lotes com unitário, o estoque soma tipo + preço, a venda escolhe o grupo, multiplica unitário pela quantidade e abate o saldo geral, e o Lucro mostra Fluxo de caixa e Lucro real por venda. A tela de Custos continua igual. O que já funciona no aplicativo atual permanece.

## Must never

| Must never | Mechanism | Criterion |
| --- | --- | --- |
| Remover filtro, controle ou função útil que o aplicativo atual já tem, ou alterar a tela de Custos | AD-031: a feature só adiciona ou melhora; `CustoTela` permanece com os mesmos tipos, campos e layout | 70, 71, 72 |
| Vender acima do saldo do grupo escolhido, ou tratar saldo ≤ 0 como peça disponível na venda nova | `LedgerRules` limita cada acabamento do grupo; saldo negativo de AD-032 conta como zerado; frases atuais de estoque | 28, 29, 30 |
| Amarrar a venda a um lote ou aplicar FIFO | o item grava o grupo `(categoriaId, valorCompraUnitarioCentavos, acabamento)` e não grava `loteId` (AD-027) | 24, 25 |
| Contar venda cancelada no estoque ativo, no fluxo de caixa ou no lucro real | estoque e totais leem só vendas com `cancelada` falso (AD-029) | 48, 49, 50 |
| Corrigir ou descancelar venda já cancelada, ou cancelar sem motivo | venda cancelada só oferece Apagar; o campo de motivo é obrigatório e grava em `motivoCancelamento` | 51, 52, 53 |
| Uma venda ou compra salva uma vez virar dois documentos | o id nasce uma vez no primeiro toque e Salvar desliga (AD-013) | 33, 12 |
| Usar transação do Firestore no salvar da feira | um `set` do documento inteiro; a documentação diz que transação falha offline (AD-013) | 34 |
| Os dois celulares calcularem centavos diferentes | centavos inteiros, taxa em pontos-base e half up (AD-010) | 36 |
| Perder o lançamento se o app morre antes do sinal, ou se o servidor recusa depois do aviso local | a cópia local permanece; a tela não espera o Task do servidor (AD-012, AD-013) | 33, 35 |
| Publicar regra aberta do Firestore | `firestore.rules` só libera a conta única (AD-020) | 73 |
| Apagar tipo de peça ou de despesa que já tem lançamento | Editar lista esconde Apagar quando há lançamento (AD-018) | 62, 72 |
| Trocar tons e contornos dos objetos em relação aos wireframes | AD-030; o fundo continua #F6F1E7 (AD-001) | 4, 5 |
| Levar para o aplicativo entregue os dados de amostra do protótipo | o livro abre vazio; a semente de dezembro do `app.js` não entra | 74 |
| Apagar documentos que ainda existam em `lancamentos` ao trocar de coleção | a escrita nova não toca `lancamentos`; leftover não entra no saldo e não é deletado | 78 |
| Repartir investir, reservar e tirar pelo fluxo de caixa | `LedgerRules.distribuir` recebe o lucro real (AD-034) | 52 |
| Somar compra do período pelo unitário sem multiplicar a quantidade | o total da linha é `valorUnitarioCentavos × (qtdDourado + qtdPrateado)` | 50 |
| Corrigir venda ativa contra um saldo que ainda desconta essa mesma venda | o saldo da correção devolve as quantidades do documento em edição; o salvar recusa acima do grupo | 29, 39 |
| Tratar descarga de uma coleção só como livro completo | `jaHouveDescarga` só fica verdadeiro depois de snapshot `fromCache` false de `compras`, `vendas` e `custos` | 64 |

## External behavior

| Behavior relied on | Verified by | Evidence |
| --- | --- | --- |
| No Android a persistência offline do Firestore vem ligada. Dá para ler, ouvir, consultar e gravar no cache. Ao voltar o sinal, as mudanças locais sobem. Várias mudanças no mesmo documento ficam com a última escrita. | doc | https://firebase.google.com/docs/firestore/manage-data/enable-offline atualizada em 2026-12-18, lida em 2026-12-23. Frase: "For multiple changes to the same document, it's last write wins." Context7 estourou a cota nesta sessão; a fonte é a página do fornecedor. |
| Consulta de coleção sem documento em cache, offline, devolve vazio. `get` de um documento que não está no cache devolve erro. `fromCache` true pode estar velho ou incompleto; false está igual ao servidor. | doc | A mesma página, seções "Get offline data" e "Listen to offline data", lidas em 2026-12-23. |
| Passado o teto do cache, o SDK limpa documentos antigos não usados. `CACHE_SIZE_UNLIMITED` desliga essa limpeza. O padrão citado é 100 MB. O exemplo Dart usa `cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED`. | doc | A mesma página, "Configure cache size", lida em 2026-12-23. AD-012. |
| Transação falha com o cliente offline. Escrita em lote roda offline. | doc | https://firebase.google.com/docs/firestore/manage-data/transactions lida em 2026-12-23. Frases: "Transactions will fail when the client is offline." e "Batched writes execute even when the user's device is offline." |
| O tamanho máximo de um documento é 1 MiB (1.048.576 bytes). | doc | https://firebase.google.com/docs/firestore/quotas atualizada em 2026-12-18, lida em 2026-12-23. OBJ-20: uma compra de feira cabe nesse teto. |
| O listener local recebe a escrita enquanto o aparelho está offline. | doc | A página de offline, atualizada em 2026-12-18: "your listeners will receive listen events when the locally cached data changes." |
| A regra do Firestore é avaliada no servidor. Sem `request.auth`, o pedido falha. A regra atual do repositório só libera os uids da conta única. | doc | `firestore.rules` no repositório; AD-020. A página de regras não foi relida nesta sessão além do arquivo local. |
| O acesso único continua e-mail e senha na primeira vez com internet. Depois a abertura não pede de novo. | doc | AD-003, AD-020 e `lib/ui/feira_app.dart`. Sem mudança de contrato de autenticação nesta feature. |

## Shape

O aplicativo reusa `LedgerRules`, `dinheiro.dart`, `DataCivil`, o acesso único, o cache sem teto e as cinco telas em `lib/ui/`, em vez de outro livro. Estoque, teto da venda, bruto, taxa, desconto, líquido, fluxo de caixa, lucro real, filtro de tipo e pouca saída rodam em `LedgerRules` e `dinheiro.dart`, que `flutter test` alcança sem Firebase.

1. toque em Salvar compra -> `CompraTela` (exists) - monta data e `linhas[]` com tipo, unitário e quantidades, e entrega a `LedgerRules` (exists)
2. `LedgerRules` (exists) - recusa lote sem tipo, unitário ou quantidade, persiste `Compra` em `FirestoreLivro` (exists) (door 1)
3. toque em Salvar e abrir a próxima -> `VendaTela` (exists) - escolhe o grupo, limita dourado e prateado ao saldo, calcula unitário × quantidade
4. `LedgerRules` (exists) - grava `Venda` no grupo, sem identificador de lote (door 2) e abre a próxima venda em branco
5. `SaidaTela` (exists) lê o livro, agrupa por tipo + unitário, filtra pelo chip e mostra saldo, inclusive negativo
6. `PeriodoTela` (exists) lê vendas ativas, compras e custos e mostra Fluxo de caixa e Lucro real (door 3)
7. `CustoTela` (exists) permanece a tela atual e grava `custos/{id}` (door 1)
8. out: o saldo e os totais da próxima abertura, lidos de `MemoriaLivro` (exists)

```mermaid
sequenceDiagram
    participant CompraTela
    participant VendaTela
    participant LedgerRules
    participant FirestoreLivro
    participant SaidaTela
    participant PeriodoTela
    participant CustoTela
    participant MemoriaLivro
    CompraTela->>LedgerRules: 1. lotes da compra
    LedgerRules->>FirestoreLivro: 2. documento compras/{id}
    VendaTela->>LedgerRules: 3. grupo, quantidades, unitário
    LedgerRules->>FirestoreLivro: 4. documento vendas/{id}
    SaidaTela->>FirestoreLivro: 5. grupos tipo + unitário
    PeriodoTela->>FirestoreLivro: 6. vendas ativas, compras, custos
    CustoTela->>FirestoreLivro: 7. documento custos/{id}
    FirestoreLivro-->>MemoriaLivro: 8. cópia local
    MemoriaLivro-->>VendaTela: 8. saldo do grupo na próxima venda
```

**Changes underneath**

| Front | What changes |
| --- | --- |
| domain | `Lancamento` deixa de ser o único documento do livro. Compra passa a ter unitário por lote. Venda passa a ter unitário de venda, unitário de compra e `cancelada`. Quem ramifica hoje: `LedgerRules`, `VendaTela`, `CompraTela`, `SaidaTela`, `PeriodoTela`, `CustoTela`, `FeiraApp`, `MemoriaLivro`, `FirestoreLivro` |
| stored data | nothing to migrate - a síntese e `docs/modelo-dados-novo-decisao.md` dizem que não há histórico. A escrita nova vai para `compras`, `vendas` e `custos`. Documentos antigos em `lancamentos`, se existirem, não entram no saldo novo e não são apagados. A sombra `dama.copia` passa a guardar as três coleções; uma sombra só de `lancamentos` não reidrata o livro novo |
| readers | Venda, Compra, Movimentação, Lucro, Resumo do dia e Custo leem o livro novo. Custo muda só a coleção, não a tela |
| shared code | `LedgerRules` (saldo, conta da venda, período, movimento) - callers (`grep -rn "LedgerRules" lib`): `lib/ui/venda_tela.dart`, `lib/ui/compra_tela.dart`, `lib/ui/saida_tela.dart`, `lib/ui/periodo_tela.dart`, `lib/ui/custo_tela.dart`, `lib/ui/feira_app.dart`. `FirestoreLivro.salvar` / `apagar` / listeners de `lancamentos` - callers: `lib/main.dart`, telas via `MemoriaLivro`. `categoriaTemLancamento` e `tipoTemLancamento` - callers: `lib/ui/saida_tela.dart`, `lib/ui/custo_tela.dart`. `Lancamento.venda` / `compra` / `custo` - callers: as três telas de lançamento e o store |

```mermaid
erDiagram
    Catalogo ||--o{ Compra : "classifica o lote"
    Catalogo ||--o{ Venda : "classifica o item"
    Compra ||--o{ GrupoEstoque : "soma no grupo"
    Venda ||--o{ GrupoEstoque : "abate o grupo se ativa"
    TipoDespesa ||--o{ Custo : "classifica"
    Reparticao ||--|| Livro : "uma para o livro"
    Livro ||--o{ Compra : "guarda"
    Livro ||--o{ Venda : "guarda"
    Livro ||--o{ Custo : "guarda"
```

New: `Compra`, `Venda`, `Custo` e `GrupoEstoque`. `GrupoEstoque` é calculado, não gravado. One-way constraints: id único por atendimento (door 1); item de venda sem `loteId` (door 2); `cancelada` e `motivoCancelamento` no documento da venda (door 3).

```mermaid
stateDiagram-v2
    [*] --> Ativa : salvar venda
    Ativa --> Ativa : corrigir
    Ativa --> Cancelada : cancelar com motivo
    Ativa --> Apagada : apagar com confirmação
    Cancelada --> Apagada : apagar com confirmação
    Cancelada --> Cancelada : corrigir e descancelar recusados
```

## Surface

None - nothing consumed outside. Os dois celulares são o mesmo aplicativo. Não há rota HTTP nova. O Firestore continua sendo o livro, com as coleções da porta 1.

## Landing

| One-way door | Literal shape | Alternative rejected |
| --- | --- | --- |
| Coleções novas, um documento por atendimento (door 1) | `compras/{id}` com `data` e `linhas[]` (`categoriaId`, `valorUnitarioCentavos`, `qtdDourado`, `qtdPrateado`, `qtdTotal`). `vendas/{id}` com `data`, `brutoCentavos`, `descontoCentavos`, `forma`, `taxaBps`, `taxaCentavos`, `liquidoCentavos`, `cancelada`, `motivoCancelamento`, `observacaoCancelamento` e `itens[]`. `custos/{id}` com `data`, `tipoDespesaId`, `valorCentavos`. O id nasce uma vez, Salvar desliga, o `set` manda o documento inteiro e a tela não espera o Task. Listeners nas três coleções e em `config/*`. Descarga completa só depois de `fromCache` false nas três coleções. A sombra local guarda as três coleções. A cópia local permanece se o listener deixar de mostrar o documento. Sem migração e sem apagar `lancamentos`. | Continuar em `lancamentos/{id}`: o documento de decisão e a síntese fecham as três coleções, e o leitor seguinte copiaria o contrato velho. Contador de estoque mutável: a última escrita do mesmo documento perderia a quantidade do outro celular. Apagar `lancamentos` na troca: a síntese diz que não há histórico, e apagar leftover destruiria dado de teste sem necessidade. |
| Item de venda sem lote (door 2) | Cada item grava `categoriaId`, `valorCompraUnitarioCentavos`, `acabamento`, `quantidade` e `valorVendaUnitarioCentavos`. Sem `loteId`. Sem FIFO. O saldo é compras menos vendas ativas do grupo. | FIFO ou `loteId`: a decisão 3 fecha o abate no saldo geral. Recalcular vendas antigas quando a compra muda: Q3 recusou. |
| Cancelamento auditável (door 3) | `cancelada` verdadeiro tira a venda do estoque e dos totais ativos. Um campo de texto obrigatório grava em `motivoCancelamento`. `observacaoCancelamento` grava string vazia. Cancelada não se corrige e não se descancela. | Dois campos na tela: Q9 fechou um campo só. Só cancelar, sem Corrigir e Apagar: Q1 manteve as três ações. |
| Grupo de estoque (door 4) | Identidade `(categoriaId, valorCompraUnitarioCentavos, acabamento)`. Mesmo tipo e mesmo unitário somam. Dourado e prateado ficam separados. | Identidade só por categoria: é o modelo atual, que esta feature substitui. |

- Nothing else in this change is hard to reverse. Centavos, data civil, cache sem teto, última escrita e regra fechada continuam AD-010, AD-011, AD-012, AD-013 e AD-020.

## Criteria

### S1: Compra com lotes e estoque somado (P1)

A compra grava vários lotes, inclusive o mesmo tipo com preços diferentes, e o estoque soma o grupo.

**Acceptance Criteria**

1. WHEN a usuária abre Compra THEN the system SHALL show the tela de compra desenhada em `.specs/features/feat-dama-novo-modelo-dados/prototipo/index.html`, com data da compra, lote, seletor com busca, valor unitário, dourado, prateado, total do lote, + Adicionar lote, Total de peças, Valor total da compra e Salvar compra. Os tons e contornos dos objetos SHALL seguir `.specs/features/feat-dama-novo-modelo-dados/captures/wireframe-tela-compra.png`.
2. WHEN ela busca um tipo cadastrado THEN the system SHALL listar os nomes que contêm o texto, sem distinguir maiúsculas. WHEN a busca não encontra THEN the system SHALL oferecer criar aquele nome. WHEN a busca encontra THEN the system SHALL NOT oferecer criar.
3. WHEN ela lança na mesma compra Brinco a R$ 3,00 com 70 dourados e 50 prateados e outro lote de Brinco a R$ 2,00 THEN the system SHALL gravar as duas linhas e SHALL somar cada preço no seu grupo.
4. The system SHALL pintar o fundo da tela #F6F1E7, o texto #2c252a, a ação #502a41, o foco e o ouro #ad8745, o fio #e6dfe0 e o cabeçalho #30212e.
5. WHEN a largura é 390 px THEN the system SHALL mostrar as abas Venda, Lucro, Movim., Compra e Custo na barra inferior. WHEN a largura é 1080 px THEN the system SHALL mostrar Venda, Lucro, Movimentação, Compra e Custo na barra superior.
6. WHEN o lote tem 120 peças a R$ 3,00 THEN the system SHALL mostrar Total do lote: 120 peças · R$ 360,00, com o total automático.
7. IF um lote está sem tipo, ou com unitário 0, ou com as duas quantidades 0 THEN the system SHALL NOT gravar e SHALL mostrar Preencha tipo, valor unitário e quantidades em cada lote.
8. WHEN ela salva a compra válida THEN the system SHALL mostrar Compra registrada. e SHALL somar as quantidades ao grupo tipo + unitário + acabamento.
9. WHEN duas compras trazem Brinco a R$ 3,00 THEN the system SHALL mostrar uma linha só desse grupo no estoque.
10. WHEN ela corrige uma compra pela lista do Lucro THEN the system SHALL abrir Compra com os lotes daquela compra e SHALL gravar o mesmo id.
11. WHEN ela confirma apagar uma compra THEN the system SHALL remover o documento e recalcular o saldo. IF o saldo do grupo fica negativo THEN the system SHALL mostrar o número negativo na Movimentação.
12. WHEN ela toca Salvar compra THEN the system SHALL desligar o botão, usar um único id e SHALL NOT criar outro id no segundo toque.
13. WHEN a compra ainda não teve descarga do servidor THEN the system SHALL manter Salvar compra disponível e SHALL mostrar Sem descarga ainda. O número pode não ser o da mesa. Não lance de novo uma compra que já está no outro celular.
14. The system SHALL conservar na Compra o aviso de descarga, a falha local Não foi possível salvar neste celular. e a recusa Data inválida. quando a data não existe.

### S2: Venda por grupo, unitário × quantidade (P1)

A venda escolhe tipo + preço de compra, informa as duas quantidades e o unitário, e o sistema multiplica.

**Acceptance Criteria**

15. WHEN a usuária abre Nova venda THEN the system SHALL show the tela de venda desenhada em `.specs/features/feat-dama-novo-modelo-dados/prototipo/index.html`, com Resumo do dia, Data da venda, Peça (tipo + valor de compra), Qtd Dourado, Qtd Prateado, Valor de venda unitário (R$), + Adicionar peça, Fechamento e Salvar e abrir a próxima. Os tons e contornos dos objetos SHALL seguir `.specs/features/feat-dama-novo-modelo-dados/captures/wireframe-tela-venda.png`.
16. WHEN a venda nova abre THEN the system SHALL preencher Data da venda com o dia civil de hoje, desconto 0, Crédito à vista e taxa 3,36. WHEN ela muda a data para um dia anterior THEN the system SHALL gravar essa data civil.
17. WHEN ela escolhe Brinco · R$ 3,00, informa 2 dourados e unitário 8,00 THEN the system SHALL mostrar Subtotal do item: 2 × R$ 8,00 = R$ 16,00 e bruto R$ 16,00.
18. WHEN a mesma peça tem dourado e prateado THEN the system SHALL limitar cada quantidade ao saldo daquele acabamento no grupo e SHALL gravar um item por acabamento com quantidade maior que 0.
19. WHEN ela toca + ou − num acabamento com estoque THEN the system SHALL mudar a quantidade em 1, sem passar de 0 nem do saldo do grupo, e SHALL deixar o outro acabamento como estava.
20. WHEN o estoque do acabamento é 0 e ela tenta vender THEN the system SHALL manter 0 e mostrar Estoque zerado.
21. WHEN o estoque do acabamento é 1, a quantidade está em 1 e ela tenta passar THEN the system SHALL manter 1 e mostrar Só tem 1 em estoque. Dá para vender até 1.
22. WHEN o saldo do grupo ficou negativo depois de editar compra THEN the system SHALL tratar esse saldo como Estoque zerado na venda nova.
23. WHEN ela escolhe a forma THEN the system SHALL preencher a taxa com Dinheiro 0%, Pix 0,49%, Débito 1,43%, Crédito à vista 3,36%, Crédito 2x 7,38%, Crédito 3x 8,97% ou Crédito 4x 9,63%, e SHALL NOT oferecer outra forma. O campo Taxa aplicada (%) permanece editável.
24. WHEN ela salva a venda THEN the system SHALL gravar em cada item `categoriaId`, `valorCompraUnitarioCentavos`, `acabamento`, `quantidade` e `valorVendaUnitarioCentavos`, e SHALL NOT gravar `loteId`.
25. WHEN dois lotes do mesmo grupo existem THEN the system SHALL abater o saldo geral desse grupo, sem escolher o lote mais antigo.
26. WHEN o bruto é R$ 100,00, o desconto é R$ 10,00 e a forma é Crédito à vista THEN the system SHALL mostrar Taxa − R$ 3,36 e Você recebe R$ 86,64. A taxa incide sobre o bruto.
27. WHEN o bruto é R$ 100,00 e ela informa 10% THEN the system SHALL mostrar o desconto como R$ 10,00. WHEN ela informa R$ 10,00 nesse bruto THEN the system SHALL mostrar o desconto como 10%.
28. IF não há peça, ou o unitário é 0, ou o líquido é negativo THEN the system SHALL NOT gravar e SHALL mostrar Confira as peças, o valor e os descontos.
29. WHEN o grupo escolhido não tem saldo naquele acabamento THEN the system SHALL NOT gravar essa quantidade. O salvar revalida o saldo do grupo, inclusive na correção.
30. WHEN um acabamento está no teto THEN the system SHALL continuar aceitando quantidade no outro acabamento da mesma peça.
31. WHEN ela salva uma venda válida THEN the system SHALL abrir outra venda com data de hoje, desconto 0, Crédito à vista, taxa 3,36 e SHALL mostrar Venda salva. Próxima venda aberta.
32. WHEN ela toca Resumo do dia THEN the system SHALL mostrar Vendas registradas, Peças vendidas e Vendas líquidas só das vendas ativas do dia, a lista com Corrigir, Cancelar e Apagar, e Fechar.
33. WHEN ela toca Salvar e abrir a próxima THEN the system SHALL desligar o botão, usar um único id e abrir a próxima venda quando o snapshot local contiver esse id, sem esperar o servidor.
34. WHEN ela salva THEN the system SHALL NOT chamar transação do Firestore nesse caminho.
35. WHEN o servidor recusa uma escrita que já entrou no snapshot local THEN the system SHALL manter a cópia neste celular e mostrar Esta venda não ficou no servidor.
36. WHEN o bruto é R$ 10,00, o desconto é R$ 0,00 e a forma é Pix THEN the system SHALL mostrar Taxa − R$ 0,05.
37. WHEN a venda mostra a peça escolhida THEN the system SHALL mostrar o saldo ao vivo daquele grupo e acabamento, no formato do protótipo: tinha, vendendo e Restam.
38. The system SHALL mostrar a margem por peça como unitário de venda menos unitário de compra, sem ratear desconto. WHEN Brinco vende a R$ 8,00 e o grupo é R$ 3,00 THEN the system SHALL usar R$ 5,00 nessa margem.
39. WHEN a correção reabre uma venda ativa THEN the system SHALL permitir mudar data, peças, unitário, desconto, forma e taxa, e SHALL gravar o mesmo id. O saldo disponível nessa correção SHALL devolver as quantidades da venda em edição. Exemplo: grupo com 10 dourados, venda de 3, correção até 8 → aceita; correção até 11 → recusa.

### S3: Movimentação por tipo e preço (P1)

A antiga Saída vira Movimentação, agrupada pelos tipos cadastrados, com índice no topo.

**Acceptance Criteria**

40. WHEN a usuária abre a terceira aba THEN the system SHALL show the tela Movimentação desenhada em `.specs/features/feat-dama-novo-modelo-dados/prototipo/index.html`, com título Movimentação, Editar lista, Intervalo, Ir para o tipo, Todos, chips por tipo, grupos tipo + preço, ícone do tipo, − / + e a tabela Dour., Prat. e Total. Os tons e contornos dos objetos SHALL seguir `.specs/features/feat-dama-novo-modelo-dados/captures/wireframe-tela-movimentacao.png`.
41. WHEN ela toca 1ª quinzena, 2ª quinzena ou Mês inteiro THEN the system SHALL usar o mesmo recorte civil do aplicativo atual. WHEN o dia local é 2026-12-20 THEN the system SHALL usar 2026-12-01 a 2026-12-15, 2026-12-16 a 2026-12-31, ou 2026-12-01 a 2026-12-31. O período livre De/Até permanece, inclusive intervalo maior que a quinzena ou o mês.
42. IF a data De é posterior à data Até THEN the system SHALL mostrar Confira a ordem das datas. e SHALL NOT trocar o intervalo.
43. WHEN ela toca Todos THEN the system SHALL mostrar todos os grupos. WHEN ela toca o chip de um tipo THEN the system SHALL mostrar só os grupos daquele tipo.
44. WHEN o grupo está aberto THEN the system SHALL mostrar Vendas, Compras, Saldo final, Saldo hoje e Valor das compras, com Dourado, Prateado e Total. WHEN ela toca − / + THEN the system SHALL recolher ou abrir o quadro.
45. WHEN até a data final o grupo Brinco · R$ 3,00 comprou 120 dourados e 80 prateados e vendeu 30 dourados e 15 prateados THEN the system SHALL mostrar Saldo final 90, 65 e 155, e Valor das compras R$ 600,00 uma vez.
46. WHEN no intervalo o grupo comprou 10 e vendeu 1 THEN the system SHALL mostrar Pouca saída neste período. WHEN comprou 10 e vendeu 2 THEN the system SHALL NOT mostrar essa faixa. A regra continua `compras > 0 && vendas * 5 < compras`.
47. WHEN uma venda cancelada do grupo existe no intervalo THEN the system SHALL NOT somar essa venda em Vendas nem no saldo ativo.
48. WHEN o saldo de um acabamento é negativo THEN the system SHALL mostrar o número negativo em Saldo final ou Saldo hoje.

### S4: Lucro com duas visões, cancelamento e listas (P1)

O Lucro separa caixa e lucro real. A venda cancelada permanece na lista, marcada, fora dos totais.

**Acceptance Criteria**

49. WHEN ela abre Lucro THEN the system SHALL mostrar Lucro por período, o mesmo filtro de período do aplicativo atual, Fluxo de caixa, Lucro real por venda e Distribuição do lucro, nesta ordem de leitura do protótipo: as duas visões uma abaixo da outra, com a repartição junto do Lucro real.
50. WHEN o intervalo tem vendas líquidas ativas de R$ 3.000,00, compras de R$ 1.600,00 e custos de R$ 400,00 THEN the system SHALL mostrar no Fluxo de caixa Caixa R$ 1.000,00. Uma venda cancelada no mesmo intervalo SHALL NOT entrar em Vendas líquidas. O valor da compra SHALL ser a soma de `valorUnitarioCentavos × (qtdDourado + qtdPrateado)` de cada linha. Exemplo: 200 peças a R$ 3,00 → R$ 600,00, não R$ 3,00.
51. WHEN as vendas ativas do intervalo têm líquido R$ 3.000,00, custo das peças vendidas R$ 800,00 e custos R$ 400,00 THEN the system SHALL mostrar Custo das peças vendidas − R$ 800,00, Custos do negócio (frete, embalagem etc.) − R$ 400,00 e Lucro real R$ 1.800,00. A tela SHALL mostrar Investir, reservar e tirar usam o lucro real. Esse número não é o dinheiro que sobrou depois de pagar o lote.
52. WHEN o lucro real é R$ 100,00 e a repartição gravada é 50, 30 e 20 THEN the system SHALL mostrar Investir R$ 50,00, Reservar R$ 30,00 e Retirar R$ 20,00. WHEN o lucro real é zero ou negativo THEN the system SHALL mostrar os três em R$ 0,00 e Sem lucro disponível para distribuir. A base SHALL ser o lucro real, não o caixa. Exemplo: lucro real R$ 100,00 e caixa R$ 0,00 → reparte R$ 100,00.
53. WHEN ela pede Cancelar numa venda ativa THEN the system SHALL mostrar Cancelar venda, o campo Motivo e observação e Confirmar cancelamento. IF o campo está vazio THEN the system SHALL NOT cancelar e SHALL mostrar Informe o motivo e a observação.
54. WHEN ela confirma o cancelamento com o texto Cliente desistiu THEN the system SHALL gravar `cancelada` verdadeiro, `motivoCancelamento` igual a esse texto e `observacaoCancelamento` vazio, devolver as peças ao saldo e tirar o líquido dos totais ativos.
55. WHEN a venda está cancelada THEN the system SHALL mostrá-la na lista do Resumo do dia e do Lucro, marcada, com o motivo, e SHALL oferecer só Apagar. IF ela pede Corrigir ou um descancelamento THEN the system SHALL NOT reabrir essa venda.
56. WHEN ela pede para apagar um lançamento THEN the system SHALL mostrar Apagar este lançamento? Não tem como desfazer. com Apagar e Cancelar. Cancelar deixa o lançamento.
57. WHEN ela abre a lista do Lucro THEN the system SHALL juntar vendas, compras e custos do intervalo. Compra e custo oferecem Corrigir e Apagar. Venda ativa oferece Corrigir, Cancelar e Apagar.
58. IF os três percentuais não somam 100 THEN the system SHALL NOT substituir os percentuais gravados e SHALL mostrar Os três percentuais precisam somar 100.
59. WHEN a repartição nunca foi gravada THEN the system SHALL mostrar três campos vazios, Investir, Reservar e Retirar, e SHALL NOT mostrar 50, 30 nem 20.
60. WHEN não há lançamento no intervalo THEN the system SHALL mostrar os totais de caixa e de lucro real em R$ 0,00.

### S5: Custos intactos, listas e o que o aplicativo atual já faz (P1)

Custos não muda de tela. Tipos, descarga, versão, acesso e preservação do que já existe fecham a entrega.

**Acceptance Criteria**

61. WHEN ela abre Custo THEN the system SHALL mostrar a mesma tela atual: título Novo custo, tipos Frete, Material, Taxa de feira, Embalagem, Transporte e Alimentação, Editar lista, Data da despesa, Valor (R$), O valor integral entra na quinzena desta data. e Salvar custo. Nenhum tipo começa selecionado. A ordem continua tipo, data e valor.
62. WHEN ela abre Editar lista na Movimentação THEN the system SHALL deixar renomear e acrescentar tipo de peça. WHEN ela abre Editar lista no Custo THEN the system SHALL deixar renomear e acrescentar tipo de despesa. IF o tipo já tem lançamento THEN the system SHALL NOT oferecer apagar.
63. WHEN ela cria o tipo Colar na compra porque a busca não encontrou THEN the system SHALL incluir Colar em `config/catalogo` e SHALL mostrá-lo no chip da Movimentação depois da compra.
64. WHEN o celular ainda não recebeu snapshot com fromCache false de `compras`, de `vendas` e de `custos` THEN the system SHALL manter `jaHouveDescarga` falso, mostrar o aviso de descarga e SHALL NOT mostrar Estoque zerado só porque o cache está vazio. Snapshot de uma coleção só SHALL NOT completar a descarga.
65. WHILE o aparelho está sem rede THEN the system SHALL NOT mostrar aviso de versão. WHEN o snapshot do servidor traz versionCode maior THEN the system SHALL mostrar Tem versão nova., Instalar e Agora não.
66. WHEN o celular não tem sessão e não tem rede THEN the system SHALL mostrar Precisa de internet nesta primeira vez. WHEN a sessão já existe THEN the system SHALL abrir Nova venda, com ou sem rede.
67. WHEN a gravação local falha THEN the system SHALL manter o formulário e mostrar Não foi possível salvar neste celular.
68. WHEN cada celular, sem rede, grava uma venda diferente e os dois voltam a ter sinal THEN the system SHALL mostrar as duas vendas, uma vez cada.
69. WHEN os dois celulares, sem rede, gravam o mesmo documento com valores diferentes e depois sincronizam THEN the system SHALL ficar com o documento inteiro da última escrita e SHALL NOT pedir para escolher versão.
70. The system SHALL manter no aplicativo os filtros 1ª quinzena, 2ª quinzena, Mês inteiro e De/Até, o Resumo do dia, Corrigir, Apagar, Editar lista, as sete formas, o desconto percentual ou fixo, a Taxa aplicada, o aviso de versão, o acesso único e o aviso de descarga.
71. The system SHALL manter na Venda e na Compra os controles − / + de quantidade do aplicativo atual, além dos campos do protótipo.
72. The system SHALL NOT alterar layout, tipos, campos ou frases da tela de Custos. A persistência pode gravar `custos/{id}` sem mudar o que ela vê.
73. The system SHALL NOT ship a file `firestore.rules` whose text contains `if true` or `request.time < timestamp.date`. The system SHALL allow a client read or write only when `request.auth.uid` é um uid da conta única.
74. The system SHALL NOT include the prototype seed of December 2026: as compras, vendas, custos e a repartição 50/30/20 do `app.js`.
75. WHEN a largura é 390 px THEN the system SHALL rolar a página, manter a barra inferior fixa e usar o foco visível de 3 px em #ad8745.
76. WHEN ela corrige um custo THEN the system SHALL abrir a mesma tela de Custo com o lançamento e SHALL gravar o mesmo id em `custos/{id}`.
77. WHEN o app reabre depois de gravar compra, venda ou custo só no celular THEN the system SHALL reidratar as três coleções a partir da sombra local. Uma sombra antiga só de `lancamentos` SHALL NOT aparecer como estoque do modelo novo.
78. WHEN o Firestore ainda contém documentos em `lancamentos` THEN the system SHALL NOT apagá-los e SHALL NOT somá-los ao saldo, às vendas nem aos totais do modelo novo.
79. WHEN o servidor recusa uma venda que já estava na cópia local THEN the system SHALL manter essa cópia visível, mostrar Esta venda não ficou no servidor. e SHALL NOT tratar a recusa como cancelamento.
80. WHEN os dois celulares, sem rede, acrescentam tipos diferentes em `config/catalogo` e depois sincronizam THEN the system SHALL ficar com o documento inteiro da última escrita, como no catálogo atual.

**Orientação de testes**

Os testes relacionados às telas que serão alteradas devem ser recriados para refletir o novo modelo e as telas novas, pois os existentes não serão efetivos. Isso vale para Compra, Venda, Movimentação e Lucro, e para os testes de regra, store e sincronização que ainda afirmam o modelo de `lancamentos`, o valor total por categoria ou o valor total digitado na venda. A tela de Custos permanece intacta: os testes dessa tela continuam, e só mudam se a troca de persistência para `custos/{id}` quebrar a afirmação.

## Out of scope

| Excluded | Why |
| --- | --- |
| Migração de `lancamentos` | Não há histórico. A Lorena não usou a versão anterior. |
| FIFO e `loteId` na venda | Decisão 3. |
| Login em toda abertura, iPhone e regra aberta | AD-003 e AD-020. Fora desta feature. |
| Mudança visual da tela de Custos | Síntese e pedido desta fase: a tela permanece intacta. |
| Ratear desconto na margem por peça | Escolha de rotina da síntese. |
| `cenarios-visuais.html` como protótipo de implementação | Entrega distinta, validada à parte. O protótipo é `prototipo/`. |
| Dados de amostra do protótipo no aplicativo entregue | O `app.js` semeia dezembro de 2026. O livro entregue começa vazio. |
| Histórico de quem cancelou ou apagou | Q9 grava o motivo. Não há trilha de autoria. |

## Assumptions

| Assumption | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Qual arquivo é o protótipo | `.specs/features/feat-dama-novo-modelo-dados/prototipo/` | Pedido desta fase: protótipo clicável validado em 23/12/2026. Cenários visuais são entrega distinta | y |
| Tons e contornos | Seguem os wireframes `docs/wireframe-tela-*.png` | Diretriz da aprovação do protótipo em 23/12/2026 | y |
| O que preservar | Tudo o que já é útil no aplicativo atual; Custos intacto | Regra permanente do humano na síntese | y |
| Sete formas, desconto e taxa | Permanecem como no aplicativo atual | Q6 e Q7 | y |
| Quantidades da venda | Dourado e prateado na mesma peça, com − / + do aplicativo atual | Síntese da tela Venda e AD-031. O wireframe simplifica um acabamento por peça | y |
| Data da venda nova | Hoje, editável | Síntese, tela Venda. AD-033 | y |
| Frase de pouca saída | Pouca saída neste período, com a regra atual `vendas * 5 < compras` | Wireframe e protótipo; a regra numérica já existe em `LedgerRules` | y |
| Dados de amostra | O aplicativo entregue não leva a semente do protótipo | Mesma regra da entrega anterior; o protótipo é descartável | y |
| Coleção `lancamentos` depois da troca | A escrita nova não usa essa coleção. Sem migração | OBJ-14 e documento de decisão | y |
| O que nunca pode acontecer | A lista de Must never segue as decisões já fechadas e AD-031 | O humano aprovou o plano em 2026-12-23 com "A + Os testes relacionados as telas que serão alteradas, devem ser recriados pois os existentes não devem ser efetivos." | y |
| Testes das telas alteradas | Recriar os testes de Compra, Venda, Movimentação e Lucro para o novo modelo e as telas novas | O humano: "Os testes relacionados as telas que serão alteradas, devem ser recriados pois os existentes não devem ser efetivos." | y |

**Open questions:** none - all resolved or logged above.

## Answers

- Q protótipo: "o protótipo clicável validado pelo humano em 23/12/2026" em `.specs/features/feat-dama-novo-modelo-dados/prototipo/` - AD-026, criteria 1, 15, 40
- Q cenários: "Cenários visuais validados separadamente em 23/12/2026 (entrega distinta)" - AD-026, Out of scope
- Q visual: "manter os tons e contornos dos objetos conforme os wireframes (`docs/wireframe-tela-*.png`)" - AD-030, criteria 1, 4, 15, 40
- Q preservar: "preservar todos os elementos, filtros, controles e funcionalidades úteis que já existem no sistema atual; só adicionar ou melhorar, nunca remover. A tela de Custos permanece intacta." - AD-031, criteria 61, 70, 71, 72
- Q1: "Manter Corrigir e Apagar como hoje, e acrescentar o cancelamento." - AD-029, criteria 32, 55, 57
- Q2: "Vendas líquidas: bruto menos desconto menos taxa, só de vendas ativas." - AD-034, criteria 50
- Q3: "Aceitar a edição. Mostrar saldo negativo. Venda nova trata saldo ≤ 0 como estoque zerado." - AD-032, criteria 11, 22, 48
- Q4: "Resumo do dia e lista do Lucro. Venda: Corrigir, Cancelar e Apagar. Compra e custo: Corrigir e Apagar." - criteria 32, 57
- Q5: "Lucro real por venda." - AD-034, criteria 51, 52
- Q6: "Manter as 7 formas e as taxas atuais." - criteria 23
- Q7: "Manter desconto percentual ou fixo, taxa da forma e Taxa aplicada editável." - criteria 23, 26, 27
- Q8: "As duas visões na mesma tela, uma abaixo da outra, com a repartição junto do Lucro real." - criteria 49
- Q9: "Opção A com um campo só para motivo e observação." Texto livre obrigatório. Grava em `motivoCancelamento`. `observacaoCancelamento` fica vazio nesta versão. - AD-029, criteria 53, 54
- Q10: "Continua na lista, marcada, com o motivo, fora dos totais ativos." - criteria 50, 55
- Q11: "Pode apagar. Não corrige e não descancela. Para mudar, lança de novo." - AD-029, criteria 55
- Q aprovação visual: "Cenários visuais e protótipo clicável aprovados separadamente pelo humano em 23/12/2026." - AD-026, Sources
- Q nunca / aprovação: "A + Os testes relacionados as telas que serão alteradas, devem ser recriados pois os existentes não devem ser efetivos." - Assumptions, Must never, Orientação de testes

## Differences from the source

| Source shows | Product shows | Confirmed |
| --- | --- | --- |
| O wireframe da venda mostra um acabamento por peça e as formas Pix, Dinheiro, Débito e Crédito | Cada peça tem Qtd Dourado e Qtd Prateado. As sete formas, o desconto e a Taxa aplicada do aplicativo atual permanecem | y - AD-031 |
| O wireframe da venda mostra Registrar venda e não mostra data editável, Resumo do dia nem − / + | Salvar e abrir a próxima, Data da venda editável, Resumo do dia e − / + do aplicativo atual | y - AD-031 |
| O wireframe da compra não desenha o total geral acima dos lotes nem o aviso de descarga | O protótipo e o aplicativo atual mantêm Total investido, o aviso de descarga e as frases já usadas | y - AD-026 |
| O `app.js` semeia compras, vendas, custos e repartição 50/30/20 em dezembro de 2026 | O aplicativo entregue abre o livro vazio. A repartição nunca gravada mostra três campos vazios | y - AD-031 |
| O `app.js` de Lucro já mostra 50/30/20 como simulação | Três campos vazios até gravar, soma 100, como AD-017 | y - AD-031 |
| A tela atual de venda pede Valor desta cliente (R$) e lista categorias fixas | A venda escolhe tipo + valor de compra e digita o unitário. A decisão 2 substitui esse campo | y - AD-027 |
| A tela atual de compra pede um valor total por categoria fixa | A compra lança lotes com seletor, unitário e quantidades. As decisões 7 e 8 substituem o bloco fixo | y - AD-027 |
| O título atual da terceira tela é Saída por categoria | O título passa a Movimentação. No menu estreito, Movim. | y - AD-026 |
| AD-023 prendia a venda nova ao dia do salvamento | A venda nova abre com hoje e a data é editável | y - AD-033 |

## Sources

- `.specs/features/feat-dama-novo-modelo-dados/prototipo/` (`index.html`, `app.js`, `style.css`, `dama-do-ouro.png`) - binding - protótipo clicável validado pelo humano em 23/12/2026. Números e a data 23 dez 2026 desse arquivo são amostra. Este é o protótipo; `cenarios-visuais.html` não é o protótipo.
- ![wireframe compra](captures/wireframe-tela-compra.png) - binding - tons, contornos e composição da compra. A diretriz de 23/12/2026 manda manter tons e contornos dos wireframes.
- ![wireframe venda](captures/wireframe-tela-venda.png) - binding - tons, contornos e composição da venda.
- ![wireframe movimentação](captures/wireframe-tela-movimentacao.png) - binding - tons, contornos e composição da Movimentação.
- `.specs/features/feat-dama-novo-modelo-dados/sintese.md` e `matriz-de-objecoes.md` - binding - decisões Q1 a Q11, as 9 decisões de 23/12/26 e a regra permanente.
- `docs/solicitacao-dama-do-ouro-v1.md`, `docs/modelo-dados-novo-decisao.md` e `AGENTS.md` - binding - esquema, coleções e regras do repositório.
- `.specs/features/feat-dama-novo-modelo-dados/cenarios-visuais.html` - non-binding - user: "Cenários visuais validados separadamente em 23/12/2026 (entrega distinta)" - leitura visual à parte; não substitui o protótipo.
