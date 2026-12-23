verified_sha: 078fff8d23adb410c5658ecd4e41ff39a7d74557
fix_pass_sha: 827582535b965e68afdae321fa66ea2b66e2d2fe

# Revisão — feat-dama-novo-modelo-dados

**Veredito:** o que foi construído não cumpre o pedido e o plano. Três problemas de estoque foram confirmados por probe, e as capturas divergem em vários objetos que o plano não aprova.

O aplicativo Android não pôde ser aberto neste ambiente: não há emulador, o projeto não tem alvo Linux nem Web, e `flutter run -d web-server` não está configurado. O inventário das telas saiu de testes de widget em 390×844 e 1080×800, com `MemoriaLivro` descartável (não é o banco do aplicativo em execução). As capturas são pranchas de documentação (compra 3204×3012, venda 2208×2922, movimentação 2208×2959); o estado capturado é o telefone desenhado nelas, conferido a 390 px, largura dos critérios 5 e 75. Os probes ficaram em `/tmp/dama-review-9c81`.

Trabalho revisado: commits depois de `f10c3f8` (`fa55c07`, `31c82e1`, `078fff8`). Árvore limpa no início. `lib/ui/custo_tela.dart` não mudou em relação a `f10c3f8`.

## Como o pedido e as respostas foram lidos

O pedido desta revisão é conferir se o construído faz o que o pedido citado e o plano pedem. O pedido de implementação manda seguir o `plan.md`, preservar `app.damadoouro.dama_do_ouro` e o texto em pt-BR. As respostas em `## Answers` foram lidas frase a frase:

- Protótipo em `prototipo/` e cenários visuais como entrega distinta: o código segue o protótipo na estrutura das telas novas; `cenarios-visuais.html` não foi usado como contrato.
- Tons e contornos dos wireframes: fundo `#F6F1E7`, texto `#2c252a`, ação `#502a41`, ouro `#ad8745`, fio `#e6dfe0`, cabeçalho `#30212e` estão em `tema.dart`. Contornos de quantidade, faixa de pouca saída, chips com contagem e botão tracejado divergem (tabelas abaixo).
- Preservar o que já é útil; Custos intacto: filtros de período, Resumo do dia, Corrigir, Apagar, Editar lista, sete formas, desconto, Taxa aplicada, aviso de versão, acesso único e aviso de descarga permanecem. `CustoTela` não foi alterada. Os campos digitáveis de quantidade do protótipo não entraram; ficaram só os − / + (critério 71 pede os dois).
- Q1: Corrigir e Apagar continuam; Cancelar foi acrescentado.
- Q2: vendas líquidas = bruto − desconto − taxa, só ativas. Probe de cancelada: líquidas 10000 com uma venda ativa de 10000 e uma cancelada de 5000.
- Q3: editar compra para menos mostra saldo −1 e o grupo permanece. Apagar a única compra deixa saldo −2 e a Movimentação esconde o grupo (probe). Venda nova trata saldo ≤ 0 como zerado no passo.
- Q4: Resumo do dia e lista do Lucro; venda com três ações; compra e custo com Corrigir e Apagar.
- Q5 e o exemplo lucro real 100 / caixa 0: probe devolveu investir 5000 sobre lucro real 10000 com caixa 0.
- Q6 e Q7: sete formas, taxas atuais, desconto percentual ou fixo, Taxa aplicada editável.
- Q8: Fluxo de caixa, Lucro real e Distribuição nessa ordem.
- Q9: um campo Motivo e observação; vazio recusa; grava `motivoCancelamento` e `observacaoCancelamento` vazio (lido no fluxo de `pedirCancelar` e em `Venda.cancelar`).
- Q10: cancelada permanece na lista, marcada, com o motivo.
- Q11: cancelada só oferece Apagar; `corrigir` recusa venda cancelada.
- Aprovação visual e recriação de testes: não reavaliadas como nota de teste.

## Findings

### Probe: o salvar aceita duas peças do mesmo grupo acima do saldo

`LedgerRules.recusaSaldoVenda` confere cada item contra o saldo inteiro do grupo e não soma itens iguais da mesma venda. O critério 29 e o Must never pedem que o salvar revalide o saldo do grupo.

Probe em `/tmp/dama-review-9c81/test/probes_test.dart`:

