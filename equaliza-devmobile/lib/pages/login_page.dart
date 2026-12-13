import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:firebase_ui_oauth_google/firebase_ui_oauth_google.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../l10n/l10n_ext.dart';
import '../providers/auth_provider.dart';
import '../theme/rpg_theme.dart';
import '../widgets/common.dart';
import '../widgets/sprites.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(firebaseEnabledProvider)) return const _DemoLogin();

    // depois do login o go_router redireciona para o jogo
    return SignInScreen(
      providers: [
        EmailAuthProvider(),
        GoogleProvider(clientId: AppConfig.googleClientId),
      ],
      headerMaxExtent: 210,
      headerBuilder: (context, constraints, shrinkOffset) =>
          const _Brand(compact: true),
      sideBuilder: (context, constraints) => const _Brand(compact: false),
      subtitleBuilder: (context, action) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.tagline),
            const SizedBox(height: 12),
            // o idioma fica no topo, antes do formulário
            const LanguageButton(),
          ],
        ),
      ),
      footerBuilder: (context, action) => const _Footer(),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rpg = RpgStyle.of(context);
    final pixel = compact ? 3.0 : 6.0;

    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SpriteView(
              monsterSprites.first,
              pixel: pixel,
              tint: const Color(0xFF5EC26A),
            ),
            SizedBox(width: pixel * 8),
            SpriteView(heroSprite, pixel: pixel),
          ],
        ),
        SizedBox(height: compact ? 10 : 24),
        RpgWindow(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 16 : 28,
            vertical: compact ? 8 : 14,
          ),
          child: Text(
            context.l10n.appTitle,
            textScaler: TextScaler.noScaling,
            style: (compact
                    ? theme.textTheme.headlineMedium
                    : theme.textTheme.displayMedium)
                ?.copyWith(fontWeight: FontWeight.w800, color: rpg.highlight),
          ),
        ),
        if (!compact) ...[
          const SizedBox(height: 16),
          Text(
            context.l10n.tagline,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium
                ?.copyWith(color: rpg.windowBorder),
          ),
        ],
      ],
    );

    if (compact) return Center(child: content);
    return ColoredBox(
      color: Color.lerp(rpg.window, Colors.black, 0.45)!,
      child: Center(
        child: Padding(padding: const EdgeInsets.all(40), child: content),
      ),
    );
  }
}

class _Footer extends ConsumerWidget {
  const _Footer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label =
        theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        children: [
          const Divider(),
          const SizedBox(height: 12),
          // entrar sem conta: o progresso fica só neste aparelho
          OutlinedButton.icon(
            onPressed: () => ref.read(guestProvider.notifier).set(true),
            icon: const Icon(Icons.person_outline_rounded),
            label: Text(l10n.continueAsGuest),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.guestNotice,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          Text(l10n.groupMembers, style: label),
          const SizedBox(height: 6),
          for (final member in AppConfig.groupMembers)
            Text(member, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

// login do modo demonstração (sem firebase)
class _DemoLogin extends ConsumerWidget {
  const _DemoLogin();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  const _Brand(compact: true),
                  const SizedBox(height: 12),
                  Text(l10n.tagline, textAlign: TextAlign.center),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: () {
                      final auth = ref.read(authServiceProvider);
                      if (auth is DemoAuthService) auth.signIn();
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(l10n.continueAsGuest),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.guestNotice,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  const LanguageButton(),
                  const _Footer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
