import 'package:flutter/widgets.dart';

import '../core/expression.dart';
import '../core/level.dart';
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

  String operatorName(TokenType type) => switch (type) {
        TokenType.plus => opPlus,
        TokenType.minus => opMinus,
        TokenType.times => opTimes,
        TokenType.divide => opDivide,
        TokenType.lparen => opLparen,
        TokenType.rparen => opRparen,
        TokenType.sqrt => opSqrt,
        TokenType.cbrt => opCbrt,
        TokenType.factorial => opFactorial,
        TokenType.power => opPower,
        TokenType.bar => opBar,
        TokenType.floorL => opFloorL,
        TokenType.floorR => opFloorR,
        TokenType.ceilL => opCeilL,
        TokenType.ceilR => opCeilR,
        TokenType.equals => moveEquals,
        TokenType.digit => '',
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
