import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../config/languages.dart';
import '../core/palette.dart';
import '../core/token.dart';
import '../l10n/l10n_ext.dart';
import '../providers/settings_provider.dart';

class AppLoading extends StatelessWidget {
  const AppLoading({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SpinKitFoldingCube(color: scheme.primary, size: 44),
          const SizedBox(height: 28),
          Text(message, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 48, color: scheme.error),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class LatexView extends StatelessWidget {
  const LatexView(this.tex, {super.key, this.fontSize = 30, this.color});

  final String tex;
  final double fontSize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Math.tex(
        tex,
        mathStyle: MathStyle.display,
        textStyle: TextStyle(
          fontSize: MediaQuery.textScalerOf(context).scale(fontSize),
          color: color ?? scheme.onSurface,
        ),
        onErrorFallback: (error) => Text(
          tex,
          style: TextStyle(color: scheme.error),
        ),
      ),
    );
  }
}

// desenha o operador com as fontes do latex para ∛ ⌊ ⌈ aparecerem iguais em todo lugar
class OperatorSymbol extends StatelessWidget {
  const OperatorSymbol(this.type, {super.key, required this.color});

  final TokenType type;
  final Color color;

  static String _tex(TokenType type) => switch (type) {
        TokenType.plus => '+',
        TokenType.minus => '-',
        TokenType.times => r'\times',
        TokenType.divide => r'\div',
        TokenType.lparen => '(',
        TokenType.rparen => ')',
        TokenType.sqrt => r'\sqrt{\ }',
        TokenType.cbrt => r'\sqrt[3]{\ }',
        TokenType.factorial => '!',
        TokenType.power => r'\ast\ast',
        TokenType.bar => r'\vert',
        TokenType.floorL => r'\lfloor',
        TokenType.floorR => r'\rfloor',
        TokenType.ceilL => r'\lceil',
        TokenType.ceilR => r'\rceil',
        TokenType.equals => '=',
        TokenType.digit => '',
      };

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.headlineSmall?.fontSize ?? 24;
    return Math.tex(
      _tex(type),
      textStyle: TextStyle(
        fontSize: MediaQuery.textScalerOf(context).scale(base),
        color: color,
      ),
      onErrorFallback: (error) =>
          Text(Token(type).symbol, style: TextStyle(color: color)),
    );
  }
}

// símbolo de uma peça da bandeja; os pares aparecem com as duas pontas
class PaletteSymbol extends StatelessWidget {
  const PaletteSymbol(this.item, {super.key, required this.color});

  final PaletteItem item;
  final Color color;

  static String _tex(PaletteItem item) => switch (item) {
        PaletteItem.paren => r'(\ \ )',
        PaletteItem.bar => r'\vert\ \ \vert',
        PaletteItem.floor => r'\lfloor\ \ \rfloor',
        PaletteItem.ceil => r'\lceil\ \ \rceil',
        _ => '',
      };

  @override
  Widget build(BuildContext context) {
    if (!item.isPair) return OperatorSymbol(item.type, color: color);
    final base = Theme.of(context).textTheme.headlineSmall?.fontSize ?? 24;
    return Math.tex(
      _tex(item),
      textStyle: TextStyle(
        fontSize: MediaQuery.textScalerOf(context).scale(base),
        color: color,
      ),
      onErrorFallback: (error) => Text(
        '${Token(item.type).symbol} ${Token(item.closeType!).symbol}',
        style: TextStyle(color: color),
      ),
    );
  }
}

// escolha do idioma com as bandeiras
class LanguagePicker extends ConsumerWidget {
  const LanguagePicker({super.key, this.onSelected});

  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = Localizations.localeOf(context).languageCode;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        for (final language in appLanguages)
          Semantics(
            label: language.name,
            child: ChoiceChip(
              selected: current == language.code,
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
              avatar: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: CountryFlag.fromCountryCode(
                  language.country,
                  theme: const ImageTheme(width: 24, height: 16),
                ),
              ),
              label: Text(language.name),
              onSelected: (_) {
                ref
                    .read(settingsProvider.notifier)
                    .setLocale(Locale(language.code));
                onSelected?.call();
              },
            ),
          ),
      ],
    );
  }
}

// botão com a bandeira do idioma atual; abre a lista completa
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    final current = appLanguages.firstWhere(
      (l) => l.code == code,
      orElse: () => appLanguages.firstWhere((l) => l.code == 'en'),
    );
    return ActionChip(
      avatar: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: CountryFlag.fromCountryCode(
          current.country,
          theme: const ImageTheme(width: 24, height: 16),
        ),
      ),
      label: Text(current.name),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(dialogContext.l10n.language),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: LanguagePicker(
                onSelected: () => Navigator.of(dialogContext).pop(),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(dialogContext.l10n.close),
            ),
          ],
        ),
      ),
    );
  }
}
