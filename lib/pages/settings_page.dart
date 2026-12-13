import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../l10n/l10n_ext.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../services/sound_service.dart';
import '../theme/rpg_theme.dart';
import '../widgets/common.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final user = ref.watch(currentUserProvider);

    final appearance = _Card(
      title: l10n.appearance,
      children: [
        _Label(l10n.themeMode),
        SegmentedButton<ThemeMode>(
          segments: [
            ButtonSegment(
              value: ThemeMode.system,
              icon: const Icon(Icons.brightness_auto_rounded),
              label: Text(l10n.themeSystem),
            ),
            ButtonSegment(
              value: ThemeMode.light,
              icon: const Icon(Icons.light_mode_rounded),
              label: Text(l10n.themeLight),
            ),
            ButtonSegment(
              value: ThemeMode.dark,
              icon: const Icon(Icons.dark_mode_rounded),
              label: Text(l10n.themeDark),
            ),
          ],
          selected: {settings.themeMode},
          onSelectionChanged: (s) => notifier.setThemeMode(s.first),
        ),
        const SizedBox(height: 20),
        _Label(l10n.readyThemes),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in themePresets)
              ChoiceChip(
                avatar: CircleAvatar(backgroundColor: preset.seed, radius: 9),
                showCheckmark: false,
                label: Text(l10n.presetName(preset.id)),
                selected: settings.preset == preset,
                onSelected: (_) =>
                    notifier.setSeed(preset.seed, preset.variant),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _Label(l10n.seedColor),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final color in seedColors)
              _ColorDot(
                color: color,
                selected:
                    settings.preset == null && settings.seedColor == color,
                onTap: () => notifier.setSeed(color),
              ),
          ],
        ),
      ],
    );

    final typography = _Card(
      title: l10n.fontFamily,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final family in fontFamilies)
              ChoiceChip(
                label: Text(family, style: GoogleFonts.getFont(family)),
                selected: settings.fontFamily == family,
                onSelected: (_) => notifier.setFontFamily(family),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _Label('${l10n.fontSize}: ${(settings.fontScale * 100).round()}%'),
        Row(
          children: [
            const Text('A', style: TextStyle(fontSize: 12)),
            Expanded(
              child: Slider(
                value: settings.fontScale,
                min: minFontScale,
                max: maxFontScale,
                divisions: 7,
                label: '${(settings.fontScale * 100).round()}%',
                onChanged: notifier.setFontScale,
              ),
            ),
            const Text('A', style: TextStyle(fontSize: 24)),
          ],
        ),
        Text(l10n.fontSample, style: theme.textTheme.titleMedium),
      ],
    );

    final general = _Card(
      title: l10n.language,
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: LanguagePicker(),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: Icon(
            settings.soundOn
                ? Icons.volume_up_rounded
                : Icons.volume_off_rounded,
          ),
          title: Text(l10n.sound),
          subtitle: Text(l10n.soundSubtitle),
          value: settings.soundOn,
          onChanged: (on) {
            notifier.setSound(on);
            // toca uma amostra ao ligar o som
            ref.read(soundServiceProvider).play(Sfx.correct);
          },
        ),
      ],
    );

    final account = _Card(
      title: l10n.account,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: scheme.primaryContainer,
            foregroundColor: scheme.onPrimaryContainer,
            child: user == null
                ? const Icon(Icons.person_outline_rounded)
                : Text(
                    user.name.isNotEmpty
                        ? user.name.characters.first.toUpperCase()
                        : '?',
                  ),
          ),
          title: Text(user == null ? l10n.guestName : user.name),
          // o e-mail com que o usuário entrou
          subtitle: Text(user == null ? l10n.guestNotice : (user.email ?? '')),
          isThreeLine: user == null,
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: user == null
              ? FilledButton.icon(
                  // sair do modo visitante leva de volta à tela de login
                  onPressed: () =>
                      ref.read(guestProvider.notifier).set(false),
                  icon: const Icon(Icons.login_rounded),
                  label: Text(l10n.signIn),
                )
              : OutlinedButton.icon(
                  onPressed: () {
                    ref.read(guestProvider.notifier).set(false);
                    ref.read(authServiceProvider).signOut();
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(l10n.signOut),
                ),
        ),
      ],
    );

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 32 : 16,
              vertical: 20,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: wide ? 1120 : 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.settingsTitle,
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 16),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                appearance,
                                const SizedBox(height: 16),
                                general,
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              children: [
                                typography,
                                const SizedBox(height: 16),
                                account,
                              ],
                            ),
                          ),
                        ],
                      )
                    else ...[
                      appearance,
                      const SizedBox(height: 16),
                      typography,
                      const SizedBox(height: 16),
                      general,
                      const SizedBox(height: 16),
                      account,
                    ],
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

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: RpgWindow(
        padding: const EdgeInsets.all(18),
        title: title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: theme.textTheme.labelLarge
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? scheme.onSurface : Colors.transparent,
            width: 3,
          ),
        ),
        child: selected
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
            : null,
      ),
    );
  }
}
