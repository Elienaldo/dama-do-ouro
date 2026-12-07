# Dama do Ouro · guia de implementação

A referência aprovada é a primeira versão do site, com a marca do print aplicada ao cabeçalho. Abra index.html no navegador. O pacote contém os arquivos do site e funciona sem instalação.

## Código e dependências

index.html monta a estrutura da aplicação. style.css contém o design system completo e as regras responsivas. app.js renderiza telas e interações. O projeto usa HTML, CSS e JavaScript nativos, ícones SVG e fontes locais. Não requer biblioteca de componentes.

## Tokens e tipografia

| Token CSS | Valor | Aplicação |
|---|---|---|
| --paper | #F6F1E7 | Fundo |
| --ink | #2c252a | Texto principal |
| --muted | #71666a | Informação secundária |
| --wine | #502a41 | Ações |
| --gold | #ad8745 | Acentos e foco |
| --line | #e6dfe0 | Divisórias e cartões |

Corpo em system-ui, 16 px e entrelinha 1,5. Títulos e valores em destaque usam Georgia. Cabeçalho em #30212e. A marca fornecida em dama-do-ouro.png ocupa uma caixa de 50 × 35 px com ajuste proporcional. O padding vertical do cabeçalho é de 17 px no desktop e 13 px em telas de até 740 px. Isso produz barras de 69 px e 61 px.

## Componentes e responsividade

Use o CSS incluído como especificação exata. A classe hero define o painel em degradê com ornamentos. card define as superfícies com bordas. variant, dot e step definem os controles de acabamento e quantidade. No desktop o conteúdo usa duas colunas; até 740 px ele passa a uma coluna com navegação inferior. Os estados de foco, seleção e indisponibilidade estão no CSS, e as transições entre telas estão em app.js.

## Orientação para o Cursor

Use estes arquivos como referência visual e funcional para Venda, Período, Saída, Compra e Custo. Preserve cores, textos, hierarquia, espaçamentos, estados e comportamento responsivo do código fornecido. Use as interações existentes como casos de comparação ao integrar com os dados reais. Compare a barra, os cartões e a navegação nos dois lados do breakpoint de 740 px.
