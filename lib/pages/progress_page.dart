import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../core/level.dart';
import '../l10n/l10n_ext.dart';
import '../providers/auth_provider.dart';
import '../providers/game_provider.dart';
import '../providers/progress_repository.dart';
import '../theme/rpg_theme.dart';
import '../widgets/common.dart';

class ProgressPage extends ConsumerStatefulWidget {
  const ProgressPage({super.key});

  @override
  ConsumerState<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends ConsumerState<ProgressPage> {
  late Future<List<RankEntry>> _ranking = _fetchRanking();

  Future<List<RankEntry>> _fetchRanking() async =>
      await ref.read(progressRepositoryProvider)?.topPlayers() ?? const [];

  void _refresh() => setState(() => _ranking = _fetchRanking());

  @override
  Widget build(BuildContext context) {
    // recarrega o ranking quando a pontuação muda
    ref.listen(gameProvider.select((s) => s.progress.score), (_, _) {
      _refresh();
    });

    final l10n = context.l10n;
    final theme = Theme.of(context);
    final progress = ref.watch(gameProvider.select((s) => s.progress));
    final uid = ref.watch(currentUserProvider.select((u) => u?.uid));
    final isGuest = ref.watch(currentUserProvider) == null;

    final summary = Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.star_rounded,
            label: l10n.totalScore,
            value: '${progress.score}',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.task_alt_rounded,
            label: l10n.solvedTotal,
            value: '${progress.totalSolved}',
          ),
        ),
      ],
    );

    final solved = _Section(
      title: l10n.solvedByLevel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final level in Level.values)
            _LevelSolved(level: level, numbers: progress.solvedIn(level)),
        ],
      ),
    );

    final ranking = _Section(
      title: l10n.ranking,
      action: isGuest
          ? null
          : IconButton(
              tooltip: l10n.refresh,
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
      child: isGuest
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.rankingGuest),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () =>
                      ref.read(guestProvider.notifier).set(false),
                  icon: const Icon(Icons.login_rounded),
                  label: Text(l10n.signIn),
                ),
              ],
            )
          : FutureBuilder<List<RankEntry>>(
        future: _ranking,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  SpinKitThreeBounce(
                    color: theme.colorScheme.primary,
                    size: 28,
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.rankingLoading),
                ],
              ),
            );
          }
          if (snapshot.hasError) {
            return ErrorRetry(message: l10n.rankingError, onRetry: _refresh);
          }
          final entries = snapshot.data ?? const [];
          if (entries.isEmpty) return Text(l10n.rankingEmpty);
          return Column(
            children: [
              for (final (i, entry) in entries.indexed)
                _RankTile(position: i + 1, entry: entry, isMe: entry.uid == uid),
            ],
          );
        },
      ),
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
                      l10n.progressTitle,
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 16),
                    summary,
                    const SizedBox(height: 16),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: solved),
                          const SizedBox(width: 16),
                          Expanded(flex: 2, child: ranking),
                        ],
                      )
                    else ...[
                      solved,
                      const SizedBox(height: 16),
                      ranking,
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return RpgWindow(
      padding: const EdgeInsets.all(18),
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final rpg = RpgStyle.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: rpg.highlight),
              const SizedBox(height: 12),
              Text(
                value,
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: rpg.windowBorder,
                ),
              ),
              Text(label, style: theme.textTheme.bodyMedium),
            ],
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.action});

  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return RpgWindow(
      padding: const EdgeInsets.all(18),
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final rpg = RpgStyle.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: rpg.highlight),
                    ),
                  ),
                  ?action,
                ],
              ),
              const SizedBox(height: 12),
              child,
            ],
          );
        },
      ),
    );
  }
}

class _LevelSolved extends StatelessWidget {
  const _LevelSolved({required this.level, required this.numbers});

  final Level level;
  final Set<String> numbers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sorted = numbers.toList()..sort();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(l10n.levelName(level), style: theme.textTheme.titleMedium),
              const SizedBox(width: 8),
              Badge(
                label: Text('${numbers.length}'),
                backgroundColor: scheme.secondaryContainer,
                textColor: scheme.onSecondaryContainer,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (sorted.isEmpty)
            Text(
              l10n.noneSolved,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final n in sorted)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      n,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSecondaryContainer,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _RankTile extends StatelessWidget {
  const _RankTile({
    required this.position,
    required this.entry,
    required this.isMe,
  });

  final int position;
  final RankEntry entry;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isMe ? RpgStyle.of(context).highlight.withValues(alpha: 0.2) : null,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '$position',
              style: theme.textTheme.titleMedium?.copyWith(
                color: position <= 3 ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              isMe ? '${entry.name} (${l10n.you})' : entry.name,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            l10n.scoreChip(entry.score),
            style: theme.textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}
