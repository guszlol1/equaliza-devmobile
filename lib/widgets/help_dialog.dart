import 'package:flutter/material.dart';

import '../core/level.dart';
import '../l10n/l10n_ext.dart';
import '../theme/rpg_theme.dart';
import 'common.dart';

Future<void> showHelpDialog(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => const _HelpDialog(),
);

class _HelpDialog extends StatelessWidget {
  const _HelpDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RpgDialog(
      title: l10n.helpTitle,
      content: Builder(builder: _content),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }

  // montado dentro da janela para usar o tema dela
  Widget _content(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(color: scheme.primary),
      ),
    );

    Widget bullet(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  '),
          Expanded(child: Text(text)),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.helpGoal),
        const SizedBox(height: 12),
        Text(l10n.helpExample),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const LatexView(r'\sqrt{8 + 1} = {3}^{1}', fontSize: 24),
        ),
        title(l10n.helpHowTitle),
        bullet(l10n.helpHow1),
        bullet(l10n.helpHow2),
        bullet(l10n.helpHow3),
        bullet(l10n.helpHow4),
        bullet(l10n.helpHow5),
        bullet(l10n.helpHow6),
        title(l10n.helpLevelsTitle),
        for (final level in Level.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text:
                        '${l10n.levelName(level)} '
                        '(${l10n.pointsPerNumber(level.points)}): ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: l10n.levelDescription(level)),
                ],
              ),
            ),
          ),
        title(l10n.helpNotesTitle),
        bullet(l10n.helpNote1),
        bullet(l10n.helpNote2),
        bullet(l10n.helpNote3),
        bullet(l10n.helpNote4),
        bullet(l10n.helpNote5),
      ],
    );
  }
}
