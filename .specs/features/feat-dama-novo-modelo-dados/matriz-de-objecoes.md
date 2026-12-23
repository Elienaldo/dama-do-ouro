# Dama do Ouro — matriz de objeções

- **Feature:** `feat-dama-novo-modelo-dados`
- **Fase:** RESEARCH
- **Data:** 2026-12-23
- **Papel deste texto:** advogado do diabo. Cada objeção tem resposta registrada. Nenhuma segue para a síntese sem resposta.

A entrevista `grill-with-ui` fechou 11 perguntas. As 9 decisões de 23/12/26 continuam de pé. Onde a entrevista mudou o app atual, vale a resposta humana.

## 1. O estoque some o lote e junta preços iguais

**ID:** OBJ-01
**Descrição:** Compras diferentes com o mesmo tipo e o mesmo valor unitário viram uma linha só.
**Porquê:** A decisão 1 apaga o lote da visão de estoque e da venda.
**Causas:** A identidade passou a ser tipo + valor unitário + acabamento.
**Riscos/problemas futuros:** Ela não vê de qual compra saiu a peça. Duas compras no mesmo preço misturam peças de fornecedores diferentes.
**Resposta:** Decisão 1, fechada. O lote fica detalhe interno da compra. A venda não amarra `loteId`.
**Evidências/limites:** `docs/modelo-dados-novo-decisao.md`, decisões 1 e 3. O wireframe de compra mostra a soma 120 + 80 = 200.
**Decisão ou estado:** resolvida
**Motivo:** Decisão de produto já fechada; a entrevista não reabriu.

## 2. Sem FIFO, a margem usa o preço escolhido, não o lote real

**ID:** OBJ-02
**Descrição:** A venda escolhe o grupo tipo + valor de compra e abate o saldo geral.
**Porquê:** Sem FIFO, o custo da peça é o preço do grupo, não o da compra mais antiga.
**Causas:** Decisão 3.
**Riscos/problemas futuros:** Se o mesmo tipo tiver dois preços, ela precisa escolher o preço certo na hora. Um toque errado muda estoque e lucro real.
**Resposta:** A venda lista peças por tipo + valor de compra. O saldo ao vivo mostra o grupo escolhido. Não há FIFO.
**Evidências/limites:** Wireframe de venda: "Brinco · R$ 3,00" e "Pulseira · R$ 4,50". Sem `loteId`.
**Decisão ou estado:** resolvida
**Motivo:** Decisão 3 fechada.

## 3. Compra livre pode deixar saldo negativo

**ID:** OBJ-03
**Descrição:** Editar ou apagar compra depois da venda pode deixar o grupo com menos peças compradas do que vendidas.
**Porquê:** A decisão 4 não bloqueia a compra. A venda já gravou o preço unitário.
**Causas:** Compra editável + venda sem lote.
**Riscos/problemas futuros:** O saldo mente. A venda nova trava num número que não é o da mesa.
**Resposta:** Q3 = A. Aceitar a edição. Mostrar o saldo negativo. Na venda nova, saldo menor ou igual a zero conta como estoque zerado.
**Evidências/limites:** Entrevista, Q3. A regra antiga de não vender acima do estoque continua.
**Decisão ou estado:** resolvida
**Motivo:** Resposta humana em 2026-12-23.

## 4. A venda ainda pode ser corrigida e apagada, além de cancelada

**ID:** OBJ-04
**Descrição:** Três ações na mesma venda: corrigir, cancelar e apagar.
**Porquê:** A decisão 4 falava só em cancelar. O app atual corrige e apaga.
**Causas:** Q1.
**Riscos/problemas futuros:** Apagar some com o rastro. Cancelar e apagar no mesmo dia confundem.
**Resposta:** Q1 = C. Manter Corrigir e Apagar como hoje, e acrescentar o cancelamento.
**Evidências/limites:** Entrevista, Q1. AD-016 continua para o lugar das ações.
**Decisão ou estado:** resolvida
**Motivo:** Resposta humana. A recomendação A não foi aceita.

## 5. Cancelar, corrigir e apagar precisam de um lugar

**ID:** OBJ-05
**Descrição:** Os wireframes novos não desenham a lista de lançamentos.
**Porquê:** Sem lista, a Q1 não tem tela.
**Causas:** Reformulação das telas sem redesenhar o Resumo do dia e a lista do Lucro.
**Riscos/problemas futuros:** Ela não acha a compra de outro dia para editar.
**Resposta:** Q4 = A. Manter no Resumo do dia e na lista do Lucro. Venda: Corrigir, Cancelar e Apagar. Compra e custo: Corrigir e Apagar.
**Evidências/limites:** Entrevista, Q4. App atual em `lib/ui/feira_app.dart` e `lib/ui/periodo_tela.dart`.
**Decisão ou estado:** resolvida
**Motivo:** Resposta humana.

