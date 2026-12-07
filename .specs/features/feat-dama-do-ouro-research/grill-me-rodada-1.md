# Dama do Ouro — grill-me, rodada 1

- **Feature:** `feat-dama-do-ouro-research`
- **Fase:** RESEARCH
- **Status:** respondida por Elienaldo, via Arquiteto, em 2026-12-06. A
  Q11 abriu uma tensão que segue para a rodada 2.
- **Data:** 2026-12-06
- **Método:** skill `grill-me` (que chama a skill `grilling`), adaptada para resposta assíncrona

## Como responder

Responda pelo número da pergunta. Exemplo: "Q1 sim; Q2 não, porque...; Q3 a opção B".

- Cada pergunta foi escrita de modo que **"sim" aceita a sugestão**.
- A sugestão (➡️) é só uma **recomendação**. Vale o texto da resposta, não a sugestão inteira.
- "Não sei" é uma resposta válida. A pergunta volta na próxima rodada com
  mais contexto.
- A linha **Quem responde** indica quem conhece melhor o assunto.

## Base usada

O texto base é o `CONTEXT.md` da raiz, com duas correções informadas pelo
Arquiteto, que valem sobre a versão do remoto:

- O valor de compra varia de **200 a 5000** (não de 2 a 300).
- Compras por lote: o registro guarda o **valor total investido em novas
  peças, dividido por categoria**, sem quantidade detalhada.

## Fatos já verificados

Estes fatos não precisam de resposta. Eles embasam as sugestões.

- O Firestore (Firebase) funciona sem internet no Android e no iOS, já
  ligado de fábrica. Ele guarda os lançamentos no celular e envia quando a
  conexão volta.
- O cliente Flutter do Supabase não traz cache sem internet. Para isso é
  preciso montar uma camada local (SQLite) e uma fila de envio.
- No plano gratuito, o Supabase pausa o projeto após uma semana com pouca
  atividade. Os dados ficam guardados, mas é preciso reativar o projeto.
- O Firebase App Distribution instala APK no Android sem loja e sem conta
  paga. No iPhone, exige conta paga de desenvolvedor Apple e o cadastro de
  cada aparelho.
- Cada versão enviada ao App Distribution fica disponível por 150 dias. O
  app já instalado continua funcionando depois desse prazo.

---

❓ **Q1** - **Uma venda = um atendimento**: Cada lançamento de venda deve
ser um atendimento (uma cliente, um pagamento), e o total do dia sai da soma
desses lançamentos?

A alternativa é lançar um resumo único no fim do dia ("hoje vendi 800 reais,
20 brincos, 5 anéis"). O resumo é mais rápido, mas não combina com venda
parcelada nem com desconto, que mudam de uma cliente para outra.

Quem responde: Lorena.

➡️ Sugestão: sim. Cada atendimento é um lançamento com valor, peças por
categoria (toques), forma de pagamento e desconto opcional. O app soma tudo
no dia, na quinzena e no mês.

✅ **Resposta (Elienaldo):** "sim, um lançamento por atendimento."

---

❓ **Q2** - **Feira sem internet**: O app deve funcionar sem internet na
feira e enviar os dados sozinho quando o sinal voltar?

Responda também: nas feiras, o sinal do celular costuma ser ruim ou
inexistente?

Quem responde: Lorena.

➡️ Sugestão: sim. O app funciona sem internet, guarda tudo no celular e
sincroniza depois, sem a usuária precisar fazer nada.

✅ **Resposta (Elienaldo):** "sim, funciona sem internet; o sinal nas feiras
costuma ser bom."

---

❓ **Q3** - **Quem é quem**: Os papéis podem ser estes?

- **Administrador** (Lorena e Elienaldo): lança, corrige, apaga e vê tudo.
- **Consulta**: só vê os relatórios (totais da quinzena e do mês, saída por
  categoria) e não lança nem altera nada.

Responda também: quem são os usuários de consulta (quantos, e quem), e se
eles podem ver o lucro e quanto a dona pode tirar.

Quem responde: Lorena e Elienaldo.

➡️ Sugestão: sim, esses dois papéis. Os usuários de consulta veem os
relatórios, mas **não** veem a linha "quanto pode tirar", que é informação
pessoal da dona.

✅ **Resposta (Elienaldo):** "por enquanto só nós dois (Lorena e
Elienaldo), sem usuários de consulta."

