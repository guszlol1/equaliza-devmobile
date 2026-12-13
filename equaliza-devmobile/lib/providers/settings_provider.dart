import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// carregado no main antes de iniciar o app
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Sobrescrito no main()'),
);

class ThemePreset {
  const ThemePreset(this.id, this.seed, this.variant);

  final String id;
  final Color seed;
  final DynamicSchemeVariant variant;
}

const themePresets = <ThemePreset>[
  ThemePreset('classic', Color(0xFF2747B0), DynamicSchemeVariant.fidelity),
  ThemePreset('ocean', Color(0xFF1565C0), DynamicSchemeVariant.tonalSpot),
  ThemePreset('forest', Color(0xFF2E7D32), DynamicSchemeVariant.fidelity),
  ThemePreset('sunset', Color(0xFFEF6C00), DynamicSchemeVariant.vibrant),
  ThemePreset('grape', Color(0xFF7B1FA2), DynamicSchemeVariant.expressive),
  ThemePreset('graphite', Color(0xFF546E7A), DynamicSchemeVariant.neutral),
  ThemePreset('candy', Color(0xFFD81B60), DynamicSchemeVariant.rainbow),
];

const seedColors = <Color>[
  Color(0xFF2747B0),
  Color(0xFF6750A4),
  Color(0xFF3F51B5),
  Color(0xFF1565C0),
  Color(0xFF0097A7),
  Color(0xFF00897B),
  Color(0xFF2E7D32),
  Color(0xFF9E9D24),
  Color(0xFFF9A825),
  Color(0xFFEF6C00),
  Color(0xFFD84315),
  Color(0xFFC62828),
  Color(0xFFD81B60),
  Color(0xFF6D4C41),
  Color(0xFF546E7A),
];

const fontFamilies = <String>[
  'Pixelify Sans',
  'Press Start 2P',
  'VT323',
  'Roboto',
  'EB Garamond',
  'Lato',
  'Merriweather',
  'Nunito',
  'Space Grotesk',
  'Source Code Pro',
];

const minFontScale = 0.8;
const maxFontScale = 1.5;

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.fontScale = 1.0,
    this.fontFamily = 'Pixelify Sans',
    this.seedColor = const Color(0xFF2747B0),
    this.variant = DynamicSchemeVariant.fidelity,
    this.locale,
    this.soundOn = false,
  });

  final ThemeMode themeMode;
  final double fontScale;
  final String fontFamily;
  final Color seedColor;
  final DynamicSchemeVariant variant;

  // null = idioma do dispositivo
  final Locale? locale;

  // som começa desligado
  final bool soundOn;

  ThemePreset? get preset {
    for (final p in themePresets) {
      if (p.seed == seedColor && p.variant == variant) return p;
    }
    return null;
  }

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? fontScale,
    String? fontFamily,
    Color? seedColor,
    DynamicSchemeVariant? variant,
    Locale? locale,
    bool? soundOn,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        fontScale: fontScale ?? this.fontScale,
        fontFamily: fontFamily ?? this.fontFamily,
        seedColor: seedColor ?? this.seedColor,
        variant: variant ?? this.variant,
        locale: locale ?? this.locale,
        soundOn: soundOn ?? this.soundOn,
      );
}

class SettingsNotifier extends Notifier<AppSettings> {
  static const _kTheme = 'settings.themeMode';
  static const _kScale = 'settings.fontScale';
  static const _kFont = 'settings.fontFamily';
  static const _kSeed = 'settings.seedColor';
  static const _kVariant = 'settings.variant';
  static const _kLocale = 'settings.locale';
  static const _kSound = 'settings.soundOn';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final p = ref.watch(sharedPreferencesProvider);
    const d = AppSettings();
    final localeCode = p.getString(_kLocale);
    final font = p.getString(_kFont);
    return AppSettings(
      themeMode: _byName(ThemeMode.values, p.getString(_kTheme), d.themeMode),
      fontScale: (p.getDouble(_kScale) ?? d.fontScale)
          .clamp(minFontScale, maxFontScale),
      fontFamily: fontFamilies.contains(font) ? font! : d.fontFamily,
      seedColor: Color(p.getInt(_kSeed) ?? d.seedColor.toARGB32()),
      variant: _byName(
          DynamicSchemeVariant.values, p.getString(_kVariant), d.variant),
      locale: localeCode == null ? null : Locale(localeCode),
      soundOn: p.getBool(_kSound) ?? d.soundOn,
    );
  }

  static T _byName<T extends Enum>(List<T> values, String? name, T fallback) {
    for (final v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _prefs.setString(_kTheme, mode.name);
  }

  void setFontScale(double scale) {
    state = state.copyWith(fontScale: scale);
    _prefs.setDouble(_kScale, scale);
  }

  void setFontFamily(String family) {
    state = state.copyWith(fontFamily: family);
    _prefs.setString(_kFont, family);
  }

  void setSeed(Color seed, [DynamicSchemeVariant? variant]) {
    final v = variant ?? DynamicSchemeVariant.tonalSpot;
    state = state.copyWith(seedColor: seed, variant: v);
    _prefs.setInt(_kSeed, seed.toARGB32());
    _prefs.setString(_kVariant, v.name);
  }

  void setLocale(Locale locale) {
    state = state.copyWith(locale: locale);
    _prefs.setString(_kLocale, locale.languageCode);
  }

  void setSound(bool on) {
    state = state.copyWith(soundOn: on);
    _prefs.setBool(_kSound, on);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
