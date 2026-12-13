import 'package:firebase_ui_localizations/firebase_ui_localizations.dart';
import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n/l10n_ext.dart';
import 'providers/settings_provider.dart';
import 'router/app_router.dart';
import 'theme/rpg_theme.dart';

class EqualizaApp extends ConsumerWidget {
  const EqualizaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.l10n.appTitle,
      routerConfig: ref.watch(routerProvider),
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      // idioma escolhido ou o do dispositivo; sem tradução, cai no inglês
      localeResolutionCallback: (device, supported) {
        if (device != null) {
          final code = device.languageCode == 'tl' ? 'fil' : device.languageCode;
          for (final locale in supported) {
            if (locale.languageCode == code) return locale;
          }
        }
        return const Locale('en');
      },
      localizationsDelegates: [
        AppLocalizations.delegate,
        // o Flutter e o firebase_ui não têm javanês nem panjabi ocidental:
        // esses idiomas usam textos de um idioma vizinho nos componentes
        _FallbackDelegate<MaterialLocalizations>(
            GlobalMaterialLocalizations.delegate),
        _FallbackDelegate<WidgetsLocalizations>(
            GlobalWidgetsLocalizations.delegate),
        _FallbackDelegate<CupertinoLocalizations>(
            GlobalCupertinoLocalizations.delegate),
        _FallbackDelegate<FirebaseUILocalizations>(
            FirebaseUILocalizations.delegate),
      ],
      themeMode: settings.themeMode,
      theme: buildRpgTheme(settings, Brightness.light),
      darkTheme: buildRpgTheme(settings, Brightness.dark),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(settings.fontScale),
        ),
        child: child!,
      ),
    );
  }
}

// usa o idioma mais próximo quando o pacote não traduz o escolhido
class _FallbackDelegate<T> extends LocalizationsDelegate<T> {
  const _FallbackDelegate(this.base);

  final LocalizationsDelegate<T> base;

  static Locale _nearest(Locale locale) => switch (locale.languageCode) {
        'jv' => const Locale('id'),
        // o panjabi ocidental é escrito como o urdu (da direita para a esquerda)
        'pnb' => const Locale('ur'),
        _ => const Locale('en'),
      };

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<T> load(Locale locale) =>
      base.load(base.isSupported(locale) ? locale : _nearest(locale));

  @override
  bool shouldReload(covariant _FallbackDelegate<T> old) =>
      base.shouldReload(old.base);
}