## 6. Venda cancelada some do resultado, mas o rastro precisa aparecer

**ID:** OBJ-06
**Descrição:** A decisão 4 tira a venda cancelada do estoque ativo e do resultado ativo.
**Porquê:** Se ela some da lista, ninguém vê o motivo.
**Causas:** Cancelamento auditável sem tela de histórico.
**Riscos/problemas futuros:** Cancelar vira apagar disfarçado.
**Resposta:** Q10 = A. Continua no Resumo do dia e na lista do Lucro, marcada como cancelada, com o motivo, fora dos totais ativos.
**Evidências/limites:** Entrevista, Q10.
**Decisão ou estado:** resolvida
**Motivo:** Resposta humana.

## 7. Depois de cancelada, a venda ainda pode mudar

**ID:** OBJ-07
**Descrição:** Corrigir uma venda cancelada devolveria peças e dinheiro sem novo lançamento.
**Porquê:** Q1 manteve Corrigir e Apagar.
**Causas:** Três ações coexistindo.
**Riscos/problemas futuros:** Descancelar apaga o sentido do motivo.
**Resposta:** Q11 = A. Pode apagar. Não corrige e não descancela. Para mudar, lança de novo.
**Evidências/limites:** Entrevista, Q11.
**Decisão ou estado:** resolvida
**Motivo:** Resposta humana.

## 8. Motivo e observação em um campo só

**ID:** OBJ-08
**Descrição:** O modelo guarda `motivoCancelamento` e `observacaoCancelamento`. A Q9 pediu um campo só.
**Porquê:** Dois campos atrasam a feira. Um campo só precisa de regra de gravação.
**Causas:** Decisão 4 + Q9.
**Riscos/problemas futuros:** Relatório futuro não separa motivo de observação.
**Resposta:** Q9 texto: "Confirmar Q9: opção A com um campo só para motivo e observação". O campo é obrigatório. O texto grava em `motivoCancelamento`. `observacaoCancelamento` fica vazio nesta versão.
**Evidências/limites:** Entrevista, Q9. Esquema em `docs/modelo-dados-novo-decisao.md`.
**Decisão ou estado:** resolvida
**Motivo:** Resposta humana formal no chat, registrada na sessão.

## 9. Fluxo de caixa e lucro real podem ser lidos como o mesmo número

**ID:** OBJ-09
**Descrição:** Duas visões no Lucro por período.
**Porquê:** Compra grande derruba o caixa e quase não mexe no lucro real.
**Causas:** Decisão 5.
**Riscos/problemas futuros:** Ela tira dinheiro pelo lucro real e o caixa do lote já saiu.
**Resposta:** Q2 = A: fluxo de caixa usa vendas líquidas de vendas ativas, menos compras e custos do período. Q8 = A: as duas visões na mesma tela, uma abaixo da outra. Q5 = B: investir, reservar e tirar usam o Lucro real por venda.
**Evidências/limites:** Entrevista Q2, Q5, Q8. A tela precisa dizer que o lucro real não é o dinheiro que sobrou depois de pagar o lote.
**Decisão ou estado:** resolvida
**Motivo:** Respostas humanas.

## 10. Desconto da venda inteira versus margem por peça

**ID:** OBJ-10
**Descrição:** A margem por peça é valor de venda unitário menos valor de compra unitário. O desconto e a taxa ficam no total da venda.
**Porquê:** Q7 manteve desconto percentual ou fixo e taxa editável.
**Causas:** Desconto no fechamento, preço unitário no item.
**Riscos/problemas futuros:** A soma das margens por peça não bate com o líquido da venda.
**Resposta:** Margem por peça usa os unitários, sem ratear desconto. Lucro real do período usa vendas líquidas menos custo das peças vendidas menos custos do negócio (frete, embalagem etc.). As duas contas convivem e a tela mostra as duas.
**Evidências/limites:** Decisão 5; Q7 = A; wireframe de venda mostra margem estimada sem desconto.
**Decisão ou estado:** resolvida
**Motivo:** Dá para fechar com o repositório e a Q7. Não restou escolha humana.

## 11. Seletor com busca pode travar a compra se o tipo não existir

**ID:** OBJ-11
**Descrição:** O tipo deixa de ser texto livre.
**Porquê:** Na feira o fornecedor traz um tipo novo.
**Causas:** Decisão 8.
**Riscos/problemas futuros:** Ela não lança a compra até cadastrar o tipo.
**Resposta:** Decisão 8. Busca na lista. Só cria tipo novo quando a busca não encontra. Cadastro completo continua em Movimentação → Editar lista. Tipo com lançamento não se apaga (AD-018).
**Evidências/limites:** Decisão 8; `lib/ui/saida_tela.dart` já esconde Apagar quando há lançamento.
**Decisão ou estado:** resolvida
**Motivo:** Decisão fechada + regra ativa do projeto.

