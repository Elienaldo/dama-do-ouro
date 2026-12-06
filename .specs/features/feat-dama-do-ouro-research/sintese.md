# Dama do Ouro — síntese

- **Feature:** `feat-dama-do-ouro-research`
- **Fase:** RESEARCH
- **Data:** 2026-12-06
- **Estado:** entrevista encerrada. Este texto junta as respostas literais das cinco rodadas e a leitura do Arquiteto na rodada 5.

Onde uma sugestão ia além da frase respondida, vale a frase e o que as rodadas seguintes confirmaram. Os números de taxa da maquininha e os três percentuais não foram informados: ela os cadastra no app.

## Ajustes de 2026-12-06

Decisões da Lorena, via Elienaldo, depois dos cenários e antes da validação. O que mudou em relação às cinco rodadas:

- Passa a haver saldo de estoque por categoria. A conta é comprado menos vendido, acumulada, e começa do zero, como na rodada 2 Q8. Na venda, o saldo fica ao lado da categoria e diminui conforme a quantidade vendida é digitada.
- Na quinzena e na saída, dá para consultar qualquer intervalo, com data inicial e final, além das quinzenas do calendário.
- Cada categoria tem versão dourada e prateada: brinco dourado, brinco prateado, e o mesmo para braceletes, correntes e anéis. Vale na venda, na compra do lote e no saldo.
- A organização é a dos quatro tipos. Na venda, cada linha tem dois contadores lado a lado, D e P, sem abas. Na saída e no saldo, aparece o total do tipo e, logo abaixo, a quebra dourado/prateado.
- Na lista inicial de custos entram Transporte e Alimentação. Transporte é o Uber ou 99 do dia, para levar a mercadoria à feira e voltar: só o tipo, sem integração com esses aplicativos. A ordem do lançamento passa a ser tipo, depois a data, e o valor por último.

O que isso substitui: a saída deixa de ser só “quantidade do período, sem saldo”. Corrigir ou apagar uma quantidade refaz o saldo, porque o saldo é essa conta.

Respostas de Elienaldo, no mesmo dia, às duas dúvidas que tinham ficado abertas:

- Valor da compra: "Um valor só por tipo". Dourado e prateado levam só a quantidade. Não há valor por material.
- Saldo em período antigo: "Ela precisa do saldo do dia final e o saldo atual". Na saída, duas colunas: o saldo na data final do período e o saldo de hoje. As duas têm o total do tipo e a quebra dourado/prateado.

## O que é

App de celular para a Lorena lançar, na hora da feira, o valor da venda e as peças por categoria. O app soma o período, tira a taxa e o desconto, e mostra quanto investir, quanto reservar e quanto tirar.

Não há loja. A venda é em feira e avulsa. As peças giram rápido. Uma compra pode trazer centenas de peças de uma vez, na faixa de 200 a 5.000 reais. Cadastrar peça por peça não cabe no tempo dela.

Quem usa, nesta versão: Lorena e Elienaldo. Os dois lançam, corrigem e apagam. Não há usuário de consulta.

## Esta versão

- Android, instalado por APK. O código é Flutter e fica pronto para iOS, sem conta Apple e sem iPhone nesta entrega.
- Firebase: login, banco Firestore e App Distribution no mesmo projeto.
- Funciona sem internet depois do primeiro acesso. O celular guarda e envia quando o sinal volta. Nas feiras o sinal costuma ser bom.
- Começa do zero no dia em que ela passar a usar. Sem caderno e sem planilha antiga.

## Fica de fora

- Modelo específico. Dourado e prateado não substituem o modelo. Ela segue avaliando modelo do jeito de hoje, fora do app.
- Peças que já estavam na mala antes do app. O saldo começa do zero.
- iPhone, conta Apple e loja paga.
- PIN, senha e novo login no meio da feira.
- Histórico de quem alterou ou apagou.
- Importação de dados antigos.
- Usuários que só consultam.
- Aviso de versão que trava o app, e conta Google para esse aviso.

## Login e os dois celulares

O app fica instalado no celular. Cada aparelho entra uma vez, em casa, com internet: um link chega no e-mail e é aberto nesse mesmo celular. Não há senha.

Na feira o app abre direto numa venda nova, com ou sem sinal, sem pedir o link e sem PIN. Uma hora sem sinal não desloga. Sair da conta, desinstalar ou apagar os dados do app exige internet para entrar de novo. A Q2 da rodada 4 fica resolvida assim.

Os dois lançam, cada um no seu celular. Cada atendimento é lançado num celular só. Se os dois mudarem o mesmo registro sem internet, fica o último que sincronizar. Não há aviso para escolher a versão.

Só o e-mail da Lorena e o do Elienaldo entram.

## Venda

Um lançamento é um atendimento. O total do dia é a soma desses lançamentos.

A venda guarda:

- o valor
- a quantidade em cada categoria, separada em dourado e prateado, por toques
- a forma de pagamento
- o desconto

Não guarda nome de cliente nem observação.