- Entrada: compra de 5 dourados em `brincos|300`; itens da venda 3 + 3 dourados no mesmo grupo.
- Saída: `saldo=5`, `recusa=null`.

Probe de tela no mesmo diretório, `inventory_test.dart`: com estoque 5, a tela limitou a segunda peça a 2 (quantidades 3 e 2) e gravou 1 venda. O furo está na revalidação do salvar, não no − / + atual.

### Probe: apagar a compra esconde o saldo negativo

Q3 e o critério 11 pedem aceitar a exclusão e mostrar o número negativo na Movimentação. `gruposDisponiveis` só nasce de compras. Sem compra restante, o grupo some.

Probe de regra:

- Entrada: compra 2, venda 2, apagar a compra.
- Saída: `grupos=[]`, `saldoDourado=-2`, `lancamentos=[v]`.

Probe de tela:

- Entrada: o mesmo livro, abrir Movimentação.
- Saída: `temNenhum=true`, textos `Brincos` (chip do catálogo) e `Nenhum grupo neste filtro.` O −2 não aparece.

Quando a compra só é reduzida (2 → 1) com 2 vendidos, o grupo permanece e o saldo fica −1. O furo é a exclusão da última compra do grupo.

### Probe: Nova venda mostra Estoque zerado antes de escolher a peça, com estoque no livro

- Entrada: descarga já feita; compra 10 dourados e 4 prateados; peça ainda em Escolher.
- Saída: `estoqueZerado=2`, `escolher=1`, `rest=0`.

O saldo real não está zerado. A frase aparece porque a chave da peça ainda está vazia e o saldo livre vale 0.

### Captura `wireframe-tela-compra.png` (telefone a 390 px; cenário 1 e cenário 2)

Diferenças aprovadas pelo plano, não contadas: herói Total investido; aviso de descarga e frases já usadas; − / + do aplicativo atual ao lado do que o critério 71 preserva; livro sem a semente de dezembro; barra inferior e `Movim.` a 390 px (critério 5); data ISO do aplicativo atual.

| O que a captura desenha | Marca | O que a tela mostrou |
| --- | --- | --- |
| Cabeçalho escuro com a marca e o título Compra do lote no próprio cabeçalho | differs | Cabeçalho com marca e `23 dez 2026`; o título `Compra do lote` fica no miolo, padrão já usado pelo aplicativo |
| Abas no topo do telefone: Venda, Lucro, Movim., Compra, Custo | same (aprovado) | A 390 px as mesmas abas curtas ficam na barra inferior |
| Campo Data da compra com `23/12/26` | differs | Campo `2026-12-23` e ícone de calendário |
| Cartão `Linha 1 · lote` / `Lote 1` | same | `Lote 1` |
| Link `remover` mesmo com um lote só | differs | Sem `remover` quando há um lote; `remover` só com dois ou mais |
| Rótulo `Tipo de peça (seletor com busca)` e valor `Brinco` | same | Mesmo rótulo; campo com `Brinco` depois da escolha |
| `Valor unitário de compra (R$)` com `R$ 3,00` | same | Campo `3,00` |
| `Qtd Dourado` e `Qtd Prateado` como campos numéricos lado a lado (`70` e `50`) | differs | Rótulos `Dourado` e `Prateado`, quantidade só por − / +; sem campo digitável (`Qtd Dourado` ausente) |
| `Total da linha (automático): 120 peças · R$ 360,00` | same | `Total do lote: 120 peças · R$ 360,00` |
| Botão tracejado `+ Adicionar linha / lote` | differs | `TextButton` `+ Adicionar lote`, sem traço |
| Dica de linhas com preços diferentes e tipo novo na busca | differs | A dica da captura não aparece |
| Cenário 2: segundo lote Brinco `R$ 2,00` e terceiro Pulseira `R$ 4,50` | same | Os três cartões aparecem, com busca, unitário e − / + |
| `Total de peças` e `Valor total da compra` | same | `120` e `R$ 360,00` no cenário 1 preenchido |
| Botão `Salvar compra` vinho | same | `Salvar compra` com fundo `#502A41` |
| Rodapé `Compra editável e excluível depois, sem bloqueio` | differs | Esse rodapé não aparece |
| Fundo creme, cartão branco, fio claro | same | Scaffold `#F6F1E7`; cartões brancos com fio `#E6DFE0` |
| O que cabe na janela de 390 px | differs | A página rola; totais e Salvar compra ficam abaixo da dobra no cenário 1 preenchido; a barra inferior permanece |