## 12. Índice da Movimentação: filtrar ou pular

**ID:** OBJ-12
**Descrição:** A decisão 9 diz "filtrar ou pular".
**Porquê:** As duas ações mudam a rolagem.
**Causas:** Texto da decisão 9.
**Riscos/problemas futuros:** Chip que só rola não reduz a lista.
**Resposta:** O wireframe fecha: "Todos" mostra tudo; tocar no tipo mostra só os grupos daquele tipo.
**Evidências/limites:** `docs/wireframe-tela-movimentacao.png`.
**Decisão ou estado:** resolvida
**Motivo:** Wireframe de validação visual.

## 13. Offline-first com dois celulares

**ID:** OBJ-13
**Descrição:** O saldo é a soma do livro local. Sem internet, cada celular vê só o que já baixou.
**Porquê:** Firestore offline-first, sem transação (AD-013).
**Causas:** Feira com sinal irregular; dois aparelhos.
**Riscos/problemas futuros:** Os dois vendem a última peça. Edição do mesmo documento fica com a última escrita.
**Resposta:** Mantém o desenho atual: grava local com ID estável, confirma depois, última escrita vence. O aviso de primeira descarga continua. Não há pergunta humana nova nesta feature.
**Evidências/limites:** AD-012, AD-013, AD-022; `lib/store/firestore_livro.dart`.
**Decisão ou estado:** resolvida
**Motivo:** Portas já fechadas do app. Risco aceito, igual à pesquisa de 06/12.

## 14. Coleção única `lancamentos` versus coleções novas

**ID:** OBJ-14
**Descrição:** O app grava tudo em `lancamentos/{id}`. O modelo novo propõe `compras`, `vendas` e `custos`.
**Porquê:** Trocar coleção muda regras, sombra local e testes.
**Causas:** Documento de modelo de dados.
**Riscos/problemas futuros:** Migração no meio da feira; regras do Firestore.
**Resposta:** Não há histórico a migrar. A pesquisa adota as coleções do documento: `compras/{id}`, `vendas/{id}`, `custos/{id}`, mais `config/*`. Custo não muda de tela. A troca é de persistência.
**Evidências/limites:** `docs/modelo-dados-novo-decisao.md`; solicitação, tela Custo.
**Decisão ou estado:** resolvida
**Motivo:** Documento de decisão. Sem histórico.

## 15. Formas de pagamento do wireframe versus as 7 do app

**ID:** OBJ-15
**Descrição:** O wireframe da venda mostra 4 formas. O app tem 7.
**Porquê:** 2x, 3x e 4x mudam a taxa e o líquido.
**Causas:** Wireframe simplificado.
**Riscos/problemas futuros:** Perder parcelamento já usado na feira.
**Resposta:** Q6 = A. Manter as 7 formas e as taxas atuais.
**Evidências/limites:** Entrevista, Q6; `lib/domain/catalogo.dart`.
**Decisão ou estado:** resolvida
**Motivo:** Resposta humana.

## 16. Desconto e taxa do wireframe versus o app atual

**ID:** OBJ-16
**Descrição:** O wireframe simplifica desconto e taxa.
**Porquê:** Q7 decide o fechamento da venda e o líquido das duas visões.
**Causas:** Wireframe de validação.
**Riscos/problemas futuros:** Perder desconto percentual já fechado em 06/12.
**Resposta:** Q7 = A. Manter desconto percentual ou fixo, taxa da forma e o campo Taxa aplicada editável.
**Evidências/limites:** Entrevista, Q7; AD-004, AD-005, AD-006, AD-015.
**Decisão ou estado:** resolvida
**Motivo:** Resposta humana.

## 17. Menu Movimentação no celular estreito

**ID:** OBJ-17
**Descrição:** Cinco abas no rodapé. "Movimentação" é longa.
**Porquê:** Decisão 6 admite abreviação.
**Causas:** Largura até 740 px.
**Riscos/problemas futuros:** Rótulo cortado.
**Resposta:** Título da tela: Movimentação. No menu estreito, o wireframe usa "Movim.". No menu largo, "Movimentação".
**Evidências/limites:** Wireframes de compra, venda e movimentação.
**Decisão ou estado:** resolvida
**Motivo:** Wireframes.

## 18. Preço unitário na venda muda o hábito do valor total

