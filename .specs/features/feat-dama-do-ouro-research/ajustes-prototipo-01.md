# Ajustes do protótipo 01

- **Feature:** `feat-dama-do-ouro-research`
- **Data:** 2026-12-06
- **Origem:** Lorena, via Elienaldo, depois de ver o protótipo

Estes ajustes substituem o que estava desenhado antes. A síntese, a matriz, os cenários e o protótipo acompanham este texto.

1. **Sem link de e-mail.** O app é instalado no celular, com ícone na tela inicial, e abre direto na venda nova. Login fica de fora por enquanto. Se voltar, é no máximo um login único na primeira vez, sem link no e-mail.
2. **Valor da venda.** O campo deixa de ser um número com setas. Ela digita 90,00 direto, no teclado numérico, e avança.
3. **Desconto zerado.** Cada venda nova abre com desconto 0. Não herda o desconto da venda anterior. Ela só preenche quando quiser dar desconto.
4. **Estoque no limite.** O ponto aberto do estoque negativo fica resolvido assim, no lugar de “vender mesmo assim”: cada item, no tipo e em D ou P, para no estoque disponível. Se ela pede 2 e só tem 1, o contador fica no 1 e avisa: "Só tem 1 em estoque. Dá para vender até 1." Com zero, o aviso é "Estoque zerado" e o item fica em 0. Os outros itens da mesma venda seguem. Não se vende acima do estoque e a venda inteira não trava.
