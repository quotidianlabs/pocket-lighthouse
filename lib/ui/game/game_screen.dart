import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_lighthouse/ui/game/puzzle_board.dart';
import 'package:pocket_lighthouse/ui/game/game_view_model.dart';
import 'package:pocket_lighthouse/ui/game/level_picker.dart';

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(gameProvider);
    if (session.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (session.hasError) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Progress couldn’t be loaded.'),
                  TextButton(
                    onPressed: () => ref.invalidate(gameProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final (progress: progress, saveFailed: saveFailed) = session.requireValue;
    final puzzle = progress.selectedPuzzle;
    final levelIds = progress.puzzles.keys.toList(growable: false);
    final levelIndex = levelIds.indexOf(progress.selectedLevelId);
    final viewModel = ref.read(gameProvider.notifier);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final solved = puzzle.isSolved;
    final canGoNext = levelIndex < levelIds.length - 1;
    final tip = switch (puzzle.level.id) {
      'first-light' =>
        'Tap a lighthouse to turn it clockwise. A buoy marked 0/1 needs one '
            'beam. A buoy that needs zero must stay dark.',
      'breakwater' => 'Cliffs stop beams. Watch where the light ends.',
      'crossing-lights' =>
        'A buoy marked 0/2 needs beams from two lighthouses at once.',
      _ => null,
    };

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              key: ValueKey(puzzle.level.id),
              padding: const EdgeInsets.fromLTRB(10, 14, 10, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Pocket Lighthouse',
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(puzzle.level.name, style: text.titleLarge),
                      ),
                      TextButton(
                        onPressed: () async {
                          final levelId = await showModalBottomSheet<String>(
                            context: context,
                            isScrollControlled: true,
                            showDragHandle: true,
                            builder: (context) =>
                                LevelPicker(progress: progress),
                          );
                          if (levelId != null && context.mounted) {
                            viewModel.selectLevel(levelId);
                          }
                        },
                        child: const Text('Levels'),
                      ),
                    ],
                  ),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: levelIndex > 0
                            ? () => viewModel.selectLevel(
                                levelIds[levelIndex - 1],
                              )
                            : null,
                        icon: const Icon(Icons.chevron_left),
                        label: const Text('Previous'),
                      ),
                      TextButton.icon(
                        onPressed: canGoNext
                            ? () => viewModel.selectLevel(
                                levelIds[levelIndex + 1],
                              )
                            : null,
                        style: solved && canGoNext
                            ? TextButton.styleFrom(
                                foregroundColor: theme.colorScheme.onPrimary,
                                backgroundColor: theme.colorScheme.primary,
                              )
                            : null,
                        icon: const Icon(Icons.chevron_right),
                        label: const Text('Next'),
                        iconAlignment: IconAlignment.end,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            solved
                                ? 'Puzzle solved!'
                                : '${puzzle.matchedBuoyCount} of '
                                      '${puzzle.level.buoyTargets.length} buoys matched',
                            style: text.titleMedium?.copyWith(
                              color: solved ? const Color(0xff9be6d4) : null,
                            ),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Rules'),
                            scrollable: true,
                            content: const Text(
                              'Tap a lighthouse to turn it clockwise. Cliffs '
                              'stop beams.\n\n'
                              'Match every buoy’s beam count. The first number '
                              'is how many beams reach it. The second is how '
                              'many it needs.\n\n'
                              'Zero-buoys must stay dark. Two-beam buoys need '
                              'two beams at once.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Done'),
                              ),
                            ],
                          ),
                        ),
                        child: const Text('Rules'),
                      ),
                    ],
                  ),
                  if (tip != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        tip,
                        style: text.bodyMedium?.copyWith(
                          color: const Color(0xffb9cdd2),
                        ),
                      ),
                    ),
                  PuzzleBoard(puzzle: puzzle, onTurn: viewModel.turn),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: viewModel.canUndo ? viewModel.undo : null,
                          child: const Text('Undo'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: viewModel.canReset
                              ? viewModel.reset
                              : null,
                          child: const Text('Reset'),
                        ),
                      ),
                    ],
                  ),
                  if (saveFailed)
                    Semantics(
                      liveRegion: true,
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text('Progress couldn’t be saved.'),
                          TextButton(
                            onPressed: viewModel.retrySave,
                            child: const Text('Retry save'),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
