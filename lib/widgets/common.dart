import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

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

class LanguagePicker extends ConsumerWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = Localizations.localeOf(context).languageCode;
    final options = [
      ('pt', 'BR', l10n.languagePortuguese),
      ('en', 'US', l10n.languageEnglish),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (final (code, country, name) in options)
          ChoiceChip(
            selected: current == code,
            showCheckmark: false,
            avatar: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: CountryFlag.fromCountryCode(
                country,
                theme: const ImageTheme(width: 24, height: 16),
              ),
            ),
            label: Text(name),
            onSelected: (_) =>
                ref.read(settingsProvider.notifier).setLocale(Locale(code)),
          ),
      ],
    );
  }
}
