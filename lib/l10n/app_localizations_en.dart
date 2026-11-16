// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Equaliza';

  @override
  String get tagline =>
      'Use operators to turn four digits into a true equation.';

  @override
  String get groupMembers => 'Group members';

  @override
  String get language => 'Language';

  @override
  String get languagePortuguese => 'Portuguese';

  @override
  String get languageEnglish => 'English';

  @override
  String get demoSignIn => 'Enter demo mode';

  @override
  String get demoNotice =>
      'Demo mode: no Firebase, nothing is saved to the cloud.';

  @override
  String get navPlay => 'Play';

  @override
  String get navProgress => 'Progress';

  @override
  String get navSettings => 'Settings';

  @override
  String get navHelp => 'Help';

  @override
  String get level => 'Level';

  @override
  String get levelEasy => 'Easy';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String get levelHard => 'Hard';

  @override
  String get levelEasyDesc =>
      'Every operator: + − × ÷ ( ) √ ∛ ! ** |x| ⌊x⌋ ⌈x⌉. This is the only level that accepts divisions with a non-integer result, such as 5 ÷ 2.';

  @override
  String get levelIntermediateDesc => 'Operators: + − × ÷ ( ) √ ∛ ! ** |x|.';

  @override
  String get levelAdvancedDesc => 'Operators: + − × ÷ ( ) √ ! |x|.';

  @override
  String get levelHardDesc => 'Only + − × ÷ ( ) |x|.';

  @override
  String pointsPerNumber(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points per number',
      one: '1 point per number',
    );
    return '$_temp0';
  }

  @override
  String scoreChip(int score) {
    return '$score pts';
  }

  @override
  String numberLabel(String number) {
    return 'Number $number';
  }

  @override
  String get latexPreview => 'How the formula is read';

  @override
  String get editHint =>
      'Tap between the pieces to move the cursor, then pick an operator. Tap an operator in the formula to put it back.';

  @override
  String get verify => 'Check';

  @override
  String get skip => 'Skip';

  @override
  String get clear => 'Clear all';

  @override
  String get backspace => 'Delete operator';

  @override
  String get cursorLeft => 'Cursor left';

  @override
  String get cursorRight => 'Cursor right';

  @override
  String get moveEquals => 'Move the equals sign to the cursor';

  @override
  String removeOperator(String operator) {
    return 'Remove $operator';
  }

  @override
  String get opPlus => 'Addition';

  @override
  String get opMinus => 'Subtraction or negative sign';

  @override
  String get opTimes => 'Multiplication';

  @override
  String get opDivide => 'Division';

  @override
  String get opLparen => 'Open parenthesis';

  @override
  String get opRparen => 'Close parenthesis';

  @override
  String get opSqrt => 'Square root';

  @override
  String get opCbrt => 'Cube root';

  @override
  String get opFactorial => 'Factorial';

  @override
  String get opPower => 'Exponent';

  @override
  String get opBar => 'Absolute value (use one to open and one to close)';

  @override
  String get opFloorL => 'Open floor';

  @override
  String get opFloorR => 'Close floor';

  @override
  String get opCeilL => 'Open ceiling';

  @override
  String get opCeilR => 'Close ceiling';

  @override
  String correct(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Correct! +$points points',
      one: 'Correct! +1 point',
    );
    return '$_temp0';
  }

  @override
  String notEqual(String left, String right) {
    return 'Not yet: $left ≠ $right';
  }

  @override
  String get errMissingEquals => 'The formula needs an equals sign.';

  @override
  String get errEmptySide => 'Both sides of the equals sign need digits.';

  @override
  String get errMissingOperator =>
      'An operator is missing between two parts of the formula.';

  @override
  String get errUnbalanced =>
      'A parenthesis, absolute value, floor or ceiling is unmatched.';

  @override
  String get errSyntax => 'The formula is incomplete or malformed.';

  @override
  String get errDivisionByZero => 'You cannot divide by zero.';

  @override
  String get errNonIntegerDivision =>
      'At this level a division must have an integer result.';

  @override
  String get errInvalidFactorial =>
      'Factorial only works for non-negative integers.';

  @override
  String get errInvalidOperation =>
      'Invalid operation (such as the root of a negative number).';

  @override
  String get errTooLarge => 'The result is too large.';

  @override
  String get errOperatorNotAllowed =>
      'The formula has an operator that is not allowed at this level.';

  @override
  String get skipTitle => 'Number skipped';

  @override
  String skipSolution(String number) {
    return 'One possible solution for $number:';
  }

  @override
  String get nextNumber => 'Next number';

  @override
  String get allSolved =>
      'You solved every number at this level. Pick another level to keep playing.';

  @override
  String get saveFailed =>
      'Could not save to the cloud. Check your connection.';

  @override
  String get loadingProgress => 'Fetching your progress…';

  @override
  String get loadError => 'Could not load your data.';

  @override
  String get retry => 'Try again';

  @override
  String get progressTitle => 'Your progress';

  @override
  String get totalScore => 'Score';

  @override
  String get solvedTotal => 'Numbers solved';

  @override
  String get solvedByLevel => 'Solved by level';

  @override
  String get noneSolved => 'No numbers solved at this level yet.';

  @override
  String get ranking => 'Leaderboard';

  @override
  String get rankingLoading => 'Loading the leaderboard…';

  @override
  String get rankingError => 'Could not load the leaderboard.';

  @override
  String get rankingEmpty => 'Nobody has scored yet. Be the first!';

  @override
  String get you => 'you';

  @override
  String get refresh => 'Refresh';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeMode => 'Mode';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get fontSize => 'Font size';

  @override
  String get fontFamily => 'Font family';

  @override
  String get fontSample => 'Sample: √(8 + 1) = 3';

  @override
  String get readyThemes => 'Ready-made themes';

  @override
  String get seedColor => 'Seed color';

  @override
  String get presetOcean => 'Ocean';

  @override
  String get presetForest => 'Forest';

  @override
  String get presetSunset => 'Sunset';

  @override
  String get presetGrape => 'Grape';

  @override
  String get presetGraphite => 'Graphite';

  @override
  String get presetCandy => 'Candy';

  @override
  String get sound => 'Sound';

  @override
  String get soundSubtitle => 'Sound effects while playing';

  @override
  String get soundTurnOn => 'Turn sound on';

  @override
  String get soundTurnOff => 'Turn sound off';

  @override
  String get account => 'Account';

  @override
  String get signOut => 'Sign out';

  @override
  String get helpTitle => 'How to play';

  @override
  String get helpGoal =>
      'You get a four-digit number. Without changing the order of the digits, insert operators and place the equals sign to build a true equation.';

  @override
  String get helpExample => 'Example with 8131:';

  @override
  String get helpHowTitle => 'Building the formula';

  @override
  String get helpHow1 => 'Tap between the pieces to place the cursor.';

  @override
  String get helpHow2 =>
      'Tap an operator on the keypad to insert it at the cursor.';

  @override
  String get helpHow3 => 'The = button moves the equals sign to the cursor.';

  @override
  String get helpHow4 =>
      'Tap an operator in the formula to send it back to the keypad.';

  @override
  String get helpHow5 =>
      'Right below, the formula is shown in math notation: check that it reads the way you intend.';

  @override
  String get helpHow6 =>
      'Too hard? Use Skip to see a solution and get another number.';

  @override
  String get helpLevelsTitle => 'Levels';

  @override
  String get helpNotesTitle => 'Rules';

  @override
  String get helpNote1 => 'Digits cannot be joined: 1 and 2 do not make 12.';

  @override
  String get helpNote2 =>
      'The − sign also works as a negative: −(2 − 5) equals 3.';

  @override
  String get helpNote3 =>
      'Roots apply to everything right after them: √9! is the root of 9!.';

  @override
  String get helpNote4 =>
      'Solved numbers are stored in your account and never show up again.';

  @override
  String get commands => 'Commands';

  @override
  String get attack => 'Attack';

  @override
  String get attackHint => 'Check the equation (Enter)';

  @override
  String get flee => 'Run';

  @override
  String get fleeHint => 'Skip this number and see a solution';

  @override
  String get backspaceShort => 'Erase';

  @override
  String get clearShort => 'Clear';

  @override
  String battleIntro(String number) {
    return 'Number $number blocks the way! Build a true equation to defeat it.';
  }

  @override
  String victory(String number, int points) {
    return 'Victory! Number $number is defeated. +$points pts';
  }

  @override
  String monsterBlocks(String message) {
    return 'The monster resisted! $message';
  }

  @override
  String get presetClassic => 'Classic 16-bit';

  @override
  String get close => 'Close';
}
