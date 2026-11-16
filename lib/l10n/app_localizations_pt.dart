// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Equaliza';

  @override
  String get tagline =>
      'Use os operadores para transformar quatro dígitos em uma igualdade verdadeira.';

  @override
  String get groupMembers => 'Integrantes do grupo';

  @override
  String get language => 'Idioma';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get languageEnglish => 'Inglês';

  @override
  String get demoSignIn => 'Entrar no modo demonstração';

  @override
  String get demoNotice =>
      'Modo demonstração: sem Firebase, nada é salvo na nuvem.';

  @override
  String get navPlay => 'Jogar';

  @override
  String get navProgress => 'Progresso';

  @override
  String get navSettings => 'Configurações';

  @override
  String get navHelp => 'Ajuda';

  @override
  String get level => 'Nível';

  @override
  String get levelEasy => 'Fácil';

  @override
  String get levelIntermediate => 'Intermediário';

  @override
  String get levelAdvanced => 'Avançado';

  @override
  String get levelHard => 'Difícil';

  @override
  String get levelEasyDesc =>
      'Todos os operadores: + − × ÷ ( ) √ ∛ ! ** |x| ⌊x⌋ ⌈x⌉. É o único nível que aceita divisão com resultado não inteiro, como 5 ÷ 2.';

  @override
  String get levelIntermediateDesc => 'Operadores: + − × ÷ ( ) √ ∛ ! ** |x|.';

  @override
  String get levelAdvancedDesc => 'Operadores: + − × ÷ ( ) √ ! |x|.';

  @override
  String get levelHardDesc => 'Apenas + − × ÷ ( ) |x|.';

  @override
  String pointsPerNumber(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pontos por número',
      one: '1 ponto por número',
    );
    return '$_temp0';
  }

  @override
  String scoreChip(int score) {
    return '$score pts';
  }

  @override
  String numberLabel(String number) {
    return 'Número $number';
  }

  @override
  String get latexPreview => 'Como a fórmula é lida';

  @override
  String get editHint =>
      'Toque entre as peças para mover o cursor e escolha um operador. Toque em um operador da fórmula para devolvê-lo.';

  @override
  String get verify => 'Verificar';

  @override
  String get skip => 'Pular';

  @override
  String get clear => 'Limpar tudo';

  @override
  String get backspace => 'Apagar operador';

  @override
  String get cursorLeft => 'Cursor para a esquerda';

  @override
  String get cursorRight => 'Cursor para a direita';

  @override
  String get moveEquals => 'Mover o sinal de igual para o cursor';

  @override
  String removeOperator(String operator) {
    return 'Remover $operator';
  }

  @override
  String get opPlus => 'Adição';

  @override
  String get opMinus => 'Subtração ou sinal negativo';

  @override
  String get opTimes => 'Multiplicação';

  @override
  String get opDivide => 'Divisão';

  @override
  String get opLparen => 'Abre parêntese';

  @override
  String get opRparen => 'Fecha parêntese';

  @override
  String get opSqrt => 'Raiz quadrada';

  @override
  String get opCbrt => 'Raiz cúbica';

  @override
  String get opFactorial => 'Fatorial';

  @override
  String get opPower => 'Exponencial';

  @override
  String get opBar => 'Módulo (use um para abrir e outro para fechar)';

  @override
  String get opFloorL => 'Abre base (piso)';

  @override
  String get opFloorR => 'Fecha base (piso)';

  @override
  String get opCeilL => 'Abre teto';

  @override
  String get opCeilR => 'Fecha teto';

  @override
  String correct(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Correto! +$points pontos',
      one: 'Correto! +1 ponto',
    );
    return '$_temp0';
  }

  @override
  String notEqual(String left, String right) {
    return 'Ainda não: $left ≠ $right';
  }

  @override
  String get errMissingEquals => 'A fórmula precisa do sinal de igual.';

  @override
  String get errEmptySide =>
      'Os dois lados do sinal de igual precisam ter dígitos.';

  @override
  String get errMissingOperator =>
      'Falta um operador entre duas partes da fórmula.';

  @override
  String get errUnbalanced => 'Há parênteses, módulo, base ou teto sem par.';

  @override
  String get errSyntax => 'A fórmula está incompleta ou mal formada.';

  @override
  String get errDivisionByZero => 'Não é possível dividir por zero.';

  @override
  String get errNonIntegerDivision =>
      'Neste nível a divisão precisa ter resultado inteiro.';

  @override
  String get errInvalidFactorial =>
      'Fatorial só vale para inteiros não negativos.';

  @override
  String get errInvalidOperation =>
      'Operação inválida (como raiz de número negativo).';

  @override
  String get errTooLarge => 'O resultado ficou grande demais.';

  @override
  String get errOperatorNotAllowed =>
      'Há um operador que não é permitido neste nível.';

  @override
  String get skipTitle => 'Número pulado';

  @override
  String skipSolution(String number) {
    return 'Uma solução possível para $number:';
  }

  @override
  String get nextNumber => 'Próximo número';

  @override
  String get allSolved =>
      'Você resolveu todos os números deste nível. Escolha outro nível para continuar.';

  @override
  String get saveFailed =>
      'Não foi possível salvar na nuvem. Verifique a conexão.';

  @override
  String get loadingProgress => 'Buscando seu progresso…';

  @override
  String get loadError => 'Não foi possível carregar seus dados.';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get progressTitle => 'Seu progresso';

  @override
  String get totalScore => 'Pontuação';

  @override
  String get solvedTotal => 'Números resolvidos';

  @override
  String get solvedByLevel => 'Resolvidos por nível';

  @override
  String get noneSolved => 'Nenhum número resolvido neste nível ainda.';

  @override
  String get ranking => 'Ranking';

  @override
  String get rankingLoading => 'Carregando o ranking…';

  @override
  String get rankingError => 'Não foi possível carregar o ranking.';

  @override
  String get rankingEmpty => 'Ninguém pontuou ainda. Seja o primeiro!';

  @override
  String get you => 'você';

  @override
  String get refresh => 'Atualizar';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get appearance => 'Aparência';

  @override
  String get themeMode => 'Modo';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get fontSize => 'Tamanho da fonte';

  @override
  String get fontFamily => 'Tipo da fonte';

  @override
  String get fontSample => 'Exemplo: √(8 + 1) = 3';

  @override
  String get readyThemes => 'Temas prontos';

  @override
  String get seedColor => 'Cor semente';

  @override
  String get presetOcean => 'Oceano';

  @override
  String get presetForest => 'Floresta';

  @override
  String get presetSunset => 'Pôr do sol';

  @override
  String get presetGrape => 'Uva';

  @override
  String get presetGraphite => 'Grafite';

  @override
  String get presetCandy => 'Doce';

  @override
  String get sound => 'Som';

  @override
  String get soundSubtitle => 'Efeitos sonoros durante o jogo';

  @override
  String get soundTurnOn => 'Ligar o som';

  @override
  String get soundTurnOff => 'Desligar o som';

  @override
  String get account => 'Conta';

  @override
  String get signOut => 'Sair';

  @override
  String get helpTitle => 'Como jogar';

  @override
  String get helpGoal =>
      'Você recebe um número de quatro dígitos. Sem mudar a ordem dos dígitos, insira operadores e posicione o sinal de igual para formar uma igualdade verdadeira.';

  @override
  String get helpExample => 'Exemplo com 8131:';

  @override
  String get helpHowTitle => 'Montando a fórmula';

  @override
  String get helpHow1 => 'Toque entre as peças para posicionar o cursor.';

  @override
  String get helpHow2 =>
      'Toque em um operador do teclado para inseri-lo no cursor.';

  @override
  String get helpHow3 => 'O botão = move o sinal de igual para o cursor.';

  @override
  String get helpHow4 =>
      'Toque em um operador da fórmula para devolvê-lo ao teclado.';

  @override
  String get helpHow5 =>
      'Logo abaixo, a fórmula aparece em notação matemática: confira se ela é lida como você pretende.';

  @override
  String get helpHow6 =>
      'Achou difícil? Use Pular para ver uma solução e receber outro número.';

  @override
  String get helpLevelsTitle => 'Níveis';

  @override
  String get helpNotesTitle => 'Regras';

  @override
  String get helpNote1 =>
      'Os dígitos não podem ser juntados: 1 e 2 não formam 12.';

  @override
  String get helpNote2 =>
      'O sinal − também serve como negativo: −(2 − 5) vale 3.';

  @override
  String get helpNote3 =>
      'Raízes valem para tudo o que vem logo depois: √9! é a raiz de 9!.';

  @override
  String get helpNote4 =>
      'Números já resolvidos ficam guardados na sua conta e não voltam a aparecer.';

  @override
  String get commands => 'Comandos';

  @override
  String get attack => 'Atacar';

  @override
  String get attackHint => 'Verificar a igualdade (Enter)';

  @override
  String get flee => 'Fugir';

  @override
  String get fleeHint => 'Pular este número e ver uma solução';

  @override
  String get backspaceShort => 'Apagar';

  @override
  String get clearShort => 'Limpar';

  @override
  String battleIntro(String number) {
    return 'O número $number bloqueia o caminho! Monte uma igualdade verdadeira para vencê-lo.';
  }

  @override
  String victory(String number, int points) {
    return 'Vitória! O número $number foi vencido. +$points pts';
  }

  @override
  String monsterBlocks(String message) {
    return 'O monstro resistiu! $message';
  }

  @override
  String get presetClassic => 'Clássico 16-bit';

  @override
  String get close => 'Fechar';
}
