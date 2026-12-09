# Dama do Ouro — matriz de objeções

- **Feature:** `feat-dama-ajuste-edicao`
- **Fase:** RESEARCH
- **Data:** 2026-12-09
- **Estado:** bloqueada. A entrevista gerou perguntas que só o humano responde. Não há design doc, protótipo, cenários visuais nem síntese.
- **Design doc previsto, e não escrito:** `.specs/features/feat-dama-ajuste-edicao/design.md`
- **Entrevista:** `.specs/features/feat-dama-ajuste-edicao/grill/sessions/agent-repos-dama-do-ouro/20261209-224802/state.json`

Este arquivo não é o design doc. Ele guarda a matriz inteira, com o que o código sustenta e o que ficou pendente. A resposta de um item pendente é recomendação, não decisão.

## O1. Exclusão irreversível

**Descrição.** Exclusão é irreversível: risco de apagar lote, venda ou custo por engano. Confirmação simples, desfazer temporário ou exclusão lógica?

**Resposta.** Recomendação A: manter o diálogo Cancelar / Apagar e o apagamento definitivo. Pendente do humano.

**Evidências e limites no código.** `FeiraShell.pedirApagar` abre um `AlertDialog` com `LedgerRules.fraseApagar` (`Apagar este lançamento? Não tem como desfazer.`) e os botões Cancelar e Apagar. Confirmado, `MemoriaLivro.apagar` tira o id da memória e `FirestoreLivro.apagar` chama `doc(id).delete()`. Não há campo de excluído, lixeira nem desfazer. A pesquisa de 2026-12-06, objeção 8, aceitou esse risco. Os dois celulares, sem internet, ficam com a última escrita e não guardam histórico.

**Estado.** Pendente. Pergunta `q1` da entrevista.

**Motivo.** O lugar novo do apagar aumenta o toque errado. A escolha entre confirmação, desfazer e exclusão lógica muda o dado e o layout. Não dá para fechar sem o humano.

## O2. Lote sem valor

**Descrição.** Lote sem valor: como entra no total investido e no lucro do período (valor zero, fora do cálculo de investimento, marcado como estoque antigo)?

**Resposta.** Recomendação A: valor zero entra na soma. O estoque sobe. O lucro não muda. Peças sem valor passam. Valor sem peças continua recusado. Sem selo de estoque antigo. Pendente do humano.

**Evidências e limites no código.** `LedgerRules.recusaCompra` recusa a linha em que quantidade e valor não andam juntos, e recusa o lote em que nenhuma linha tem os dois. O teste do critério 23 cobre quantidade sem valor, valor sem quantidade e lote vazio, todos com a frase `Preencha peças e valor em cada categoria comprada.` `totaisDoPeriodo` soma `linha.valorCentavos` em `comprasCentavos` e faz `lucro = vendas líquidas − despesas − compras`. `saldoAcabamento` soma `dourado` e `prateado` da compra, sem olhar o valor. Um zero gravado já cairia na soma como zero e no estoque como peça. Não existe marca de estoque antigo no `LinhaCompra` (`categoriaId`, `valorCentavos`, `dourado`, `prateado`).

**Estado.** Pendente. Pergunta `q2` da entrevista.

**Motivo.** Zero, fora da soma, ou zero com selo mudam o lucro mostrado e o que a tela precisa desenhar. O pedido diz para registrar estoque antigo sem valor obrigatório. Não diz qual das três contas vale.

## O3. Totais de período já visto

**Descrição.** Alterar ou excluir registro de período passado muda totais de 15 dias e do mês já vistos. É aceitável?

**Resposta.** Recomendação A: sim. Alterar ou apagar refaz os totais. Não se guarda o número antigo. Pendente do humano.

