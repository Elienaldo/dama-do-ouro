# Revisão independente

## Resultado

A revisão comparou as cinco telas com o pacote local correspondente ao site, além do diff das regras de dinheiro, estoque e persistência. Não confirmou regressão nessas regras por leitura. As capturas locais em 390 × 844 e 1080 × 800 mostram a estrutura responsiva, mas não são medições pixel a pixel em aparelho Android.

## Achados e correções

- Ícones de categorias: incorporados os vetores do protótipo.
- Rótulo acessível dos valores de compra: restaurado com o nome da categoria.
- Datas: acrescentado seletor de calendário, mantendo entrada e validação existentes.
- Títulos móveis: ajustados para 31 px.
- Totais de compra e saída: alinhados e destacados como no protótipo.

## Notas

O aplicativo usa dados reais e mantém os recursos e regras que não existem na simulação; os exemplos do site não são carregados. A entrada de data permanece em formato ISO e o calendário segue a localização disponível no aplicativo Flutter.
