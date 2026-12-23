# Scripts

## Limpar a base de produção

O arquivo `limpar-base-producao.ps1` apaga as coleções `compras`, `vendas` e `custos` do Firestore do projeto `dama-do-ouro-app`. Use no PC, fora do aplicativo Android.

Pré-requisitos: Node.js LTS (com `npx`) e login no Firebase (`npx -y firebase-tools login`).

Na pasta do repositório, no PowerShell:

```powershell
.\scripts\limpar-base-producao.ps1 -DryRun
.\scripts\limpar-base-producao.ps1
```

`-DryRun` só mostra o que seria apagado. Sem `-DryRun`, o script pede para digitar `LIMPAR PRODUCAO` antes de excluir.

Depois da limpeza, no celular, limpe os dados do app ou abra o aplicativo conectado para sincronizar o estado vazio.