**Evidências e limites no código.** `totaisDoPeriodo` soma os lançamentos que estão no intervalo na hora da leitura. Não há documento de fechamento. `corrigir` já abre o formulário com o lançamento, e salvar grava o mesmo id. Apagar tira o documento. Os dois já mudam a quinzena e o mês. A data da venda em edição pode mudar (`VendaTela` só lê a data quando `edicao` não é nula; AD-023). A data da compra está sempre no formulário. Não há aviso de que um total já visto mudou.

**Estado.** Pendente. Pergunta `q3` da entrevista.

**Motivo.** Congelar a quinzena seria uma conta que o app não tem. Aceitar a soma viva também é uma escolha de produto, porque o número que ela já olhou muda.

## O4. Permissão

**Descrição.** Permissão: só administradores alteram e excluem; usuários de consulta não veem as ações. Como os papéis estão no código?

**Resposta.** Recomendação A: os dois continuam podendo alterar e excluir. Não se cria papel nesta fase. Pendente do humano. Se a resposta for criar papéis, a rodada seguinte precisa dizer quem é administrador.

**Evidências e limites no código.** Não há papel, admin nem consulta em `lib/`. `firestore.rules` libera leitura e escrita aos uids `6N6fPnXU7mM4GXup4FMUzceDExD3` e `7I2oD5FPkQVgAcVmbLydAF3sC5O2`. `conta_unica.dart` repete os dois. `FirebaseAcesso` recusa qualquer outro uid e não guarda papel. `Corrigir` e `Apagar` não consultam usuário. A síntese de 2026-12-06 diz que Lorena e Elienaldo lançam, corrigem e apagam, e que não há usuário de consulta. O `CONTEXT.md` da raiz ainda fala em consulta e em login em aberto. O app já pede e-mail e senha na abertura, para essas duas contas.

**Estado.** Pendente. Pergunta `q4` da entrevista. O fato (não há papéis) está resolvido. A regra (criar ou não) não está.

**Motivo.** Adotar a trava do arquiteto inventaria um papel que o código e a síntese não têm. O pedido desta fase não fala em permissão.

## O5. Tirar corrigir e apagar do período

**Descrição.** Remover corrigir e apagar da tela de período só depois que alterar e excluir existam nas telas de origem, sem perder nenhuma capacidade.

**Resposta.** Restrição do arquiteto, aceita como ordem da entrega. O fim do Período perde Corrigir e Apagar só quando lote, venda e custo puderem ser alterados e excluídos nas próprias telas.

**Evidências e limites no código.** `PeriodoTela` lista `LedgerRules.noIntervalo`, que devolve venda, compra e custo do intervalo, e cada linha tem Corrigir e Apagar. É o único caminho para corrigir ou apagar compra e custo, e venda de outro dia. O Resumo do dia (`FeiraShell._abrirResumo`) repete os dois botões, só para as vendas de hoje. As telas de origem já recebem `edicao` e gravam no mesmo id (`CompraTela`, `VendaTela`, `CustoTela`), mas não têm lista nem botão de apagar o lançamento. `CustoTela` apaga tipo de despesa do catálogo (`apagar-tipo-`), não o lançamento. O pedido cita compra e venda no fim da tela. A mesma lista também cobre custo. O pedido (d) e esta restrição levam o custo junto, para a capacidade não sumir. O Resumo do dia não está no pedido e permanece.

**Estado.** Resolvida como restrição de ordem. Não é pergunta.

**Motivo.** O arquiteto fechou a ordem. O código mostra o que se perderia se os botões saíssem antes. Onde as ações novas ficam é a O8, ainda pendente.

## O6. Quantidade livre de dourados e prateados

**Descrição.** Quantidade livre de dourados e prateados: validação (inteiro maior ou igual a zero, teclado numérico) e compatibilidade com dados já gravados.

**Resposta.** Validação fechada pelo arquiteto: inteiro maior ou igual a zero, teclado numérico. Campo vazio conta como zero, que é o padrão de hoje quando a quantidade não está no mapa. Texto que não é inteiro não grava. Não há teto: o passo da compra também não tinha. Vale só na compra do lote. A venda continua com os botões e o limite de estoque.