**ID:** OBJ-18
**Descrição:** Hoje ela digita o valor total da cliente. No modelo novo digita o unitário e o sistema multiplica.
**Porquê:** Decisão 2.
**Causas:** Margem real por peça.
**Riscos/problemas futuros:** Venda com peças de preços diferentes exige uma linha por peça.
**Resposta:** Decisão 2 e wireframe: várias peças na mesma venda, cada uma com unitário × quantidade. Bruto é a soma. Desconto, taxa e líquido seguem no fechamento.
**Evidências/limites:** Wireframe de venda; Q7.
**Decisão ou estado:** resolvida
**Motivo:** Decisão 2 + wireframe.

## 19. Quantidade da venda acima do estoque do grupo

**ID:** OBJ-19
**Descrição:** O saldo agora é por tipo + preço + acabamento.
**Porquê:** A regra antiga parava no estoque da categoria.
**Causas:** Nova chave de estoque.
**Riscos/problemas futuros:** Ela vê saldo da categoria e vende o preço errado.
**Resposta:** O teto vale no grupo escolhido. Frases atuais: "Só tem 1 em estoque. Dá para vender até 1." e "Estoque zerado". Saldo negativo de Q3 conta como zerado na venda nova.
**Evidências/limites:** AD-007; Q3.
**Decisão ou estado:** resolvida
**Motivo:** Regra ativa + Q3.

## 20. Documento Firestore com muitas linhas de lote

**ID:** OBJ-20
**Descrição:** Uma compra pode ter muitas linhas; uma venda, vários itens.
**Porquê:** Limite de 1 MiB por documento.
**Causas:** `linhas[]` e `itens[]` no mesmo documento.
**Riscos/problemas futuros:** Compra enorme falha ao gravar.
**Resposta:** Uma compra de feira, mesmo com centenas de peças, cabe em poucas linhas de lote. Não há evidência de documento perto do teto. Sem pergunta humana.
**Evidências/limites:** CONTEXT.md: compras de 200 a 5000, centenas de peças, sem cadastro peça a peça.
**Decisão ou estado:** resolvida
**Motivo:** Volume do negócio cabe no desenho.

## 21. Tipo novo criado na compra versus Editar lista

**ID:** OBJ-21
**Descrição:** A compra pode criar tipo quando a busca não encontra. Editar lista continua o cadastro completo.
**Porquê:** Dois lugares criam tipo.
**Causas:** Decisão 8.
**Riscos/problemas futuros:** Nomes duplicados ("Brinco" e "Brincos").
**Resposta:** A busca ignora maiúsculas. Criar na compra só aparece quando não há resultado. Renomear e apagar ficam em Editar lista. Tipo com lançamento não se apaga.
**Evidências/limites:** Decisão 8; AD-018.
**Decisão ou estado:** resolvida
**Motivo:** Decisão 8 + AD-018.

## 22. Custo sem mudança de tela, com coleção própria

**ID:** OBJ-22
**Descrição:** A tela Custo não muda. A persistência pode ir para `custos/{id}`.
**Porquê:** Hoje o custo é um `lancamento`.
**Causas:** Modelo novo.
**Riscos/problemas futuros:** Lista do Lucro precisa ler três coleções.
**Resposta:** Tela igual. Persistência em `custos/{id}` com `data`, `tipoDespesaId`, `valorCentavos`. A lista do Lucro junta vendas, compras e custos.
**Evidências/limites:** Solicitação, tela Custo; documento de modelo.
**Decisão ou estado:** resolvida
**Motivo:** Escopo fechado.

## 23. Taxa da maquininha continua diferente do extrato

**ID:** OBJ-23
**Descrição:** A taxa incide sobre o bruto, antes do desconto. A tabela é Mastercard no mesmo dia.
**Porquê:** Q7 manteve a regra atual.
**Causas:** Pesquisa de 06/12.
**Riscos/problemas futuros:** Líquido do app diverge do extrato.
**Resposta:** Mantém a regra e o campo editável. Risco aceito, já registrado na matriz anterior.
**Evidências/limites:** Q7; AD-006; matriz de 2026-12-06, objeções 4 e 12.
**Decisão ou estado:** resolvida
**Motivo:** Q7 manteve o comportamento. Não reabre a tabela.

## 24. Sem login na abertura

**ID:** OBJ-24
**Descrição:** Quem está com o celular vê o movimento.
**Porquê:** AD-003.
**Causas:** App abre na venda.
**Riscos/problemas futuros:** Aparelho emprestado.
**Resposta:** Fora do escopo desta feature. Continua o acesso único da primeira vez com internet (AD-020).
**Evidências/limites:** AD-003, AD-020.
**Decisão ou estado:** resolvida
**Motivo:** Fora das 9 decisões e da entrevista desta feature.

Nenhuma objeção ficou sem resposta. Nenhuma escolha nova pediu o humano depois da Q9.
