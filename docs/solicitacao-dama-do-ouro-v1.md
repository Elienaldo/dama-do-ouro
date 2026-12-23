# Solicitação formal para a Fábrica Agêntica — Dama do Ouro (v1: Novo Modelo de Dados)

- **Data:** 23/12/26
- **Repositório:** `D:\Projetos\dama-do-ouro` (branch base atual: `feat/plataforma-app`, HEAD `d25d7db`)
- **Status:** Pronta para validação final com a Lorena e abertura de demanda na Fábrica Agêntica V2
- **Autor:** Elienaldo Bittencourt (com apoio do Mestre de obras)

---

## 1. Contexto do projeto

O **Dama do Ouro** é um app mobile **Flutter/Dart** (Android, offline-first) que fala diretamente com o **Cloud Firestore** (projeto `dama-do-ouro-app`), sem servidor intermediário, sem API REST e sem banco SQL. Valores monetários são armazenados em centavos (`int`), taxas em basis points (`bps`) e datas em `DataCivil` (`YYYY-MM-DD`).

Hoje, toda a movimentação fica numa coleção única `lancamentos/{id}` com três tipos (`venda`, `compra`, `custo`), apoiada pelos documentos `config/catalogo`, `config/reparticao` e `config/versao`:
- Na **compra**, o app grava apenas um valor total por categoria fixa e as quantidades de dourado e prateado, sem custo unitário por peça e sem permitir múltiplos preços na mesma categoria.
- Na **venda**, não há vínculo com o custo unitário de compra da peça, impedindo o cálculo de margem real.
- **Não há histórico a migrar**, pois a Lorena ainda não utilizou a versão anterior em produção.

---

## 2. Objetivo da mudança

Migrar o app para um **novo modelo de dados centrado em lotes de compra**, onde a identidade do produto passa a ser o conjunto **(tipo de peça + valor de compra unitário + acabamento dourado/prateado)**:
- Na compra, cada linha de lote registra tipo de peça (escolhido por seletor com busca sobre a lista cadastrada), valor unitário de compra e quantidades de dourado, prateado e total — permitindo várias linhas do mesmo tipo com preços unitários diferentes na mesma compra.
- O estoque passa a ser uma visão agregada calculada (compras menos vendas ativas), somando compras diferentes com o mesmo tipo e mesmo valor unitário numa linha só.
- Na venda, a Lorena seleciona a peça pelo tipo e valor de compra, informa acabamento, quantidade e valor de venda unitário, abatendo direto do saldo geral e permitindo calcular tanto o fluxo de caixa quanto o lucro real por venda.

---

## 3. As 9 decisões fechadas (23/12/26)

1. **Estoque somado por tipo + valor com lote interno:** compras diferentes com o mesmo tipo de peça e mesmo valor unitário de compra se somam numa única linha do estoque; o lote vira detalhe interno da compra.
2. **Venda com valor unitário multiplicado pela quantidade:** na venda, a Lorena digita o valor de venda unitário e o sistema multiplica automaticamente pela quantidade (`valorVendaUnitarioCentavos × quantidade`).
3. **Venda abate saldo geral sem FIFO:** a venda não amarra `loteId`; abate diretamente do saldo geral do grupo `(categoriaId, valorCompraUnitarioCentavos, acabamento)`.
4. **Sem bloqueio em compras e cancelamento auditável em vendas:** compras continuam editáveis e excluíveis livremente; vendas são canceláveis com motivo e observação (`cancelada`, `motivoCancelamento`, `observacaoCancelamento`), e vendas canceladas somem do estoque ativo e do resultado ativo.
5. **Tela de resultado com duas visões:** exibe **Fluxo de caixa** (entradas menos compras e custos do período) e **Lucro real por venda** (vendas líquidas menos custo das peças vendidas menos custos), considerando apenas vendas ativas.
6. **Menu e tela "Saída" viram "Movimentação" reformulada:** renomear aba/menu e título para **Movimentação** e reformular a tela para agrupar dinamicamente pelos tipos cadastrados (sem 4 categorias fixas), mantendo filtro de datas e colunas Dourado, Prateado e Total (vendas, compras, saldo final, saldo hoje, valor das compras e alerta de pouca saída).
7. **Reformulação completa da tela de Compra:** a interface nasce nova para lançar múltiplas linhas de lote por compra (inclusive várias linhas do mesmo tipo com valores unitários diferentes), informando tipo, valor unitário e quantidades de dourado, prateado e total.
8. **Tipo de peça na Compra como seletor com busca:** deixa de ser texto livre e vira seletor com busca sobre a lista de tipos cadastrados, só permitindo criar um tipo novo quando não encontrar na busca; o gerenciamento completo dos tipos (criar, renomear, apagar) reutiliza o botão **Editar lista** em **Movimentação**.
9. **Índice e filtro de tipos no topo da Movimentação:** barra no topo listando os tipos presentes com opção **"Todos"** para ver tudo e seleção por tipo para filtrar ou pular direto ao grupo correspondente, evitando rolagem excessiva.

---

## 4. Escopo de telas

