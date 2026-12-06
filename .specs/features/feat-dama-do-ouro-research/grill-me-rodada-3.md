# Dama do Ouro — grill-me, rodada 3

- **Feature:** `feat-dama-do-ouro-research`
- **Fase:** RESEARCH
- **Status:** respondida por Elienaldo, via Arquiteto, em 2026-12-06. A Q4 junta valor e quantidade. A Q7 e a Q8 não aceitaram a sugestão. O que elas abrem, e a abertura do app na feira, seguem para a rodada 4.
- **Data:** 2026-12-06
- **Método:** skill `grill-me` (que chama a skill `grilling`), adaptada para resposta assíncrona

## Como responder

Responda pelo número. Exemplo: "Q1 sim; Q2 a segunda opção; Q3 não sei".

- **"Sim" aceita a sugestão.**
- A sugestão (➡️) é só uma **recomendação**. Vale o texto da resposta, não a sugestão inteira.
- "Não sei" é resposta válida.

## O que a rodada 2 já respondeu

Texto literal de Elienaldo, sem completar com a sugestão:

- Q1: "sim, sem modelo nesta versão."
- Q2: "não, a taxa é sobre o valor cheio." A sugestão (taxa sobre o valor com desconto) não foi aceita.
- Q3: "sim, somam 100% e zeram sem lucro."
- Q4: "sim, inteiro no dia do lançamento."
- Q5: "sim, corrigir e apagar, sem histórico."
- Q6: "sim, o desconto do dia já vem preenchido."
- Q7: "os dois lançam, cada um no seu celular." A sugestão (só o celular dela) não foi aceita.
- Q8: "sim, começa do zero."

Leitura da Q2, para não ficar conta escondida: a taxa usa o valor antes do desconto. No exemplo da pergunta (100 reais, desconto de 10%, taxa de 5%), a taxa é 5 reais e o líquido é 85. Esta leitura não foi contestada.

Fato usado na Q1 desta rodada: no Firestore, duas alterações do mesmo registro sem internet se resolvem pela última que chega ao servidor. Vendas diferentes, cada uma criada num celular, não se atropelam.

Fato usado na Q7: no Android, o Firebase Auth guarda o login no celular. O primeiro acesso precisa de internet. Depois, o app reconhece quem entrou mesmo sem sinal.

Fato usado na Q8: o Firebase App Distribution manda e-mail a quem está na lista de teste quando uma versão nova é enviada. O app já instalado continua funcionando.

---

❓ **Q1** - **Dois celulares sem internet**: Os dois lançam, cada um no seu celular, e o app funciona sem internet. Cada atendimento fica no celular de quem lançou, e os dois não lançam a mesma cliente. Se os dois mudarem o mesmo registro sem internet (uma venda, o desconto do dia, uma taxa ou um percentual), fica valendo o último que conseguir enviar. Pode ser assim?

Quem responde: Elienaldo e Lorena.

Opções:

- Sim, cada atendimento em um celular; no mesmo registro, fica o último
- Quero um aviso para escolher qual versão fica
- Sem internet, só um dos dois lança

➡️ Sugestão: sim, cada atendimento em um celular; no mesmo registro, fica o último que sincronizar.

✅ **Resposta (Elienaldo):** "sim, cada atendimento em um celular; no mesmo registro, fica o último"

---

❓ **Q2** - **Campos da venda**: A venda guarda só o valor, as quantidades por categoria, a forma de pagamento e o desconto. Sem nome de cliente e sem observação. Pode ser assim?

Quem responde: Lorena, pelo Elienaldo.

Opções:

- Sim, só esses campos
- Quero uma observação opcional
- Quero o nome da cliente

➡️ Sugestão: sim, só esses campos.

✅ **Resposta (Elienaldo):** "sim, só esses campos"

---

❓ **Q3** - **Tela de saída**: A tela de saída, no período, mostra a quantidade vendida e o valor investido em cada categoria, lado a lado. Pode ser assim?

Quem responde: Lorena, pelo Elienaldo.

Opções:

- Sim, quantidade vendida e valor investido
- Só a quantidade vendida
- Só o valor investido

➡️ Sugestão: sim, os dois lado a lado.

✅ **Resposta (Elienaldo):** "sim, quantidade vendida e valor investido lado a lado"

---

❓ **Q4** - **Campos da compra**: A compra guarda a data e o valor investido em cada categoria, sem quantidade e sem modelo. Pode ser assim?

Quem responde: Lorena, pelo Elienaldo.

Opções:

- Sim, data e valor por categoria
- Quero também uma observação
- Quero quantidade por categoria

➡️ Sugestão: sim, data e valor por categoria.

✅ **Resposta (Elienaldo):** "A + C"

Leitura do Arquiteto, confirmada ao humano: a compra guarda a data e, por categoria, o valor investido e a quantidade; sem modelo. A sugestão (sem quantidade) não foi aceita sozinha.

---

❓ **Q5** - **Próxima venda em branco**: Depois de salvar uma venda, o app já abre outra venda em branco?

Quem responde: Lorena, pelo Elienaldo.

Opções:

- Sim, já abre a próxima
- Não, volta para o resumo do dia
- Não sei

➡️ Sugestão: sim, já abre a próxima.

✅ **Resposta (Elienaldo):** "sim, já abre a próxima"

---

❓ **Q6** - **Listas iniciais**: As listas iniciais servem, e ela pode editar depois? Categorias: brincos, braceletes, correntes e anéis. Pagamentos: dinheiro, Pix, débito, crédito à vista, crédito 2x e crédito 3x.

Quem responde: Lorena, pelo Elienaldo.

Opções:

- Sim, as duas listas servem
- Categorias servem; os pagamentos são outros
- Quero mudar as duas

➡️ Sugestão: sim, as duas listas servem, e ela pode editar.

✅ **Resposta (Elienaldo):** "sim, as duas listas servem, e ela pode editar"

---

❓ **Q7** - **E-mail e senha**: Os dois entram com e-mail e senha?

Quem responde: Elienaldo.

Opções:

- Sim, e-mail e senha
- Link por e-mail, sem senha
- Não sei

➡️ Sugestão: sim, e-mail e senha para os dois.

✅ **Resposta (Elienaldo):** "link por e-mail, sem senha"

Nota: a sugestão não foi aceita. O que esse acesso abre segue para a rodada 4, sem decisão.

---

❓ **Q8** - **Aviso de versão nova**: O e-mail do Firebase App Distribution basta para saber que existe versão nova, sem aviso dentro do app?

Quem responde: Elienaldo e Lorena.

Opções:

- Sim, o e-mail basta
- Quero também um aviso dentro do app
- O Elienaldo avisa por mensagem

➡️ Sugestão: sim, o e-mail basta.

✅ **Resposta (Elienaldo):** "quero também um aviso dentro do app"

Nota: a sugestão não foi aceita. O comportamento do aviso segue para a rodada 4, sem decisão.

---

## Não coube nesta rodada

Não está decidido:

- Ao abrir o app no meio da feira, ela cai direto numa venda nova? Segue na rodada 4.

O desenho das telas (posição, cor, ordem visual) não é pergunta desta fase.
