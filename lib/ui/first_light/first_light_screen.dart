import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_lighthouse/ui/first_light/first_light_board.dart';
import 'package:pocket_lighthouse/ui/first_light/first_light_view_model.dart';

class FirstLightScreen extends ConsumerWidget {
  const FirstLightScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final puzzle = ref.watch(firstLightProvider);
    final viewModel = ref.read(firstLightProvider.notifier);
    final text = Theme.of(context).textTheme;
    final solved = puzzle.isSolved;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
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
                  Text(puzzle.level.name, style: text.titleLarge),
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
                  FirstLightBoard(puzzle: puzzle, onTurn: viewModel.turn),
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
                          onPressed: viewModel.canUndo ? viewModel.reset : null,
                          child: const Text('Reset'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tap a lighthouse to turn it clockwise. Each buoy shows '
                    'beams received / beams needed. A buoy that needs zero '
                    'must stay dark.',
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