- **Compra (`compra_tela.dart`):** reformulação total. Cabeçalho com data da compra, múltiplas linhas de lote (seletor com busca de tipo cadastrado, valor unitário de compra, qtd dourado, qtd prateado, total automático da linha em peças e R$), botão para adicionar linhas, resumo geral (total de peças e valor total) e edição/exclusão livres sem bloqueio.
- **Venda (`venda_tela.dart`):** reformulação para seleção da peça por `(tipo + valor de compra unitário)`, acabamento (Dourado/Prateado), quantidade e valor de venda unitário (cálculo automático `unitário × quantidade`), exibição do saldo disponível e restante em estoque na hora, abatimento direto do saldo geral sem `loteId`, pagamento/desconto/taxa/líquido e fluxo de cancelamento com motivo e observação.
- **Movimentação (`saida_tela.dart`):** renomear menu e título para **Movimentação**, reformular com agrupamento dinâmico por `(tipo + valor de compra)`, incluir índice/filtro no topo com **"Todos"** e chips por tipo, manter filtro de datas (1ª quinzena, 2ª quinzena, mês inteiro, De/Até), colunas Dourado/Prateado/Total (vendas, compras, saldo final, saldo hoje), valor das compras, alerta de pouca saída e botão **Editar lista** como fonte do cadastro de tipos.
- **Lucro / Período (`periodo_tela.dart` e `feira_app.dart`):** renomeação do menu para **Lucro** e título da tela para **Lucro por período** (textos já atualizados localmente em `feira_app.dart` e `periodo_tela.dart`), atualizar testes correspondentes e implementar as duas visões de resultado (**Fluxo de caixa** e **Lucro real por venda**) desconsiderando vendas canceladas.
- **Custo (`custo_tela.dart`):** **sem mudança de interface** (mantém chips de tipo de despesa, Editar lista, data, valor e salvar). Apenas adaptar internamente a camada de persistência caso `custos` passe a coleção própria.

---

## 5. Referências aos artefatos

Todos os artefatos de apoio estão em `D:\Projetos\dama-do-ouro\docs\`:

- **Documento de decisões e esquema:** [`modelo-dados-novo-decisao.md`](modelo-dados-novo-decisao.md)
- **Diagrama do modelo de dados:** [`modelo-dados-novo.excalidraw`](modelo-dados-novo.excalidraw) · [`modelo-dados-novo.png`](modelo-dados-novo.png)
- **Wireframe — Tela de Compra:** [`wireframe-tela-compra.excalidraw`](wireframe-tela-compra.excalidraw) · [`wireframe-tela-compra.png`](wireframe-tela-compra.png)
- **Wireframe — Tela de Movimentação:** [`wireframe-tela-movimentacao.excalidraw`](wireframe-tela-movimentacao.excalidraw) · [`wireframe-tela-movimentacao.png`](wireframe-tela-movimentacao.png)
- **Wireframe — Tela de Venda:** [`wireframe-tela-venda.excalidraw`](wireframe-tela-venda.excalidraw) · [`wireframe-tela-venda.png`](wireframe-tela-venda.png)

---

## 6. Regras de handoff por fase (Fábrica Agêntica V2)

- **Conversa nova por fase:** cada fase (`research`, `plan`, `implement`, `review`, `PR`, `dev/prod`) abre uma conversa/sessão nova. Nunca continuar uma fase nova no fio da fase anterior.
- **Handoff enxuto:** levar entre fases apenas a decisão tomada e o link ou caminho do artefato produzido — nunca colar fio de conversa anterior, transcrições ou resumos extensos quando o artefato já existe.
- **Retomadas na mesma sessão:** levar apenas o que mudou (ajuste, correção ou nova rodada), sem repetir o pacote completo nem o histórico.
- **Governança:** respeitar os gates e validações humanas existentes; dentro da feature, o Arquiteto é o canal único com o humano.

---

## 7. Critério de pronto

A demanda será considerada concluída quando:
1. O app **Dama do Ouro** estiver rodando **de ponta a ponta no emulador Android**, com as **5 decisões centrais do modelo de dados** e os fluxos das telas validados visualmente e funcionalmente:
   - Lançamento de compra com seletor com busca, múltiplas linhas (inclusive mesmo tipo com preços diferentes), soma automática no estoque por tipo + valor unitário e edição/exclusão livres.
   - Lançamento de venda escolhendo peça por tipo + valor de compra, digitando valor unitário (sistema multiplicando pela quantidade), abatendo saldo geral sem FIFO, mostrando saldo restante e permitindo cancelamento com motivo e observação (devolvendo saldo e saindo do resultado ativo).
   - Tela **Movimentação** agrupando dinamicamente pelos tipos cadastrados, com índice/filtro no topo (**Todos** + chips por tipo), filtro de datas, colunas Dourado/Prateado/Total e **Editar lista** funcionando como cadastro de tipos.
   - Tela **Lucro por período** exibindo corretamente **Fluxo de caixa** e **Lucro real por venda** (ignorando vendas canceladas).
   - Tela **Custo** funcionando normalmente integrada ao novo modelo.
2. Todos os testes automatizados (`flutter test`) atualizados e passando sem regressões.
3. Revisão de código/PR aprovada e validação final do Elienaldo (e da Lorena) concluída.
