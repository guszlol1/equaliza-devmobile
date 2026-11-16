import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/settings_provider.dart';

// tema rpg 16-bit: as janelas usam a cor semente, então trocar a semente recolore tudo
class RpgStyle extends ThemeExtension<RpgStyle> {
  const RpgStyle({
    required this.window,
    required this.windowBorder,
    required this.outline,
    required this.highlight,
    required this.windowTheme,
  });

  final Color window;

  final Color windowBorder;

  final Color outline;

  final Color highlight;

  // tema escuro usado dentro das janelas
  final ThemeData windowTheme;

  static RpgStyle of(BuildContext context) =>
      Theme.of(context).extension<RpgStyle>()!;

  @override
  RpgStyle copyWith() => this;

  @override
  RpgStyle lerp(RpgStyle? other, double t) => other ?? this;
}

const _gold = Color(0xFFFFD75E);
const _ink = Color(0xFF0E0E1C);

ThemeData _base(AppSettings settings, ColorScheme scheme) {
  const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(4)),
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  // fontes de pixel não têm ∛ ⌊ ⌈ ≠; estas cobrem o que faltar
  final fallback = [
    GoogleFonts.notoSansMath().fontFamily!,
    GoogleFonts.notoSansSymbols().fontFamily!,
  ];
  final text = GoogleFonts.getTextTheme(settings.fontFamily, base.textTheme)
      .apply(fontFamilyFallback: fallback);
  final side = BorderSide(color: scheme.onSurface, width: 2);
  return base.copyWith(
    textTheme: text,
    scaffoldBackgroundColor: scheme.surface,
    chipTheme: base.chipTheme.copyWith(shape: shape, side: side),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: shape, side: side),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(shape: shape, side: side),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(shape: shape),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(shape: shape, side: side),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(shape: shape, side: side),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.zero),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: shape.copyWith(side: BorderSide(color: scheme.surface, width: 3)),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: _ink,
        border: Border.all(color: Colors.white, width: 2),
      ),
      textStyle: text.bodySmall?.copyWith(color: Colors.white),
    ),
  );
}

ThemeData buildRpgTheme(AppSettings settings, Brightness brightness) {
  ColorScheme schemeFor(Brightness b) => ColorScheme.fromSeed(
        seedColor: settings.seedColor,
        brightness: b,
        dynamicSchemeVariant: settings.variant,
      );

  final windowScheme = schemeFor(Brightness.dark);
  // cor da janela vem da semente, com brilho limitado para o texto branco ficar legível
  final hsl = HSLColor.fromColor(settings.seedColor);
  final window = hsl
      .withLightness(hsl.lightness.clamp(0.28, 0.40))
      .withSaturation(hsl.saturation.clamp(0.35, 0.75))
      .toColor();
  final windowTheme = _base(
    settings,
    windowScheme.copyWith(surface: window, primary: _gold, onPrimary: _ink),
  );

  final scheme = schemeFor(brightness);
  final theme = _base(
    settings,
    brightness == Brightness.dark
        ? scheme.copyWith(surface: Color.lerp(_ink, window, 0.25))
        : scheme,
  );
  return theme.copyWith(
    extensions: [
      RpgStyle(
        window: window,
        windowBorder: const Color(0xFFF2F2F2),
        outline: _ink,
        highlight: _gold,
        windowTheme: windowTheme,
      ),
    ],
  );
}

class RpgWindow extends StatelessWidget {
  const RpgWindow({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.title,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  final String? title;

  @override
  Widget build(BuildContext context) {
    final rpg = RpgStyle.of(context);
    return Theme(
      data: rpg.windowTheme.copyWith(extensions: [rpg]),
      child: Builder(
        builder: (context) {
          final textTheme = Theme.of(context).textTheme;
          return DecoratedBox(
            decoration: BoxDecoration(
              color: rpg.outline,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Container(
              margin: const EdgeInsets.all(2),
              padding: padding,
              decoration: BoxDecoration(
                color: rpg.window,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: rpg.windowBorder, width: 3),
              ),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: rpg.windowTheme.colorScheme.onSurface),
                child: title == null
                    ? child
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title!,
                            style: textTheme.titleMedium
                                ?.copyWith(color: rpg.highlight),
                          ),
                          const SizedBox(height: 12),
                          Flexible(child: child),
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class RpgDialog extends StatelessWidget {
  const RpgDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });

  final String title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: RpgWindow(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
          title: title,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(child: SingleChildScrollView(child: content)),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                children: actions,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// item de menu: mostra o cursor ▶ no hover, no foco ou quando selected
class RpgCommand extends StatefulWidget {
  const RpgCommand({
    super.key,
    required this.child,
    required this.onTap,
    this.tooltip,
    this.selected = false,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool selected;
  final Color? color;

  @override
  State<RpgCommand> createState() => _RpgCommandState();
}

class _RpgCommandState extends State<RpgCommand>
    with SingleTickerProviderStateMixin {
  bool _hover = false;
  late final _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rpg = RpgStyle.of(context);
    final enabled = widget.onTap != null;
    final showCursor = enabled && (_hover || widget.selected);
    final content = InkWell(
      onTap: widget.onTap,
      onHover: (h) => setState(() => _hover = h),
      onFocusChange: (f) => setState(() => _hover = f),
      borderRadius: BorderRadius.circular(4),
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 18,
                child: showCursor
                    ? FadeTransition(
                        opacity: _blink,
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: rpg.highlight,
                          size: 16,
                        ),
                      )
                    : null,
              ),
              DefaultTextStyle.merge(
                style: TextStyle(color: widget.color),
                child: IconTheme.merge(
                  data: IconThemeData(color: widget.color),
                  child: widget.child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return widget.tooltip == null
        ? content
        : Tooltip(message: widget.tooltip!, child: content);
  }
}
