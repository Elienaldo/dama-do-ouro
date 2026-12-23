# Dama do Ouro — síntese do novo modelo de dados

- **Feature:** `feat-dama-novo-modelo-dados`
- **Fase:** RESEARCH
- **Data:** 2026-12-23
- **Estado:** entrevista encerrada. 11 perguntas respondidas. Nenhuma objeção sem resposta.
- **Cenários visuais:** [cenarios-visuais.html](cenarios-visuais.html)
- **Protótipo clicável:** [prototipo/index.html](prototipo/index.html)
- **Visual da síntese:** [sintese-visual.html](sintese-visual.html)
- **Matriz:** [matriz-de-objecoes.md](matriz-de-objecoes.md)

O protótipo é descartável. Os cenários visuais não são o protótipo. Fundo creme #F6F1E7.

## Resumo

O app continua Flutter, Android, Cloud Firestore offline-first, dinheiro em centavos, taxa em pontos-base e data civil. A identidade da peça passa a ser tipo + valor de compra unitário + acabamento. A compra lança vários lotes, inclusive o mesmo tipo com preços diferentes. O estoque soma esses lotes numa visão calculada. A venda escolhe o grupo, digita o unitário, o sistema multiplica pela quantidade e abate o saldo geral, sem FIFO. A tela Lucro por período mostra Fluxo de caixa e Lucro real por venda.

## Termos

- **Grupo de estoque:** tipo de peça + valor de compra unitário + acabamento. Evitar: lote na venda, SKU.
- **Venda ativa:** venda não cancelada. Evitar: venda apagada.
- **Fluxo de caixa:** vendas líquidas ativas menos compras e custos do período. Evitar: lucro antigo.
- **Lucro real por venda:** vendas líquidas ativas menos custo das peças vendidas menos custos do negócio (frete, embalagem etc.). Evitar: margem da feira.

## Por quê

A compra antiga guardava um valor por categoria, sem custo unitário. A venda não sabia a margem real. A Lorena precisa lançar lote com preço por peça, ver estoque somado e ler caixa e lucro real.

## Decisões travadas

### Q1. Depois de salvar a venda

**Manter Corrigir e Apagar como hoje, e acrescentar o cancelamento.**

| Opção | Experiência | Correção | Risco | Custo de uso |
| --- | --- | --- | --- | --- |
| A. Só cancelar | mixed | good | good | good |
| B. Cancelar e corrigir | good | mixed | mixed | good |
| **C. Corrigir, Apagar e Cancelar** | good | poor | poor | good |

A e B perderam porque o humano manteve o hábito atual e pediu o cancelamento por cima.

### Q2. Entradas do Fluxo de caixa

**Vendas líquidas: bruto menos desconto menos taxa, só de vendas ativas.**

| Opção | Experiência | Correção | Risco | Custo de uso |
| --- | --- | --- | --- | --- |
| **A. Vendas líquidas** | good | good | good | good |
| B. Bruto | mixed | mixed | mixed | good |
| C. Bruto menos desconto, sem taxa | mixed | mixed | mixed | good |

### Q3. Compra editada depois da venda

**Aceitar a edição. Mostrar saldo negativo. Venda nova trata saldo ≤ 0 como estoque zerado.**

| Opção | Experiência | Correção | Risco | Custo de uso |
| --- | --- | --- | --- | --- |
| **A. Aceitar, mostrar negativo, zerar na venda** | mixed | good | mixed | good |
| B. Recalcular vendas antigas | mixed | poor | poor | mixed |
| C. Deixar vender acima do saldo | mixed | poor | poor | good |

### Q4. Onde ficam as ações

**Resumo do dia e lista do Lucro. Venda: Corrigir, Cancelar e Apagar. Compra e custo: Corrigir e Apagar.**

### Q5. Base de investir, reservar e tirar

**Lucro real por venda.**

### Q6. Formas de pagamento

**Manter as 7 formas e as taxas atuais.**

### Q7. Desconto e taxa

**Manter desconto percentual ou fixo, taxa da forma e Taxa aplicada editável.**

### Q8. Desenho do Lucro

**As duas visões na mesma tela, uma abaixo da outra, com a repartição junto do Lucro real.**

### Q9. Motivo do cancelamento

**Opção A com um campo só para motivo e observação.** Texto livre obrigatório. Grava em `motivoCancelamento`. `observacaoCancelamento` fica vazio nesta versão.

### Q10. Onde a venda cancelada aparece