---

❓ **Q4** - **Firebase em vez de Supabase**: Podemos fechar Firebase
(Firebase Auth + Firestore)?

Motivos da sugestão:

- funciona sem internet de fábrica (ver Q2);
- usa o mesmo projeto do Firebase App Distribution, já escolhido para
  instalar o app;
- não tem a pausa por inatividade do plano gratuito do Supabase;
- o volume de dados é pequeno e cabe com folga no plano gratuito.

O ponto a favor do Supabase seria fazer relatórios com SQL. Com poucos
lançamentos por dia, o app consegue calcular os totais no próprio celular.

A sugestão vale para qualquer resposta da Q2. Se não houver problema de
internet, o Firebase continua sendo a opção mais simples.

Quem responde: Elienaldo.

➡️ Sugestão: sim, Firebase. Login com e-mail e senha, e o papel de cada
pessoa guardado no banco.

✅ **Resposta (Elienaldo):** "Firebase (decidido após explicação das
vantagens: offline nativo, mesmo projeto do App Distribution, sem pausa do
plano grátis)."

---

❓ **Q5** - **Só Android no começo**: A primeira versão pode ser só para
Android?

O `CONTEXT.md` fala em Android e iOS, mas a instalação por link, sem conta
paga, só funciona no Android. Para iPhone seria preciso conta paga da Apple
e cadastrar cada aparelho.

Responda também: alguém que vai usar o app tem iPhone?

Quem responde: Elienaldo e Lorena.

➡️ Sugestão: sim. O código Flutter continua pronto para iOS, mas a primeira
entrega é só Android, por APK assinado e distribuído pelo Firebase App
Distribution.

✅ **Resposta (Elienaldo):** na primeira resposta disse "precisa de iPhone
desde a primeira versão"; informado do custo da conta paga Apple, decidiu:
"sem conta da Apple, iPhone fica para depois. Primeira versão só Android;
código Flutter segue pronto para iOS."

---

❓ **Q6** - **Compra de lote no lucro**: A compra de lote deve entrar como
saída de dinheiro no período em que foi paga?

Exemplo: em uma quinzena ela vende 3.000 reais e compra um lote de 2.500
reais. O resultado da quinzena fica baixo, mesmo que as peças sejam
vendidas nas semanas seguintes.

A alternativa é estimar o custo das peças vendidas por uma margem fixa (por
exemplo, "compro a 1 e vendo a 3"). Isso suaviza o lucro, mas é uma
estimativa e exige definir essa margem.

Quem responde: Lorena.

➡️ Sugestão: sim, entra no período em que foi paga (visão de caixa). É a
conta mais simples e honesta sem cadastro de peças. O relatório mostra a
compra separada das despesas, para ficar claro por que o resultado caiu.

✅ **Resposta (Elienaldo):** "sim, compra de lote conta no período em que foi paga."

---

❓ **Q7** - **Divisão do lucro por percentuais**: "Quanto investir em novas
compras", "quanto reservar para o caixa" e "quanto pode tirar" podem sair de
três percentuais fixos sobre o lucro líquido, que ela mesma edita?

Exemplo apenas ilustrativo, não é sugestão de valor: 50% investir, 20%
reservar, 30% tirar.

A base desses percentuais (o lucro líquido) depende da resposta da Q6. A
regra dos percentuais em si pode ser decidida agora.

Responda também: ela já usa alguma regra de divisão hoje? Se usa, quais são
os percentuais?

Quem responde: Lorena.

➡️ Sugestão: sim, três percentuais editáveis que somam 100%. Se o lucro do
período for zero ou negativo, os três valores aparecem como zero, com um
aviso.

✅ **Resposta (Elienaldo):** "sim, três percentuais editáveis."

---

❓ **Q8** - **Taxa por forma de pagamento**: Cada forma de pagamento pode ter
a sua própria taxa, cadastrada uma vez e editável?

