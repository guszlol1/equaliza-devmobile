import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'Equaliza'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In pt, this message translates to:
  /// **'Use os operadores para transformar quatro dígitos em uma igualdade verdadeira.'**
  String get tagline;

  /// No description provided for @groupMembers.
  ///
  /// In pt, this message translates to:
  /// **'Integrantes do grupo'**
  String get groupMembers;

  /// No description provided for @language.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @languagePortuguese.
  ///
  /// In pt, this message translates to:
  /// **'Português'**
  String get languagePortuguese;

  /// No description provided for @languageEnglish.
  ///
  /// In pt, this message translates to:
  /// **'Inglês'**
  String get languageEnglish;

  /// No description provided for @demoSignIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrar no modo demonstração'**
  String get demoSignIn;

  /// No description provided for @demoNotice.
  ///
  /// In pt, this message translates to:
  /// **'Modo demonstração: sem Firebase, nada é salvo na nuvem.'**
  String get demoNotice;

  /// No description provided for @navPlay.
  ///
  /// In pt, this message translates to:
  /// **'Jogar'**
  String get navPlay;

  /// No description provided for @navProgress.
  ///
  /// In pt, this message translates to:
  /// **'Progresso'**
  String get navProgress;

  /// No description provided for @navSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get navSettings;

  /// No description provided for @navHelp.
  ///
  /// In pt, this message translates to:
  /// **'Ajuda'**
  String get navHelp;

  /// No description provided for @level.
  ///
  /// In pt, this message translates to:
  /// **'Nível'**
  String get level;

  /// No description provided for @levelEasy.
  ///
  /// In pt, this message translates to:
  /// **'Fácil'**
  String get levelEasy;

  /// No description provided for @levelIntermediate.
  ///
  /// In pt, this message translates to:
  /// **'Intermediário'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In pt, this message translates to:
  /// **'Avançado'**
  String get levelAdvanced;

  /// No description provided for @levelHard.
  ///
  /// In pt, this message translates to:
  /// **'Difícil'**
  String get levelHard;

  /// No description provided for @levelEasyDesc.
  ///
  /// In pt, this message translates to:
  /// **'Todos os operadores: + − × ÷ ( ) √ ∛ ! ** |x| ⌊x⌋ ⌈x⌉. É o único nível que aceita divisão com resultado não inteiro, como 5 ÷ 2.'**
  String get levelEasyDesc;

  /// No description provided for @levelIntermediateDesc.
  ///
  /// In pt, this message translates to:
  /// **'Operadores: + − × ÷ ( ) √ ∛ ! ** |x|.'**
  String get levelIntermediateDesc;

  /// No description provided for @levelAdvancedDesc.
  ///
  /// In pt, this message translates to:
  /// **'Operadores: + − × ÷ ( ) √ ! |x|.'**
  String get levelAdvancedDesc;

  /// No description provided for @levelHardDesc.
  ///
  /// In pt, this message translates to:
  /// **'Apenas + − × ÷ ( ) |x|.'**
  String get levelHardDesc;

  /// No description provided for @pointsPerNumber.
  ///
  /// In pt, this message translates to:
  /// **'{points, plural, =1{1 ponto por número} other{{points} pontos por número}}'**
  String pointsPerNumber(int points);

  /// No description provided for @scoreChip.
  ///
  /// In pt, this message translates to:
  /// **'{score} pts'**
  String scoreChip(int score);

  /// No description provided for @numberLabel.
  ///
  /// In pt, this message translates to:
  /// **'Número {number}'**
  String numberLabel(String number);

  /// No description provided for @latexPreview.
  ///
  /// In pt, this message translates to:
  /// **'Como a fórmula é lida'**
  String get latexPreview;

  /// No description provided for @editHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque entre as peças para mover o cursor e escolha um operador. Toque em um operador da fórmula para devolvê-lo.'**
  String get editHint;

  /// No description provided for @verify.
  ///
  /// In pt, this message translates to:
  /// **'Verificar'**
  String get verify;

  /// No description provided for @skip.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get skip;

  /// No description provided for @clear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar tudo'**
  String get clear;

  /// No description provided for @backspace.
  ///
  /// In pt, this message translates to:
  /// **'Apagar operador'**
  String get backspace;

  /// No description provided for @cursorLeft.
  ///
  /// In pt, this message translates to:
  /// **'Cursor para a esquerda'**
  String get cursorLeft;

  /// No description provided for @cursorRight.
  ///
  /// In pt, this message translates to:
  /// **'Cursor para a direita'**
  String get cursorRight;

  /// No description provided for @moveEquals.
  ///
  /// In pt, this message translates to:
  /// **'Mover o sinal de igual para o cursor'**
  String get moveEquals;

  /// No description provided for @removeOperator.
  ///
  /// In pt, this message translates to:
  /// **'Remover {operator}'**
  String removeOperator(String operator);

  /// No description provided for @opPlus.
  ///
  /// In pt, this message translates to:
  /// **'Adição'**
  String get opPlus;

  /// No description provided for @opMinus.
  ///
  /// In pt, this message translates to:
  /// **'Subtração ou sinal negativo'**
  String get opMinus;

  /// No description provided for @opTimes.
  ///
  /// In pt, this message translates to:
  /// **'Multiplicação'**
  String get opTimes;

  /// No description provided for @opDivide.
  ///
  /// In pt, this message translates to:
  /// **'Divisão'**
  String get opDivide;

  /// No description provided for @opLparen.
  ///
  /// In pt, this message translates to:
  /// **'Abre parêntese'**
  String get opLparen;

  /// No description provided for @opRparen.
  ///
  /// In pt, this message translates to:
  /// **'Fecha parêntese'**
  String get opRparen;

  /// No description provided for @opSqrt.
  ///
  /// In pt, this message translates to:
  /// **'Raiz quadrada'**
  String get opSqrt;

  /// No description provided for @opCbrt.
  ///
  /// In pt, this message translates to:
  /// **'Raiz cúbica'**
  String get opCbrt;

  /// No description provided for @opFactorial.
  ///
  /// In pt, this message translates to:
  /// **'Fatorial'**
  String get opFactorial;

  /// No description provided for @opPower.
  ///
  /// In pt, this message translates to:
  /// **'Exponencial'**
  String get opPower;

  /// No description provided for @opBar.
  ///
  /// In pt, this message translates to:
  /// **'Módulo (use um para abrir e outro para fechar)'**
  String get opBar;

  /// No description provided for @opFloorL.
  ///
  /// In pt, this message translates to:
  /// **'Abre base (piso)'**
  String get opFloorL;

  /// No description provided for @opFloorR.
  ///
  /// In pt, this message translates to:
  /// **'Fecha base (piso)'**
  String get opFloorR;

  /// No description provided for @opCeilL.
  ///
  /// In pt, this message translates to:
  /// **'Abre teto'**
  String get opCeilL;

  /// No description provided for @opCeilR.
  ///
  /// In pt, this message translates to:
  /// **'Fecha teto'**
  String get opCeilR;

  /// No description provided for @correct.
  ///
  /// In pt, this message translates to:
  /// **'{points, plural, =1{Correto! +1 ponto} other{Correto! +{points} pontos}}'**
  String correct(int points);

  /// No description provided for @notEqual.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não: {left} ≠ {right}'**
  String notEqual(String left, String right);

  /// No description provided for @errMissingEquals.
  ///
  /// In pt, this message translates to:
  /// **'A fórmula precisa do sinal de igual.'**
  String get errMissingEquals;

  /// No description provided for @errEmptySide.
  ///
  /// In pt, this message translates to:
  /// **'Os dois lados do sinal de igual precisam ter dígitos.'**
  String get errEmptySide;

  /// No description provided for @errMissingOperator.
  ///
  /// In pt, this message translates to:
  /// **'Falta um operador entre duas partes da fórmula.'**
  String get errMissingOperator;

  /// No description provided for @errUnbalanced.
  ///
  /// In pt, this message translates to:
  /// **'Há parênteses, módulo, base ou teto sem par.'**
  String get errUnbalanced;

  /// No description provided for @errSyntax.
  ///
  /// In pt, this message translates to:
  /// **'A fórmula está incompleta ou mal formada.'**
  String get errSyntax;

  /// No description provided for @errDivisionByZero.
  ///
  /// In pt, this message translates to:
  /// **'Não é possível dividir por zero.'**
  String get errDivisionByZero;

  /// No description provided for @errNonIntegerDivision.
  ///
  /// In pt, this message translates to:
  /// **'Neste nível a divisão precisa ter resultado inteiro.'**
  String get errNonIntegerDivision;

  /// No description provided for @errInvalidFactorial.
  ///
  /// In pt, this message translates to:
  /// **'Fatorial só vale para inteiros não negativos.'**
  String get errInvalidFactorial;

  /// No description provided for @errInvalidOperation.
  ///
  /// In pt, this message translates to:
  /// **'Operação inválida (como raiz de número negativo).'**
  String get errInvalidOperation;

  /// No description provided for @errTooLarge.
  ///
  /// In pt, this message translates to:
  /// **'O resultado ficou grande demais.'**
  String get errTooLarge;

  /// No description provided for @errOperatorNotAllowed.
  ///
  /// In pt, this message translates to:
  /// **'Há um operador que não é permitido neste nível.'**
  String get errOperatorNotAllowed;

  /// No description provided for @skipTitle.
  ///
  /// In pt, this message translates to:
  /// **'Número pulado'**
  String get skipTitle;

  /// No description provided for @skipSolution.
  ///
  /// In pt, this message translates to:
  /// **'Uma solução possível para {number}:'**
  String skipSolution(String number);

  /// No description provided for @nextNumber.
  ///
  /// In pt, this message translates to:
  /// **'Próximo número'**
  String get nextNumber;

  /// No description provided for @allSolved.
  ///
  /// In pt, this message translates to:
  /// **'Você resolveu todos os números deste nível. Escolha outro nível para continuar.'**
  String get allSolved;

  /// No description provided for @saveFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar na nuvem. Verifique a conexão.'**
  String get saveFailed;

  /// No description provided for @loadingProgress.
  ///
  /// In pt, this message translates to:
  /// **'Buscando seu progresso…'**
  String get loadingProgress;

  /// No description provided for @loadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar seus dados.'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get retry;

  /// No description provided for @progressTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu progresso'**
  String get progressTitle;

  /// No description provided for @totalScore.
  ///
  /// In pt, this message translates to:
  /// **'Pontuação'**
  String get totalScore;

  /// No description provided for @solvedTotal.
  ///
  /// In pt, this message translates to:
  /// **'Números resolvidos'**
  String get solvedTotal;

  /// No description provided for @solvedByLevel.
  ///
  /// In pt, this message translates to:
  /// **'Resolvidos por nível'**
  String get solvedByLevel;

  /// No description provided for @noneSolved.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum número resolvido neste nível ainda.'**
  String get noneSolved;

  /// No description provided for @ranking.
  ///
  /// In pt, this message translates to:
  /// **'Ranking'**
  String get ranking;

  /// No description provided for @rankingLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando o ranking…'**
  String get rankingLoading;

  /// No description provided for @rankingError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o ranking.'**
  String get rankingError;

  /// No description provided for @rankingEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém pontuou ainda. Seja o primeiro!'**
  String get rankingEmpty;

  /// No description provided for @you.
  ///
  /// In pt, this message translates to:
  /// **'você'**
  String get you;

  /// No description provided for @refresh.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar'**
  String get refresh;

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settingsTitle;

  /// No description provided for @appearance.
  ///
  /// In pt, this message translates to:
  /// **'Aparência'**
  String get appearance;

  /// No description provided for @themeMode.
  ///
  /// In pt, this message translates to:
  /// **'Modo'**
  String get themeMode;

  /// No description provided for @themeSystem.
  ///
  /// In pt, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get themeDark;

  /// No description provided for @fontSize.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho da fonte'**
  String get fontSize;

  /// No description provided for @fontFamily.
  ///
  /// In pt, this message translates to:
  /// **'Tipo da fonte'**
  String get fontFamily;

  /// No description provided for @fontSample.
  ///
  /// In pt, this message translates to:
  /// **'Exemplo: √(8 + 1) = 3'**
  String get fontSample;

  /// No description provided for @readyThemes.
  ///
  /// In pt, this message translates to:
  /// **'Temas prontos'**
  String get readyThemes;

  /// No description provided for @seedColor.
  ///
  /// In pt, this message translates to:
  /// **'Cor semente'**
  String get seedColor;

  /// No description provided for @presetOcean.
  ///
  /// In pt, this message translates to:
  /// **'Oceano'**
  String get presetOcean;

  /// No description provided for @presetForest.
  ///
  /// In pt, this message translates to:
  /// **'Floresta'**
  String get presetForest;

  /// No description provided for @presetSunset.
  ///
  /// In pt, this message translates to:
  /// **'Pôr do sol'**
  String get presetSunset;

  /// No description provided for @presetGrape.
  ///
  /// In pt, this message translates to:
  /// **'Uva'**
  String get presetGrape;

  /// No description provided for @presetGraphite.
  ///
  /// In pt, this message translates to:
  /// **'Grafite'**
  String get presetGraphite;

  /// No description provided for @presetCandy.
  ///
  /// In pt, this message translates to:
  /// **'Doce'**
  String get presetCandy;

  /// No description provided for @sound.
  ///
  /// In pt, this message translates to:
  /// **'Som'**
  String get sound;

  /// No description provided for @soundSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Efeitos sonoros durante o jogo'**
  String get soundSubtitle;

  /// No description provided for @soundTurnOn.
  ///
  /// In pt, this message translates to:
  /// **'Ligar o som'**
  String get soundTurnOn;

  /// No description provided for @soundTurnOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligar o som'**
  String get soundTurnOff;

  /// No description provided for @account.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get account;

  /// No description provided for @signOut.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get signOut;

  /// No description provided for @helpTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como jogar'**
  String get helpTitle;

  /// No description provided for @helpGoal.
  ///
  /// In pt, this message translates to:
  /// **'Você recebe um número de quatro dígitos. Sem mudar a ordem dos dígitos, insira operadores e posicione o sinal de igual para formar uma igualdade verdadeira.'**
  String get helpGoal;

  /// No description provided for @helpExample.
  ///
  /// In pt, this message translates to:
  /// **'Exemplo com 8131:'**
  String get helpExample;

  /// No description provided for @helpHowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Montando a fórmula'**
  String get helpHowTitle;

  /// No description provided for @helpHow1.
  ///
  /// In pt, this message translates to:
  /// **'Toque entre as peças para posicionar o cursor.'**
  String get helpHow1;

  /// No description provided for @helpHow2.
  ///
  /// In pt, this message translates to:
  /// **'Toque em um operador do teclado para inseri-lo no cursor.'**
  String get helpHow2;

  /// No description provided for @helpHow3.
  ///
  /// In pt, this message translates to:
  /// **'O botão = move o sinal de igual para o cursor.'**
  String get helpHow3;

  /// No description provided for @helpHow4.
  ///
  /// In pt, this message translates to:
  /// **'Toque em um operador da fórmula para devolvê-lo ao teclado.'**
  String get helpHow4;

  /// No description provided for @helpHow5.
  ///
  /// In pt, this message translates to:
  /// **'Logo abaixo, a fórmula aparece em notação matemática: confira se ela é lida como você pretende.'**
  String get helpHow5;

  /// No description provided for @helpHow6.
  ///
  /// In pt, this message translates to:
  /// **'Achou difícil? Use Pular para ver uma solução e receber outro número.'**
  String get helpHow6;

  /// No description provided for @helpLevelsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Níveis'**
  String get helpLevelsTitle;

  /// No description provided for @helpNotesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Regras'**
  String get helpNotesTitle;

  /// No description provided for @helpNote1.
  ///
  /// In pt, this message translates to:
  /// **'Os dígitos não podem ser juntados: 1 e 2 não formam 12.'**
  String get helpNote1;

  /// No description provided for @helpNote2.
  ///
  /// In pt, this message translates to:
  /// **'O sinal − também serve como negativo: −(2 − 5) vale 3.'**
  String get helpNote2;

  /// No description provided for @helpNote3.
  ///
  /// In pt, this message translates to:
  /// **'Raízes valem para tudo o que vem logo depois: √9! é a raiz de 9!.'**
  String get helpNote3;

  /// No description provided for @helpNote4.
  ///
  /// In pt, this message translates to:
  /// **'Números já resolvidos ficam guardados na sua conta e não voltam a aparecer.'**
  String get helpNote4;

  /// No description provided for @commands.
  ///
  /// In pt, this message translates to:
  /// **'Comandos'**
  String get commands;

  /// No description provided for @attack.
  ///
  /// In pt, this message translates to:
  /// **'Atacar'**
  String get attack;

  /// No description provided for @attackHint.
  ///
  /// In pt, this message translates to:
  /// **'Verificar a igualdade (Enter)'**
  String get attackHint;

  /// No description provided for @flee.
  ///
  /// In pt, this message translates to:
  /// **'Fugir'**
  String get flee;

  /// No description provided for @fleeHint.
  ///
  /// In pt, this message translates to:
  /// **'Pular este número e ver uma solução'**
  String get fleeHint;

  /// No description provided for @backspaceShort.
  ///
  /// In pt, this message translates to:
  /// **'Apagar'**
  String get backspaceShort;

  /// No description provided for @clearShort.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get clearShort;

  /// No description provided for @battleIntro.
  ///
  /// In pt, this message translates to:
  /// **'O número {number} bloqueia o caminho! Monte uma igualdade verdadeira para vencê-lo.'**
  String battleIntro(String number);

  /// No description provided for @victory.
  ///
  /// In pt, this message translates to:
  /// **'Vitória! O número {number} foi vencido. +{points} pts'**
  String victory(String number, int points);

  /// No description provided for @monsterBlocks.
  ///
  /// In pt, this message translates to:
  /// **'O monstro resistiu! {message}'**
  String monsterBlocks(String message);

  /// No description provided for @presetClassic.
  ///
  /// In pt, this message translates to:
  /// **'Clássico 16-bit'**
  String get presetClassic;

  /// No description provided for @close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