**Continua na lista, marcada, com o motivo, fora dos totais ativos.**

### Q11. Depois de cancelada

**Pode apagar. Não corrige e não descancela. Para mudar, lança de novo.**

## As 9 decisões de 23/12/26

1. Estoque soma por tipo + valor unitário. Lote é detalhe interno da compra.
2. Venda: unitário × quantidade.
3. Venda abate saldo geral, sem FIFO e sem `loteId`.
4. Compra editável e excluível. Venda cancelável com motivo. Cancelada some do estoque e do resultado ativos.
5. Lucro com Fluxo de caixa e Lucro real por venda.
6. Saída vira Movimentação, agrupada pelos tipos cadastrados.
7. Compra reformulada com vários lotes.
8. Tipo na compra é seletor com busca. Cria só se não encontrar. Cadastro em Editar lista.
9. Índice no topo da Movimentação: Todos + chips por tipo.

## Regra permanente desta feature

Preservar todos os elementos, filtros, controles e funcionalidades úteis que já existem no sistema atual, conferidos nas telas de `lib/`. Esta feature só adiciona ou melhora. Não remove o que já existe e funciona.

A tela de Custos não será alterada nesta feature. Ela permanece intacta: mesmos tipos de despesa (Frete, Material, Taxa de feira, Embalagem, Transporte, Alimentação), Editar lista, Data da despesa, Valor (R$), o aviso de que o valor integral entra na quinzena desta data, e Salvar custo.

## Escolhas de rotina

- Menu estreito: Movim. Título da tela: Movimentação.
- Chip de tipo filtra os grupos daquele tipo, como o wireframe.
- Margem por peça = unitário de venda − unitário de compra, sem ratear desconto.
- Coleções: `compras/{id}`, `vendas/{id}`, `custos/{id}`, `config/catalogo`, `config/reparticao`, `config/versao`.
- Sem migração de histórico.
- Custos: tela intacta, igual ao aplicativo atual. Sem alteração de tipos, campos ou layout.
- Tipo com lançamento não se apaga.
- Teto da venda vale no grupo escolhido, com as frases atuais de estoque.

## Fatos verificados

- HEAD de partida: `feat/plataforma-app` em `cd0253f1`.
- App atual: coleção `lancamentos`, compra com valor total por categoria, venda com valor total digitado.
- Menu já diz Lucro e Movimentação; o título da terceira tela ainda diz Saída por categoria.
- Não há wireframe de Lucro. A Q8 fechou o desenho.
- Firestore offline, última escrita vence, cache sem teto: AD-012 e AD-013.

## Telas

- **Compra:** data, lotes com busca de tipo, unitário, dourado, prateado, totais, adicionar lote.
- **Venda:** data da venda pré-preenchida com hoje e editável para lançamento retroativo; várias peças na mesma venda; em cada peça, quantidade de dourado e quantidade de prateado separadas, cada uma limitada ao saldo daquele acabamento; unitário, saldo ao vivo, desconto, taxa, 7 formas, líquido.
- **Movimentação:** atalhos 1ª quinzena, 2ª quinzena e Mês inteiro, mais período livre De/Até, Todos + chips, grupos tipo + preço com o ícone do tipo ao lado do título e o controle − / + no canto para recolher ou abrir o quadro, Dourado/Prateado/Total, saldo final, saldo hoje, valor das compras, Editar lista. Quando o grupo tem pouca saída no período, aparece a faixa de alerta “Pouca saída neste período”, como no wireframe.
- **Lucro:** o mesmo filtro de período do sistema atual (1ª quinzena, 2ª quinzena, Mês inteiro e período livre De/Até, inclusive intervalo maior que a quinzena ou o mês), Fluxo de caixa, Lucro real com “Custo das peças vendidas” e “Custos do negócio (frete, embalagem etc.)”, distribuição editável com Gravar, lista com ações.
- **Custos:** permanece intacta. Mesmos tipos de despesa, mesmos campos e mesmo layout do aplicativo atual.

## Riscos

Os riscos com resposta estão na [matriz](matriz-de-objecoes.md). Os que mais mudam a leitura:

- saldo negativo depois de editar compra
- dois celulares offline
- taxa do app versus extrato
- lucro real versus dinheiro no bolso depois da compra
- um campo só de cancelamento grava só em `motivoCancelamento`

## Adiado

Nada. A entrevista não deixou pergunta adiada.

## Fios abertos

Nenhum. A Q9 fechou com a resposta formal do humano.
