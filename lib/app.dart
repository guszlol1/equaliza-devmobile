import 'package:firebase_ui_localizations/firebase_ui_localizations.dart';
import 'package:flutter/material.dart';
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
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        FirebaseUILocalizations.delegate,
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
