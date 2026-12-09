# Dama do Ouro

Aplicativo Flutter para Android usado na venda de bijuterias em feiras. Priorize o registro rápido no celular. A pessoa informa o valor total e as quantidades por categoria e acabamento, sem cadastrar cada peça.

## Onde trabalhar

- `lib/ui/` contém as cinco telas: Venda, Período, Saída, Compra e Custo. Ao alterar a interface, siga o [protótipo aprovado](.specs/features/feat-dama-do-ouro-research/prototipo/index.html) e confira a navegação em larguras de até 740 px e acima desse limite.
- `lib/domain/` concentra os cálculos de venda, estoque e período. Reutilize `LedgerRules` nas telas. Consulte as [decisões de produto](.specs/STATE.md) quando um exemplo do protótipo divergir de uma regra de negócio.
- `lib/store/` cuida da persistência e da sincronização. Preserve a gravação local de cada lançamento com ID estável, inclusive sem internet. A confirmação do Firestore ocorre depois.
- `lib/auth/` usa Firebase Auth. Mantenha os UIDs autorizados de [conta_unica.dart](lib/auth/conta_unica.dart) em sincronia com as [regras do Firestore](firestore.rules).

## Regras do negócio

- Guarde dinheiro em centavos inteiros e taxas em pontos-base (3,36% = 336). Use as funções de `lib/domain/dinheiro.dart` para manter o arredondamento consistente.
- Use `DataCivil` para a data do lançamento. O dia do aparelho determina a quinzena e o mês.
- Calcule o estoque por categoria e acabamento a partir de saldo zero: compras somam e vendas subtraem. Use apenas lançamentos reais no aplicativo.

## Validação e entrega

Na raiz, execute `flutter pub get`, `flutter analyze` e `flutter test`, nessa ordem, para reproduzir as verificações da [CI de Android](.github/workflows/android-release.yml).

Preserve o identificador `app.damadoouro.dama_do_ouro` e a chave de assinatura para que o APK atualize a instalação existente. A distribuição está descrita no [README](README.md).

## Importante

Todo output, incluindo texto gerado em HTML, deve ser em português (pt-BR), sem exceção.