O `CONTEXT.md` fala só da taxa do parcelado, mas na maquininha o débito e o
crédito à vista também costumam ter taxa, e 2x e 3x costumam ter taxas
diferentes.

Lista sugerida: dinheiro, Pix, débito, crédito à vista, crédito 2x e crédito
3x.

Quem responde: Lorena.

➡️ Sugestão: sim. Dinheiro e Pix começam com 0%, as demais com a taxa da
maquininha dela. Na venda, ela toca na forma de pagamento e o app mostra o
valor líquido na hora.

✅ **Resposta (Elienaldo):** "sim, cada forma de pagamento com sua taxa."

---

❓ **Q9** - **Custos fixos lançados sozinhos**: Os custos fixos (os que se
repetem todo mês com o mesmo valor) podem ser lançados automaticamente todo
mês, sem ela digitar de novo?

Os custos variáveis (frete, material, taxa de feira, embalagem) continuam
lançados na hora, com valor.

Quem responde: Lorena.

➡️ Sugestão: sim. O custo fixo é cadastrado uma vez, com valor mensal. Na
visão de 15 dias, metade do valor aparece em cada quinzena.

✅ **Resposta (Elienaldo):** "não; ela lança os custos fixos todo mês."

---

❓ **Q10** - **Parcelado conta no dia da venda**: A venda parcelada pode
entrar inteira, já líquida da taxa, no dia da venda?

A alternativa é registrar cada parcela no mês em que o dinheiro cai na
conta. É mais fiel ao caixa, mas complica o lançamento e os relatórios.

Responda também: a maquininha dela antecipa o valor (paga tudo de uma vez)
ou paga parcela a parcela?

Quem responde: Lorena.

➡️ Sugestão: sim, entra inteira no dia da venda, já com a taxa descontada.

✅ **Resposta (Elienaldo):** "sim; a maquininha adianta o valor todo."

---

❓ **Q11** - **Saída por categoria em peças**: A leitura "o que não vende
bem" pode ser feita pela **quantidade de peças vendidas** por categoria,
lado a lado com o **valor investido** em compras daquela categoria no mesmo
período?

Como a venda guarda só o valor total e as peças por categoria (sem preço por
peça), o app não consegue dizer quanto dinheiro cada categoria rendeu.

Quem responde: Lorena.

➡️ Sugestão: sim. Ranking de peças vendidas por categoria no período, com o
valor investido em cada categoria ao lado. A categoria que recebeu muito
investimento e vendeu poucas peças fica destacada.

✅ **Resposta (Elienaldo):** "Normalmente ela avalia por modelo específico que não teve boa saída, nunca por categoria."

Nota: esta resposta não fecha a pergunta. Ela tensiona com "sem cadastro peça a peça". Segue para a rodada 2, sem decisão.

---

❓ **Q12** - **Quinzena pelo calendário**: A visão de 15 dias pode seguir o
calendário (do dia 1 ao 15, e do dia 16 ao fim do mês)?

A alternativa são os "últimos 15 dias", contados a partir de hoje.

Quem responde: Lorena.

➡️ Sugestão: sim, 1 a 15 e 16 ao fim do mês. Assim as duas quinzenas somam
exatamente o mês.

✅ **Resposta (Elienaldo):** "sim, 1 a 15 e 16 ao fim do mês."

---

## Ficam para as próximas rodadas

Estes temas dependem das respostas acima e não foram perguntados agora:

- telas e fluxo de lançamento (dependem de Q1, Q2, Q8 e Q10);
- estrutura de dados detalhada (depende de Q1, Q4, Q6 e Q9);
- regras de permissão no banco (dependem de Q3 e Q4);
- correção e exclusão de lançamentos, e histórico de alterações;
- desconto padrão por feira, como atalho para não digitar em cada venda;
- importação de dados antigos (caderno ou planilha);
- cadastro de testadores e atualização do APK.

A rodada 2 pergunta a tensão da Q11 e o que já dá para responder sem
depender dela. O que depende dessa resposta continua em aberto.
