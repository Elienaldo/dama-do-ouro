# Dama do Ouro

App mobile para a venda de bijuterias com revestimento em ouro. A
prioridade é lançar rápido no celular: toques e valores, sem cadastro
peça a peça.

## Identidade

- **Nome:** Dama do Ouro
- **Workspace:** `dama-do-ouro` (hífen, sem espaço)
- **Framework:** Flutter, um código para Android e iOS
- **Usuários:** alguns. Ela e você administram. os outros só consulta.
- **Login:** simples, com esses dois papéis. Firebase Auth ou
  Supabase. A escolha ainda está aberta.
- **Banco:** Firestore, se o login for Firebase. Postgres via
  Supabase, se a escolha for SQL. A escolha ainda está aberta.
- **Distribuição:** Firebase App Distribution, gratuito. O APK é
  assinado com chave própria, sem conta paga da Play Store e sem
  revisão. Ela instala pelo link.
- **Logo oficial:**
  `D:\Projetos\dama-do-ouro\logotipo\logo-dama-do-ouro-variacao-4-refinada.png`.
  As outras versões ficam em `logotipo\temp`.

## Contexto do negócio

Ela não tem loja. Participa de feiras de exposição e vende de forma
avulsa.

As peças giram muito rápido. Ela compra, às vezes, quinhentas peças de
uma vez. O valor de compra varia de 200 a 5000. Ela não tem tempo nem
necessidade de cadastrar item por item. O que importa é o valor total.

Ela compra quando aparece uma boa oportunidade de fornecedor. Não há
agenda fixa, e as opções somem rápido.

## O que o app faz

### Registro diário de vendas

A entrada é o valor total, com categorias tocadas: brincos,
braceletes, correntes e anéis. Por exemplo: vendi 50 reais, três
brincos, dois braceletes e uma corrente. Não há cadastro de peça
individual.

### Vendas à vista e parceladas

A venda pode ser à vista ou parcelada em 2 ou 3 vezes na maquininha. A
taxa percentual da maquininha entra uma vez no cadastro. No lançamento
da venda parcelada, o app desconta essa taxa e mostra o valor líquido.

### Desconto no total

O desconto incide no valor total da compra, no final. Há duas opções:
percentual (por exemplo, 10% numa feira) ou valor fixo. O app converte
um no outro e guarda o bruto, o desconto e o líquido.

### Compras por lote

O registro de compra guarda o valor total investido em novas peças, 
dividido por categoria, sem quantidade detalhada.

### Custos

O cadastro cobre custos fixos e variáveis. A lista inicial é editável
e já traz frete, material, taxa de feira e embalagem, para não digitar
tudo do zero.

### Categorias e tipos de despesa

Categorias de venda e tipos de despesa vêm com um cadastro inicial que
a usuária edita.

### Visão de 15 dias e do mês

A cada 15 dias e por mês, o app mostra:

- o total vendido
- o total de despesas
- o lucro líquido, já com a taxa da maquininha e os descontos
- quanto investir em novas compras
- quanto reservar para o fluxo de caixa
- quanto pode tirar

### Saída por categoria

A leitura de saída por categoria mostra o que não vende bem.

## Prioridade

Digitar no celular tem de ser super rápido e fácil. Nada detalhado.
Só toques e valores.

## Ainda em aberto

A estrutura de dados, as telas e o fluxo do app ainda não estão
definidos. Modele esses três junto com o dono do produto antes de
implementar.