Ao lado de cada categoria, a venda mostra o saldo atual. São quatro linhas, sem abas: em cada uma, o contador D e o contador P lado a lado. O saldo do tipo diminui na hora, e logo abaixo dele aparecem o saldo dourado e o prateado.

Ao abrir o app, os dois caem numa venda nova. O resumo do dia fica a um toque. Depois de salvar, o app abre outra venda em branco.

No dia de feira, um desconto padrão já vem preenchido. Dá para mudar o desconto só naquela venda.

A venda à vista ou em 2x ou 3x entra inteira no dia, já líquida. A maquininha adianta o valor todo. Não se lança parcela por mês.

## Compra

A compra guarda a data e, por categoria, um valor só do tipo e a quantidade separada em dourado e prateado. Sem modelo e sem observação. D e P não têm valor próprio.

Ela entra inteira no período em que foi paga. Aparece separada das despesas, para explicar quando o resultado cai.

## Custo

O custo guarda o tipo, a data e o valor, nessa ordem. Sem observação.

Os custos fixos ela lança à mão, todo mês. O valor cai inteiro no dia do lançamento, sem dividir metade em cada quinzena. Os demais tipos também são lançados na hora, com valor.

A lista inicial, editável, é: frete, material, taxa de feira, embalagem, transporte e alimentação. Transporte é o Uber ou 99 do dia, ida e volta da feira. O app só oferece o tipo; não se liga a esses aplicativos.

## A conta

O desconto pode ser percentual ou valor fixo. O app converte um no outro. Guarda o bruto, o desconto e o líquido.

A taxa da forma de pagamento incide sobre o valor cheio, antes do desconto.

Exemplo fechado, não contestado: venda de 100 reais, desconto de 10% e taxa de 5%.

- bruto: 100
- desconto: 10
- taxa: 5, porque 5% de 100
- líquido: 85

Dinheiro e Pix começam com taxa zero. As outras formas usam a taxa que ela cadastrar. Os números da maquininha ainda não foram informados.

O lucro do período é a soma dos líquidos, menos os custos lançados no período, menos as compras pagas no período.

Os três percentuais (investir, reservar, tirar) são editáveis, somam 100% e aplicam-se a esse lucro. Se o lucro é zero ou negativo, os três ficam em zero, com um aviso. Os percentuais iniciais ela escolhe no app; não há número combinado.

## Períodos

A quinzena é o calendário: do dia 1 ao 15, e do dia 16 ao fim do mês. As duas somam o mês. Na quinzena e na saída, ela também consulta um período livre, com data inicial e final.

Em cada quinzena e no mês, o app mostra:

- o total vendido
- o total de despesas
- as compras do período, em separado
- o lucro líquido, já com taxa e desconto
- quanto investir, quanto reservar e quanto tirar

## Saída por categoria

No período escolhido, cada categoria mostra:

- quantidade vendida
- quantidade comprada
- valor investido, um só por tipo
- saldo na data final do período
- saldo de hoje

Os dois saldos são o acumulado comprado menos vendido: um até o fim do intervalo, o outro até hoje. Em cada tipo, o total vem primeiro e a quebra dourado/prateado vem logo abaixo. D e P não repetem o valor investido.

Não mostra quanto dinheiro aquela categoria rendeu. Não há preço por peça.

Categorias iniciais, editáveis: brincos, braceletes, correntes e anéis.

Formas de pagamento iniciais, editáveis: dinheiro, Pix, débito, crédito à vista, crédito 2x e crédito 3x.

## Correção

Os dois podem corrigir e apagar qualquer lançamento. Não há histórico. O que foi apagado se refaz lançando de novo.

## Distribuição

APK assinado com chave própria, enviado pelo Firebase App Distribution. Sem conta paga da Play Store.

Ela fica sabendo da versão nova pelo e-mail do App Distribution e por um aviso pequeno dentro do app. O aviso dá para dispensar, não trava a venda, não pede conta Google e não aparece sem internet. O toque abre o caminho para instalar.

O app já instalado continua abrindo quando o prazo do link de uma versão antiga acaba.

## O que os cenários vão mostrar

Comportamento, para a Lorena reconhecer a feira. O desenho (posição fina, cor final, ordem visual) não foi decidido na entrevista. Os cenários usam o logo oficial e números de exemplo.

1. Venda nova, com a conta de 100, 10% e 5%.
2. Resumo da quinzena, com a compra separada das despesas, percentuais de exemplo e a regra de zerar quando não há lucro.
3. Saída por categoria, com vendido, comprado, valor do tipo, saldo na data final e saldo de hoje, e a quebra dourado/prateado.
4. Compra do lote.
5. Custo do dia.

## Riscos que ficam de pé

Estão na [matriz de objeções](matriz-de-objecoes.md). Os que mais mudam a leitura dela:

- a saída por categoria não aponta o modelo que encalhou; dourado e prateado não resolvem isso
- o saldo começa em zero e ignora as peças que já estavam na mala
- compra grande zera "quanto tirar" naquela quinzena
- a taxa do app pode não bater com o extrato da maquininha
- editar o mesmo registro nos dois celulares, sem sinal, perde uma versão em silêncio
- sair da conta na feira, sem sinal, impede entrar de novo
