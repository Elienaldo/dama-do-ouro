# Dama do Ouro — grill-me, rodada 5

- **Feature:** `feat-dama-do-ouro-research`
- **Fase:** RESEARCH
- **Status:** entrevista encerrada em 2026-12-06. A leitura do Arquiteto, informada ao humano, fecha a Q1 desta rodada na opção 1 e resolve a Q2 da rodada 4.
- **Data:** 2026-12-06
- **Método:** skill `grill-me` (que chama a skill `grilling`), adaptada para resposta assíncrona

## Como responder

Responda a Q1. **"Sim" aceita a sugestão.** A sugestão (➡️) é só uma **recomendação**. Não é decisão.

## O conflito

- Rodada 3, Q7: "link por e-mail, sem senha".
- Rodada 4, Q2: "precisa entrar de novo mesmo sem internet".

As duas não cabem juntas. O humano já foi avisado disso.

## O que o Firebase Auth faz offline

Conferido na documentação do Firebase Authentication para Android, atualizada em 2026-12-03, e na orientação pública do time do Firebase:

- Um login novo exige internet. O link de e-mail precisa ser enviado e aberto. Uma senha, no lugar do link, também só entra com internet. Trocar o link por senha não resolve este conflito.
- O que funciona sem internet é lembrar um login que já deu certo naquele celular. A pessoa continua dentro do app até sair da conta ou apagar os dados do app. Uma hora sem sinal não desloga.
- Lançar venda sem internet, com essa lembrança, continua valendo. O celular guarda e envia quando o sinal volta.

---

❓ **Q1** - **Entrar na feira**: Cada celular entra uma vez, em casa, com internet e o link do e-mail. Na feira o app abre direto na venda, sem pedir o link de novo e sem pedir PIN, com ou sem sinal. Pode ser assim?

O outro caminho viável é um PIN de 4 dígitos só deste celular. O primeiro acesso continua sendo o link, com internet. Depois, o app pede o PIN mesmo sem sinal. O Firebase não confere esse PIN: é uma trava local, e a conta continua gravada por baixo. Custa um passo a mais antes da venda, um PIN para lembrar em cada celular, e, se apagarem o app, o PIN sozinho não entra.

Quem responde: Elienaldo e Lorena.

Opções:

- Sim, entra uma vez e na feira não pede de novo
- Não: quero o PIN deste celular, mesmo com o passo a mais

➡️ Sugestão: sim, entra uma vez e na feira não pede de novo. Assim o app abre direto na venda, como já foi respondido, e ninguém depende de e-mail no meio da feira. Na feira, não se sai da conta.

✅ **Resposta (Elienaldo):** "Se é app mobile, não vai estar instalado no celular, mesmo sem internet ela tem que conseguir abrir o app"

Leitura do Arquiteto, informada ao humano: o app fica instalado e abre sem internet; cada celular entra uma vez com internet e o link; na feira abre direto na venda, sem link nem PIN (opção 1). A Q2 da rodada 4 fica resolvida por essa leitura.