### Captura `wireframe-tela-venda.png` (telefone a 390 px)

Diferenças aprovadas, não contadas: Qtd Dourado e Qtd Prateado na mesma peça; sete formas, desconto e Taxa aplicada; `Salvar e abrir a próxima`; data editável; Resumo do dia; − / +; Crédito à vista e taxa 3,36 na venda nova.

| O que a captura desenha | Marca | O que a tela mostrou |
| --- | --- | --- |
| Título `Nova venda` | same | `Nova venda` |
| `Resumo do dia` | same (aprovado) | `Resumo do dia` |
| Data da venda `23/12/26` | same (aprovado como data editável) | Campo `2026-12-23` |
| `Peça 1` / `Peça 2` e `remover` | same | `Peça 1`, `Peça 2`, `remover` com duas peças |
| Seletor `Peça (tipo + valor de compra)` `Brinco · R$ 3,00` e `Pulseira · R$ 4,50` | same | Os mesmos textos depois da escolha |
| Rádios Acabamento Dourado / Prateado | same (aprovado) | Os dois acabamentos na mesma peça, com − / + |
| Faixa `Dourado: tinha 90 · vendendo 2 · Restam 88 em estoque` | same | `Dourado: tinha 92 · vendendo 2 · Restam 90` no livro montado para o inventário; o formato tinha / vendendo / Restam está presente |
| Campo `Quantidade` numérico | differs | Sem campo digitável; quantidade só no − / + |
| `Valor de venda unitário (R$)` `8,00` e `15,00` | same | Campos `8,00` e `15,00` |
| `Subtotal do item: 2 × R$ 8,00 = R$ 16,00` | same | O mesmo texto |
| `+ Adicionar peça` tracejado | differs | `+ Adicionar peça` como `TextButton`, sem traço |
| Bruto `R$ 31,00`, Desconto `R$ 0,00` | same | Bruto `R$ 31,00`, Desconto `− R$ 0,00` |
| Formas em quatro botões Pix / Dinheiro / Débito / Crédito | same (aprovado) | Lista suspensa com as sete formas; venda nova em Crédito à vista |
| `Líquido` `R$ 31,00` | same (aprovado) | `Você recebe` `R$ 29,96` com taxa 3,36% sobre 31,00 |
| Botão `Registrar venda` | same (aprovado) | `Salvar e abrir a próxima` |
| Rodapé sobre cancelar com motivo | differs | Esse rodapé não aparece |
| Herói de valor da venda | same (protótipo) | `VALOR DA VENDA` `R$ 31,00` e `3 peças selecionadas` |
| Margem por peça | same (critério 38) | `Margem por peça: R$ 5,00` e `R$ 10,50` |
| Antes de escolher a peça, com estoque 10/4 | differs | Dois `Estoque zerado` (probe acima) |
| Fundo, cartões, botão vinho | same | Mesmos tons do tema |
| O que cabe em 390 px | differs | Peças e fechamento em coluna; fechamento e Salvar abaixo da dobra; barra inferior fixa |

### Captura `wireframe-tela-movimentacao.png` (telefone a 390 px, 2ª quinzena)

