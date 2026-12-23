# Dama do Ouro: novo modelo de dados

- **Data:** 23/12/26
- **Status:** Decisões fechadas em 23/12/26 — pronto para validação visual final com a Lorena antes de virar demanda na Fábrica Agêntica
- **Origem:** esboço do Elienaldo na conversa de 23/12/26; decisões fechadas pelo Elienaldo em 23/12/26
- **Diagrama:** [modelo-dados-novo.excalidraw](modelo-dados-novo.excalidraw) · [modelo-dados-novo.png](modelo-dados-novo.png)
- **Wireframes:** [Compra (Excalidraw)](wireframe-tela-compra.excalidraw) · [Compra (PNG)](wireframe-tela-compra.png) · [Movimentação (Excalidraw)](wireframe-tela-movimentacao.excalidraw) · [Movimentação (PNG)](wireframe-tela-movimentacao.png) · [Venda (Excalidraw)](wireframe-tela-venda.excalidraw) · [Venda (PNG)](wireframe-tela-venda.png)

## O que muda

O banco continua sendo o Cloud Firestore, com o app Flutter/Android falando direto com ele, offline-first, dinheiro em centavos, taxas em bps e datas em `DataCivil`.

A mudança central é a **identidade do produto**, que passa a ser o **tipo de peça junto com o valor de compra unitário**. Hoje a compra guarda um único valor por categoria e as quantidades de dourado e prateado, sem custo unitário. Com o modelo novo, a mesma compra pode ter 120 brincos a R$ 3,00 e 500 brincos a R$ 2,00, e cada item de venda guarda o valor de compra unitário da peça, o que permite calcular a margem real.

Os lotes (linhas de compra) continuam existindo, mas como **detalhe interno da compra**. O estoque e a venda trabalham com o grupo `(categoriaId, valorCompraUnitarioCentavos, acabamento)`.

Os tipos de peça (categorias) continuam livres e editáveis em `config/catalogo`. Dourado e prateado continuam sendo os dois acabamentos.

**Não há histórico a migrar**, porque a Lorena não usou a versão anterior.

## Decisões fechadas (23/12/26)

1. **Estoque soma por tipo + valor numa linha só.** Compras diferentes com o mesmo tipo de peça e o mesmo valor unitário de compra se somam na mesma linha do estoque. O lote vira detalhe interno da compra.
2. **Venda digita valor unitário.** Na venda, a Lorena informa o valor de venda unitário da peça, e o sistema multiplica pela quantidade (`valorVendaUnitarioCentavos × quantidade`).
3. **Venda abate o saldo geral, sem FIFO.** A venda não amarra lote: abate direto do saldo geral do grupo `(categoriaId, valorCompraUnitarioCentavos, acabamento)`.
4. **Sem bloqueio.** A compra continua editável e excluível livremente. A venda é cancelável com motivo e observação (`cancelada`, `motivoCancelamento`, `observacaoCancelamento`). Venda cancelada some do estoque ativo: não abate saldo nem entra no resultado ativo.
5. **Tela de resultado com duas visões.** Mostra o **Fluxo de caixa** (entradas menos compras e custos do período) e o **Lucro real por venda** (vendas líquidas menos custo das peças vendidas menos custos).
6. **Renomear e reformular a tela "Saída" para "Movimentação".** Renomear a aba/menu "Saída" para "Movimentação" (ou abreviação que caiba no menu), mudar o título da tela para "Movimentação" e reformular a tela por completo: hoje ela assume categorias fixas de peça (quatro tipos); no modelo novo, os tipos de peça vêm do cadastro dinâmico (seletor com busca na compra, gerenciado em Movimentação → Editar lista, conforme decisão 8), então a exibição passa a agrupar pelas peças cadastradas dinamicamente, mantendo o filtro de datas e as colunas Dourado, Prateado e Total com vendas, compras e saldo.
7. **Reformular por completo a tela de compra (lançamento de lote).** Hoje a tela de compra é fixa por tipos específicos de peça; no modelo novo, o tipo de peça deixa de ser fixo e usa seletor com busca sobre os tipos cadastrados (criando novo só se não encontrar, conforme decisão 8), permitindo informar tipo, valor unitário e quantidades de dourado, prateado e total por linha de lote (inclusive várias linhas do mesmo tipo com valores unitários diferentes na mesma compra).
8. **Tipo de peça na compra usa seletor com busca (não texto livre).** Na tela de compra, o campo tipo de peça deixa de ser texto livre e vira um seletor com busca sobre a lista de tipos cadastrados, só permitindo criar um tipo novo quando não encontrar na lista. A diferenciação no estoque continua sendo tipo de peça + valor unitário + acabamento. O cadastro de tipos (criar, renomear, apagar) reutiliza o botão "Editar lista" já existente na tela de Movimentação, e a tela de compra consome essa lista.
9. **Índice de tipos de peça no topo da tela de Movimentação.** A tela de Movimentação ganha um índice/filtro no topo listando os tipos de peça presentes, com a opção "Todos" para ver tudo e seleção por tipo de peça para filtrar ou pular direto ao grupo correspondente, evitando rolagem excessiva quando houver muitos tipos cadastrados.