**Evidências e limites no código.** `LinhaCompra.dourado` e `prateado` são `int`. `fromMap` lê os dois com `as int`. `toMap` grava os dois. A compra desenha `VarianteProduto`, com os botões − e +, e o passo não passa de zero para baixo (`compra_tela.dart`, `aoPasso`). Não há teto de estoque na compra. O valor da categoria já usa `TextInputType.number`. A venda usa `LedgerRules.passo`, que trava no estoque. Um documento já gravado, com inteiros, cabe no campo. Não há migração.

**Estado.** Resolvida.

**Motivo.** A validação veio na matriz. A compatibilidade é fato do modelo. O que um lote sem valor faz com a regra peças-e-valor é a O2, não esta.

## O7. Taxa ao editar venda parcelada ou com desconto

**Descrição.** Editar venda parcelada ou com desconto: o líquido é recalculado com a taxa da maquininha atual ou com a taxa gravada na venda?

**Resposta.** Recomendação A: o líquido usa a taxa gravada. Só muda se ela trocar a forma ou editar o campo. Pendente do humano.

**Evidências e limites no código.** `Lancamento.venda` guarda `taxaBps`, `taxaCentavos` e `liquidoCentavos`. `VendaTela.initState`, em edição, copia `edicao.taxaBps` para o campo. Não troca pela tabela. Trocar a forma no dropdown grava `forma.taxaBps` da tabela atual (`formasPagamento`: dinheiro 0, Pix 49, débito 143, crédito à vista 336, 2x 738, 3x 897, 4x 963 pontos-base). `salvar` recalcula com `LedgerRules.contaVenda` a partir da taxa que está na tela. A taxa incide sobre o bruto, antes do desconto. O desconto gravado volta para os campos percentual e fixo.

**Estado.** Pendente. Pergunta `q5` da entrevista.

**Motivo.** As duas contas batem com uma leitura possível de corrigir. A tela já faz a primeira. Adotar a tabela atual reescreveria o líquido antigo sem um toque. Isso o humano confirma.

## O8. Onde ficam alterar e excluir

**Descrição.** Manter layout: onde ficam as ações de alterar e excluir sem mudar os componentes visuais existentes?

**Resposta.** Recomendação A: no fim de cada tela de origem, a mesma linha do Período, só com os lançamentos daquela tela. Corrigir preenche o formulário que já existe. Apagar abre o diálogo que já existe. O formulário de cima não muda. Pendente do humano.

**Evidências e limites no código.** A linha existente é um `Row` com o texto do lançamento e dois `TextButton`, Corrigir e Apagar, no fim de `PeriodoTela` e dentro do diálogo Resumo do dia. `CompraTela`, `VendaTela` e `CustoTela` não têm essa lista. O título da compra é Compra do lote. O da venda, Nova venda. O do custo, Novo custo. O miolo é formulário dentro de `Cartao` e `grade`. `VarianteProduto` é o contador da compra e da venda. Trocar a quantidade do lote por campo livre mexe nesse contador só na compra. O pedido (e) manda conservar o resto.

**Estado.** Pendente. Pergunta `q6` da entrevista.

**Motivo.** Sem um lugar para escolher o lançamento, alterar e excluir na tela de origem não existem, e a O5 não pode tirar os botões do Período. O lugar muda o que ela vê na feira. Não dá para desenhar o fluxo antes dessa escolha.

## O que já está no pedido e não é pergunta

- O título visível da tela de período é o texto `Período` em `PeriodoTela`. Passa a `Lucro por período`. A aba de navegação continua `Período`. O herói já diz `LUCRO DO PERÍODO` e não entra no pedido. A constante `titulos` em `feira_app.dart` repete `Período` e não é desenhada.
- Corrigir e apagar saem do fim do Período na ordem da O5.
- A quantidade livre é só dourado e prateado na compra do lote, com a validação da O6.
