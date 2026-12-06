# Dama do Ouro — matriz de objeções

- **Feature:** `feat-dama-do-ouro-research`
- **Fase:** RESEARCH
- **Data:** 2026-12-06
- **Papel deste texto:** advogado do diabo. As decisões das cinco rodadas ficam de pé. Cada objeção diz onde a decisão pode falhar na feira.

A entrevista está encerrada. Esta matriz não abre pergunta nova.

## 1. Ela avalia modelo, e o app mostra categoria

**Decisão.** Nesta versão não há modelo. A saída mostra, por categoria, quantidade vendida, quantidade comprada e valor investido.

**Objeção.** A frase dela foi que avalia o modelo que não saiu, nunca a categoria. Brincos podem vender bem enquanto um modelo de brinco encalha. A tela responde uma pergunta que ela disse que não faz.

**Efeito.** Ela pode achar o app inútil justo na leitura "o que não vende bem", que era um dos motivos do app.

**Fica assim.** Risco aceito para a primeira versão. Modelo fica para uma decisão futura, fora desta pesquisa.

## 2. Quantidade por categoria parece estoque e não é

**Decisão.** A compra guarda quantidade por categoria. A venda guarda quantidade por categoria. A tela põe as duas lado a lado, no período.

**Objeção.** Vender 40 brincos e comprar 10 no mesmo período não significa que faltam 30, nem o contrário. As peças vendidas podem ter sido compradas no mês anterior. A tela não guarda saldo.

**Efeito.** Uma leitura apressada vira "encalhou" ou "acabou" sem ser verdade.

**Fica assim.** A tela é do período, não é estoque. O cenário visual precisa deixar isso legível. Não há saldo de peças.

## 3. A compra grande zera o que ela pode tirar

**Decisão.** A compra entra inteira no período em que foi paga. Com lucro zero ou negativo, investir, reservar e tirar ficam em zero, com um aviso.

**Objeção.** Uma compra de 2.500 numa quinzena de 3.000 vendidos deixa o resultado baixo, mesmo que as peças se vendam nas semanas seguintes. O app parece dizer que o negócio foi mal.

**Efeito.** Ela pode desconfiar do número, ou deixar de tirar dinheiro que a casa precisa, porque a tela zerou.

**Fica assim.** Visão de caixa, escolhida de propósito. A compra aparece separada das despesas, para o tombo ter explicação. Não há margem estimada por peça.

## 4. A taxa não é a taxa que a maquininha cobra

**Decisão.** A taxa incide sobre o valor cheio, antes do desconto. Em 100 reais, com 10% de desconto e taxa de 5%, a taxa é 5 e o líquido é 85. Essa leitura não foi contestada.

**Objeção.** Se a cliente paga 90 na maquininha, a taxa real incide sobre 90. O app guarda 5, e a maquininha cobra algo perto de 4,50. Os dois líquidos não batem.

**Efeito.** No fim do dia o app e o extrato da maquininha divergem. A divergência pequena, repetida, vira desconfiança.

**Fica assim.** A conta do app é a que foi respondida: taxa sobre o valor cheio. O cenário da venda mostra essa conta por extenso, para a Lorena ver o número antes de aceitar.

## 5. Dois celulares sem internet podem se atropelar

**Decisão.** Os dois lançam, cada um no seu celular. Cada atendimento fica no celular de quem lançou. Se os dois mudarem o mesmo registro sem internet, fica o último que sincronizar. Não há aviso para escolher.

**Objeção.** O desconto do dia, uma taxa ou um lançamento corrigido nos dois aparelhos sem sinal perde uma das versões em silêncio. Ninguém vê o que sumiu. Não há histórico.

**Efeito.** Um desconto de feira ligado num celular pode ser apagado pelo outro. Uma correção some.

**Fica assim.** Risco aceito. Vendas novas, cada uma no seu celular, não se atropelam. O perigo é editar o mesmo registro nos dois ao mesmo tempo, offline.

## 6. A mesma cliente pode entrar duas vezes

**Decisão.** Os dois não lançam a mesma cliente. Isso é combinado entre eles, não é uma trava do app.

**Objeção.** Na feira, os dois podem registrar o mesmo atendimento sem perceber. O app soma os dois. Não há nome de cliente para perceber a repetição.

**Efeito.** O dia fica inflado. O lucro e o "quanto tirar" sobem sem o dinheiro ter entrado duas vezes.

**Fica assim.** A proteção é o combinado. O app não detecta duplicata.

## 7. Sem sinal, sair da conta trava a feira

**Decisão.** O app fica instalado e abre sem internet. Cada celular entra uma vez, com internet e o link. Na feira abre direto na venda, sem link e sem PIN. A Q2 da rodada 4 fica resolvida por essa leitura.

**Objeção.** "Abrir o app" e "entrar de novo" foram tratados como a mesma coisa na resposta literal. Se alguém sair da conta, desinstalar ou limpar os dados no meio da feira, o link exige internet. Aí ela não entra.

**Efeito.** Um toque em "sair" no dia de feira, sem sinal, impede novos lançamentos até a internet voltar.

**Fica assim.** Não há botão de sair no caminho da venda. O primeiro acesso é em casa, com sinal. O risco resta só se os dados do app forem apagados.

## 8. Apagar não tem volta

**Decisão.** Os dois podem corrigir e apagar qualquer lançamento. Esta versão não guarda histórico.

**Objeção.** Um apagamento de um dia inteiro some. Não dá para saber quem apagou nem o que havia antes.

**Efeito.** Um engano na pressa da feira não se reconstrói pelo app.

**Fica assim.** Risco aceito. São duas pessoas. A correção é lançar de novo.

## 9. O custo fixo cai todo numa quinzena

**Decisão.** Ela lança os custos fixos todo mês, à mão. O valor entra inteiro no dia do lançamento. Não se divide metade em cada quinzena.

**Objeção.** Aluguel, telefone ou taxa lançados no dia 20 aparecem só na segunda quinzena. A primeira parece mais lucrativa do que o mês é.

**Efeito.** "Quanto tirar" muda conforme o dia em que ela lembra de lançar, não conforme o mês.

**Fica assim.** Escolha dela. O mês, somando as duas quinzenas, fica certo. A quinzena isolada oscila.

## 10. A primeira versão não entra no iPhone

**Decisão.** A primeira resposta pedia iPhone desde a primeira versão. Depois do custo da conta Apple, ficou: sem conta Apple, iPhone para depois, primeira versão só Android. O código Flutter segue pronto para iOS.

**Objeção.** Se o celular com que ela vende for iPhone, o app da feira não está na mão dela. O Android do Elienaldo não substitui o caixa da feira.

**Efeito.** A versão sai e a pessoa que lança na feira não instala.

**Fica assim.** Decisão de custo, já tomada. Vale confirmar, na validação dos cenários, que o aparelho da feira é Android. Isso não reabre a pesquisa; só evita construir para o aparelho errado.