## Estrutura proposta

### `compras/{id}`
| Campo | Significado |
|---|---|
| `data` | data da compra |
| `linhas[]` | os lotes da compra, como detalhe interno |

Cada linha (`linhas[]`):
| Campo | Significado |
|---|---|
| `categoriaId` | tipo de peça (vem de `config/catalogo`, livre) |
| `valorUnitarioCentavos` | valor de compra por peça |
| `qtdDourado` | quantidade dourada |
| `qtdPrateado` | quantidade prateada |
| `qtdTotal` | total do lote (dourado + prateado) |

A compra pode ser editada e excluída livremente, sem bloqueio.

### `vendas/{id}`
| Campo | Significado |
|---|---|
| `data` | data da venda |
| `brutoCentavos` | total bruto (soma de `valorVendaUnitarioCentavos × quantidade` dos itens) |
| `descontoCentavos` | desconto |
| `forma` | forma de pagamento |
| `taxaBps`, `taxaCentavos` | taxa e valor da taxa |
| `liquidoCentavos` | valor líquido |
| `cancelada` | verdadeiro quando a venda foi cancelada |
| `motivoCancelamento` | motivo do cancelamento |
| `observacaoCancelamento` | observação do cancelamento |
| `itens[]` | peças vendidas |

Cada item (`itens[]`):
| Campo | Significado |
|---|---|
| `categoriaId` | tipo de peça escolhido |
| `valorCompraUnitarioCentavos` | valor de compra unitário escolhido |
| `acabamento` | dourado ou prateado |
| `quantidade` | quantidade vendida |
| `valorVendaUnitarioCentavos` | valor de venda unitário digitado pela Lorena |

O item **não tem `loteId`**. O grupo `(categoriaId, valorCompraUnitarioCentavos, acabamento)` identifica de qual saldo a peça sai.

### Estoque agregado (calculado, não gravado)
Compras menos vendas ativas (canceladas não contam), numa linha só por tipo de peça + valor de compra unitário, com o saldo separado por acabamento: grupo `(categoriaId, valorCompraUnitarioCentavos, acabamento)`. Compras diferentes com o mesmo tipo e o mesmo valor unitário se somam. Sem FIFO. É dessa visão que a venda lista as peças disponíveis.

### Resultado (calculado, duas visões)
- **Fluxo de caixa (período):** entradas das vendas − compras do período − custos do período.
- **Lucro real por venda (período):** vendas líquidas − custo das peças vendidas − custos.
- **Por peça:** valor de venda unitário − valor de compra unitário.
- As duas visões consideram só as vendas ativas.

### Sem mudança
- `custos/{id}`: `data`, `tipoDespesaId`, `valorCentavos`.
- `config/catalogo` (tipos de peça livres e editáveis), `config/reparticao` (investir, reservar, retirar) e `config/versao`.

## Exemplo prático

Compra de 23/12, mesma compra:
- 120 brincos a R$ 3,00 (Lote A)
- 500 brincos a R$ 2,00 (Lote B)

Na venda, a Lorena escolhe "Brinco R$ 3,00 · Dourado", quantidade 2, e digita o valor de venda unitário: R$ 8,00. O sistema calcula 2 × R$ 8,00 = R$ 16,00. A margem por peça é R$ 8,00 − R$ 3,00 = R$ 5,00.

Se outra compra também trouxer brincos a R$ 3,00, eles entram na mesma linha "Brinco · R$ 3,00" do estoque.

## Pontos em aberto

Nenhum. Os pontos levantados na proposta foram fechados em 23/12/26 (ver "Decisões fechadas").

## Próximo passo

Validação visual final do diagrama com a Lorena. Depois, transformar em demanda para a Fábrica Agêntica.
