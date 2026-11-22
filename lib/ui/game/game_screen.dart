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
    final text = Theme.of(context).textTheme;
    final solved = puzzle.isSolved;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              key: ValueKey(puzzle.level.id),
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Pocket Lighthouse',
                    style: text.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        onPressed: levelIndex < levelIds.length - 1
                            ? () => viewModel.selectLevel(
                                levelIds[levelIndex + 1],
                              )
                            : null,
                        icon: const Icon(Icons.chevron_right),
                        label: const Text('Next'),
                        iconAlignment: IconAlignment.end,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Semantics(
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
                  const SizedBox(height: 14),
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
                  const SizedBox(height: 12),
                  Text(
                    'Tap a lighthouse to turn it clockwise. Cliffs stop beams. '
                    'Buoys show beams received / beams needed. A zero must stay '
                    'dark. A two needs two beams at once.',
                    style: text.bodyMedium?.copyWith(
                      color: const Color(0xffb9cdd2),
                      height: 1.45,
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
