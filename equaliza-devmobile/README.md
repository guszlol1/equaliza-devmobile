# Equaliza

Jogo de igualdades: dado um número de quatro dígitos, insira operadores entre
eles e posicione o `=` para formar uma igualdade verdadeira. Feito a partir do
trabalho 1 (Emplake).

Versão publicada: https://equaliza-devweb.web.app/#/play

## O que mudou nesta versão

- **Arrastar operadores para os espaços** entre os dígitos (como no Emplake
  original). Também dá para tocar no operador e depois no espaço. Parênteses,
  módulo, piso e teto são um operador só: coloca-se uma ponta e depois toca-se
  onde a outra fecha. O `=` e os operadores já colocados também se arrastam;
  soltar um operador na bandeja o remove. Há desfazer.
- **LaTeX com `n/m`** nas divisões, em vez de `\frac{n}{m}`.
- **Layout responsivo** (celular, tablet e computador) e fórmula sempre da
  esquerda para a direita, inclusive em árabe e urdu.
- **23 idiomas** com `flutter_localizations` (arquivos `lib/l10n/app_*.arb`),
  escolhidos pelas bandeiras. Javanês (`jv`) e panjabi ocidental (`pnb`) não
  existem nos pacotes do Flutter e do firebase_ui: nesses idiomas os textos
  internos dos componentes usam indonésio e urdu.
- **Modo visitante**: dá para jogar sem login; o progresso fica no aparelho
  (SharedPreferences). Com login, continua no Firestore.
- `lib/core/emplake_compiler.dart` é cópia, sem alterações, do
  `expression_compiler.dart` de https://github.com/joseoliv/emplake-expressions
  e serve de verificação cruzada nos testes (`isExprTrue`). O jogo usa o
  verificador próprio (`lib/core/expression.dart`) porque o `isExprTrue` não tem
  módulo, piso, teto nem divisão fracionária, exigidos pelos níveis.

## Rodando

```
flutter pub get
flutter gen-l10n      # gera lib/l10n/app_localizations*.dart a partir dos .arb
flutter test
flutter run -d chrome
flutter build web && firebase deploy --only hosting
```

Os arquivos `app_localizations*.dart` são gerados e não ficam no repositório
nesta versão; `flutter pub get` e `flutter build` também os geram.
