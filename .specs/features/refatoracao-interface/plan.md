# Refatoração da interface

**Approved**: não houve aprovação separada do plano; o pedido autoriza executar e concluir o trabalho sem nova confirmação.
**Settled mid-build:** usar tlc-spec-lean como orientação de planejamento e implementação; reservar the-judge para a revisão posterior do pull request.
**Review:** revisão independente concluída; ver review.md.
**Fix pass:** concluída: ícones, acessibilidade, calendário, títulos e totais.
**Break the plan:** não exigido: sem nova integração, migração, dependência ou escrita externa.

## Problem

A interface Flutter não reproduz o layout do protótipo publicado. A pessoa que registra a feira deve encontrar as cinco telas, estados e fluxos apresentados nele, com dados e operações reais.

## Must never

| Risco | Mecanismo | Critério |
| --- | --- | --- |
| Perder ou alterar lançamentos ao mudar a interface | Manter o livro, persistência e regras existentes; executar os testes de lançamento e sincronização | 4, 5 |
| Apresentar dados simulados como dados reais | Continuar usando as dependências e o livro reais | 4 |
| Impedir correção, exclusão ou controle de estoque | Preservar operações e validações existentes | 4, 5 |

## External behavior

Nenhuma integração nova; a interface continua usando os serviços existentes. O site é referência visual somente para leitura.

## Shape

A navegação Flutter apresenta as cinco telas e seus componentes comuns; cada tela continua consultando `FeiraDeps`, `LedgerRules` e o livro existente. Os cálculos e a persistência permanecem nas camadas já cobertas por testes. Nenhum dado armazenado, esquema ou contrato externo muda.

## Surface

Nenhuma rota ou interface externa nova.

## Landing

Nenhuma porta irreversível: a localização usa recursos já disponíveis; não há migração ou publicação.

## Criteria

### S1: navegação e componentes visuais

1. WHEN a pessoa abrir Venda THEN o aplicativo SHALL mostrar cabeçalho, painel, cartões e navegação conforme o protótipo.
2. WHILE a largura for até 740 px o aplicativo SHALL apresentar navegação inferior e conteúdo em uma coluna; acima disso SHALL apresentar navegação superior e grade.

### S2: cinco telas e fluxos reais

3. WHEN a pessoa selecionar Venda, Período, Saída, Compra ou Custo THEN o aplicativo SHALL apresentar a tela correspondente ao protótipo.
4. WHEN a pessoa registrar, consultar, corrigir ou apagar um lançamento THEN o aplicativo SHALL continuar aplicando as regras e persistência existentes.
5. IF o estoque, os dados ou o valor forem inválidos THEN o aplicativo SHALL conservar as validações e avisos existentes.
6. WHEN a pessoa consultar período ou saída THEN o aplicativo SHALL usar os valores e filtros reais, sem dados de demonstração.

## Out of scope

Publicação, push e abertura de pull request; substituição dos serviços e dados de produção.

## Assumptions

As decisões registradas em `.specs/STATE.md` continuam aplicáveis, inclusive os desvios funcionais já aprovados em relação à simulação do protótipo.

**Open questions:** nenhuma necessária para executar o pedido.

## Answers

O pedido autoriza preservar funcionalidades reais e concluir sem pedir confirmação para ações já autorizadas. O usuário direcionou the-judge à revisão posterior do pull request.

## Differences from the source

O protótipo usa dados simulados, percentuais de exemplo e localStorage. O aplicativo mantém os dados, percentuais, validações, persistência e operações reais, conforme o pedido e as decisões AD-004 a AD-023 em `.specs/STATE.md`.

## Sources

- https://dama-do-ouro-atelie.glacialsalmon1024.chatgpt.site/ — referência vinculante de interface, inspecionada em 2026-12-09.
- `.specs/features/feat-dama-do-ouro-research/prototipo/` — código e estilos correspondentes ao site publicado.
