# Limpa as coleções de produção do Firestore do Dama do Ouro.
# Uso no PowerShell, na pasta do repositório:
#   .\scripts\limpar-base-producao.ps1 -DryRun
#   .\scripts\limpar-base-producao.ps1

[CmdletBinding()]
param(
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$Projeto = 'dama-do-ouro-app'
$Colecoes = @('compras', 'vendas', 'custos')

function Escrever-ErroClaro {
    param([string]$Mensagem)
    Write-Host $Mensagem -ForegroundColor Red
}

function Testar-Comando {
    param([string]$Nome)
    return [bool](Get-Command $Nome -ErrorAction SilentlyContinue)
}

Write-Host 'Limpeza da base de produção do Dama do Ouro'
Write-Host "Projeto: $Projeto"
Write-Host "Coleções: $($Colecoes -join ', ')"
Write-Host ''

if (-not (Testar-Comando 'node')) {
    Escrever-ErroClaro 'Node.js não foi encontrado. Instale o Node.js LTS em https://nodejs.org e abra o PowerShell de novo.'
    exit 1
}

if (-not (Testar-Comando 'npx')) {
    Escrever-ErroClaro 'npx não foi encontrado. Reinstale o Node.js LTS, que já inclui o npx, e tente novamente.'
    exit 1
}

Write-Host 'Pré-requisitos encontrados: Node.js e npx.'
Write-Host 'Conferindo o firebase-tools...'

try {
    $versaoFirebase = & npx -y firebase-tools --version 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "firebase-tools retornou código $LASTEXITCODE"
    }
    Write-Host "firebase-tools disponível: $versaoFirebase"
} catch {
    Escrever-ErroClaro 'Não foi possível executar o firebase-tools. Confira a internet, o Node.js e tente: npx -y firebase-tools --version'
    Escrever-ErroClaro $_.Exception.Message
    exit 1
}

Write-Host ''
Write-Host 'O que será apagado no Firestore de produção:'
foreach ($colecao in $Colecoes) {
    Write-Host "  - coleção '$colecao' e todos os documentos dela"
}

if ($DryRun) {
    Write-Host ''
    Write-Host 'Modo DryRun: nada foi excluído.'
    Write-Host 'Quando quiser apagar de verdade, rode o mesmo script sem -DryRun e confirme digitando LIMPAR PRODUCAO.'
    exit 0
}

Write-Host ''
Write-Host 'Esta ação apaga os lançamentos de produção e não tem como desfazer.'
$confirmacao = Read-Host 'Para continuar, digite LIMPAR PRODUCAO'
if ($confirmacao -ne 'LIMPAR PRODUCAO') {
    Write-Host 'Confirmação incorreta. Nada foi apagado.'
    exit 1
}

foreach ($colecao in $Colecoes) {
    Write-Host "Apagando a coleção '$colecao'..."
    & npx -y firebase-tools firestore:delete --project $Projeto --recursive --force $colecao
    if ($LASTEXITCODE -ne 0) {
        Escrever-ErroClaro "Falha ao apagar a coleção '$colecao'. Entre no Firebase com: npx -y firebase-tools login"
        Escrever-ErroClaro 'Depois rode o script de novo. As coleções já apagadas permanecem vazias.'
        exit 1
    }
}

Write-Host ''
Write-Host 'Base de produção limpa: compras, vendas e custos foram apagadas.'
Write-Host 'No celular, limpe os dados do app ou abra o aplicativo conectado para sincronizar o estado vazio.'