| O que a captura desenha | Marca | O que a tela mostrou |
| --- | --- | --- |
| Título `Movimentação` | same | `Movimentação` |
| `Editar lista` em botão contornado à direita do título | differs | `Editar lista` como link à esquerda, abaixo do título |
| Cartão Intervalo com 1ª quinzena, 2ª quinzena, Mês inteiro | same | Os três atalhos; 2ª quinzena ativa em 23/12/2026 |
| De / Até `16/12/26` e `31/12/26` | differs | `2026-12-16` e `2026-12-31` |
| Frase `Período ativo` / período livre | differs | A frase do protótipo e da captura não aparece; De/Até permanecem |
| `Ir para o tipo` | same | `Ir para o tipo` |
| Chips `Todos`, `Brinco (2)`, `Pulseira (1)` | differs | `Todos`, `Brinco`, `Pulseira`, sem a contagem de grupos |
| Dica de toque no tipo | differs | A dica da captura não aparece |
| `Movimento das peças` e subtítulo agrupado por tipo + valor | same | Os dois textos |
| Ícone do tipo, `Brinco · R$ 3,00`, `45 vendidas · 200 compradas`, − | same | Ícone, título, subtítulo e − no grupo aberto |
| Tabela Movimento / Dour. / Prat. / Total | same | Os quatro cabeçalhos |
| Brinco R$ 3,00: Vendas 30/15/45, Compras 120/80/200, saldos 90/65/155, valor R$ 600,00 | same | Os mesmos números no livro do cenário |
| Brinco R$ 2,00 aberto com pouca saída | same | 8/4/12, 300/200/500, saldos 292/196/488, `R$ 1.000,00` |
| Faixa com alerta `Pouca saída neste período` | differs | Texto `Pouca saída neste período.` em marrom, sem faixa, sem ícone e sem borda |
| Pulseira recolhida: `18 vendidas · 60 compradas · Saldo hoje: 42` e + | differs | Recolhida mostra `18 vendidas · 60 compradas` e +; `Saldo hoje: 42` só com o grupo aberto |
| Ordem dos grupos: R$ 3,00, depois R$ 2,00, depois Pulseira | differs | `Brinco · R$ 2,00`, depois `Brinco · R$ 3,00`, depois Pulseira (unitário crescente) |
| Depois de apagar a última compra do grupo, saldo negativo visível | differs | `Nenhum grupo neste filtro.` (probe) |
| Fundo, cartão, − / + vinho | same | Tons do tema; − / + em `#502A41` |
| O que cabe em 390 px | differs | Intervalo, chips e o primeiro grupo cabem; os demais grupos pedem rolagem; barra inferior fixa |

## Notes

- A 1080 px a barra superior mostra `Movimentação` por extenso e o fechamento fica à direita da peça.
- Correção com grupo de 10 e venda de 3: probe aceitou 8 (`recusa8=null`) e recusou 11.
- Pix de R$ 10,00: probe devolveu taxa 5 centavos. Compra de 200 peças a 300 centavos: `comprasCentavos=60000`.
- Venda cancelada de 4 peças não baixou o saldo (ficou 9 após compra 10 e venda ativa 1) e não entrou nas líquidas.
- Snapshot de servidor só de `compras` e depois só de `vendas` manteve `jaHouveDescarga` falso; a terceira coleção completou.
- Sombra antiga só com `docs` não reidratou compras.
- Recusa do servidor manteve `v1` visível, aviso `Esta venda não ficou no servidor.` e `cancelada=false`.
- `firestore.rules` continua fechado na conta única; `applicationId` segue `app.damadoouro.dama_do_ouro`; `lib/` não grava nem apaga a coleção `lancamentos`.
- A tela de Custos permanece o arquivo de `f10c3f8`.
- Os campos Investir / Reservar / Retirar nascem vazios e não são preenchidos de novo com a repartição já gravada ao reabrir o Lucro; os valores repartidos usam o que está gravado.
- `aplicarRecusa` grava sempre `Esta venda não ficou no servidor.`, inclusive se o documento recusado for compra ou custo.
- Passo com teto maior que 1 segura a quantidade e não mostra frase; o código anterior fazia o mesmo.
- O overflow do cabeçalho visto nos testes descartáveis veio da marca ausente no pacote de scratch, não do aplicativo com o asset.
- Sem aparelho Android, cor, altura de linha e espaçamento foram lidos no tema, no dump de textos e nas capturas, não em captura de tela do aparelho.

## Must never (caminhos lidos)

Custos intactos; venda acima do saldo no − / + da tela; item sem `loteId`; cancelada fora de estoque e totais; cancelada sem Corrigir; id único com Salvar desligado; `set` sem transação; centavos e half up; cópia local na recusa; regra fechada; tipo com lançamento sem Apagar; tons do tema; livro sem semente; `lancamentos` antigo intocado; repartição pelo lucro real; compra do período multiplicando unitário pela quantidade; correção devolvendo o saldo da venda; descarga só com as três coleções. O furo de revalidação com duas peças iguais e o sumiço do saldo negativo depois de apagar a compra estão nos Findings.
