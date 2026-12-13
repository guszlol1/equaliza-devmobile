import 'package:flutter/widgets.dart';

import '../core/difficulty.dart';
import '../core/expression.dart';
import '../core/level.dart';
import '../core/palette.dart';
import '../core/token.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

// traduções de níveis, erros e operadores
extension L10nDomain on AppLocalizations {
  String levelName(Level level) => switch (level) {
        Level.easy => levelEasy,
        Level.intermediate => levelIntermediate,
        Level.advanced => levelAdvanced,
        Level.hard => levelHard,
      };

  String difficultyName(NumberDifficulty d) => switch (d) {
        NumberDifficulty.easy => levelEasy,
        NumberDifficulty.intermediate => levelIntermediate,
        NumberDifficulty.hard => levelHard,
        NumberDifficulty.veryHard => difficultyVeryHard,
        NumberDifficulty.hardest => difficultyHardest,
      };

  String levelDescription(Level level) => switch (level) {
        Level.easy => levelEasyDesc,
        Level.intermediate => levelIntermediateDesc,
        Level.advanced => levelAdvancedDesc,
        Level.hard => levelHardDesc,
      };

  String errorText(ExprError error) => switch (error) {
        ExprError.missingEquals => errMissingEquals,
        ExprError.emptySide => errEmptySide,
        ExprError.missingOperator => errMissingOperator,
        ExprError.unbalanced => errUnbalanced,
        ExprError.syntax => errSyntax,
        ExprError.divisionByZero => errDivisionByZero,
        ExprError.nonIntegerDivision => errNonIntegerDivision,
        ExprError.invalidFactorial => errInvalidFactorial,
        ExprError.invalidOperation => errInvalidOperation,
        ExprError.tooLarge => errTooLarge,
        ExprError.operatorNotAllowed => errOperatorNotAllowed,
      };

  // nome de uma peça da fórmula; as duas pontas de um par têm o mesmo nome
  String operatorName(TokenType type) => paletteName(PaletteItem.ofToken(type));

  String paletteName(PaletteItem item) => switch (item) {
        PaletteItem.plus => opPlus,
        PaletteItem.minus => opMinus,
        PaletteItem.times => opTimes,
        PaletteItem.divide => opDivide,
        PaletteItem.paren => opParen,
        PaletteItem.sqrt => opSqrt,
        PaletteItem.cbrt => opCbrt,
        PaletteItem.factorial => opFactorial,
        PaletteItem.power => opPower,
        PaletteItem.bar => opBar,
        PaletteItem.floor => opFloor,
        PaletteItem.ceil => opCeil,
        PaletteItem.equals => opEquals,
      };

  String presetName(String id) => switch (id) {
        'classic' => presetClassic,
        'ocean' => presetOcean,
        'forest' => presetForest,
        'sunset' => presetSunset,
        'grape' => presetGrape,
        'graphite' => presetGraphite,
        _ => presetCandy,
      };
}
