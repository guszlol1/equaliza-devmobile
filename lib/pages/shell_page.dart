import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/l10n_ext.dart';
import '../providers/auth_provider.dart';
import '../providers/game_provider.dart';
import '../router/app_router.dart';
import '../theme/rpg_theme.dart';
import '../widgets/common.dart';
import '../widgets/help_dialog.dart';

class ShellPage extends ConsumerStatefulWidget {
  const ShellPage({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends ConsumerState<ShellPage> {
  static const _helpIndex = 3;

  String? _uid;
  Future<void>? _loading;

  // carrega os números resolvidos da firestore antes de liberar o jogo
  void _load() {
    setState(() => _loading = ref.read(gameProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final rpg = RpgStyle.of(context);
    final shell = widget.navigationShell;

    final uid = ref.watch(sessionProvider);
    if (uid != _uid) {
      _uid = uid;
      _loading = uid == null ? null : ref.read(gameProvider.notifier).load();
    }

    // salva a página atual para reabrir nela
    saveLastBranch(ref, shell.currentIndex);

    Widget item(int index, IconData icon, String label) => Tooltip(
          message: label,
          child: Icon(
            icon,
            size: 28,
            semanticLabel: label,
            color: index == shell.currentIndex
                ? rpg.outline
                : rpg.windowBorder,
          ),
        );

    return Scaffold(
      body: FutureBuilder<void>(
        future: _loading,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ErrorRetry(message: l10n.loadError, onRetry: _load),
                TextButton.icon(
                  onPressed: () {
                    ref.read(guestProvider.notifier).set(false);
                    ref.read(authServiceProvider).signOut();
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(l10n.signOut),
                ),
              ],
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return AppLoading(message: l10n.loadingProgress);
          }
          return shell;
        },
      ),
      bottomNavigationBar: CurvedNavigationBar(
        index: shell.currentIndex,
        height: 64,
        color: rpg.window,
        buttonBackgroundColor: rpg.highlight,
        backgroundColor: scheme.surface,
        animationDuration: const Duration(milliseconds: 350),
        items: [
          item(0, Icons.sports_esports_rounded, l10n.navPlay),
          item(1, Icons.military_tech_rounded, l10n.navProgress),
          item(2, Icons.settings_rounded, l10n.navSettings),
          item(_helpIndex, Icons.help_outline_rounded, l10n.navHelp),
        ],
        // a ajuda abre um diálogo em vez de trocar de página
        letIndexChange: (index) {
          if (index != _helpIndex) return true;
          showHelpDialog(context);
          return false;
        },
        onTap: (index) => shell.goBranch(
          index,
          initialLocation: index == shell.currentIndex,
        ),
      ),
    );
  }
}
