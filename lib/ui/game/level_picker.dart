import 'package:flutter/material.dart';
import 'package:pocket_lighthouse/domain/game_progress.dart';

class LevelPicker extends StatelessWidget {
  const LevelPicker({required this.progress, super.key});

  final GameProgress progress;

  @override
  Widget build(BuildContext context) {
    final puzzles = progress.puzzles.values.toList();
    final text = Theme.of(context).textTheme;

    return FractionallySizedBox(
      heightFactor: .8,
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Levels', style: text.headlineSmall),
                  Text(
                    '${progress.completedLevelIds.length} of ${puzzles.length} completed',
                    style: text.bodyMedium,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: puzzles.length,
                itemBuilder: (context, index) {
                  final level = puzzles[index].level;
                  final difficulty = level.difficulty.name;

                  return ListTile(
                    leading: Text('${index + 1}', style: text.titleMedium),
                    title: Text(level.name),
                    subtitle: Text(
                      difficulty[0].toUpperCase() + difficulty.substring(1),
                    ),
                    selected: level.id == progress.selectedLevelId,
                    trailing: progress.completedLevelIds.contains(level.id)
                        ? const Icon(
                            Icons.check_circle_outline,
                            color: Color(0xff9be6d4),
                            semanticLabel: 'Completed',
                          )
                        : null,
                    onTap: () => Navigator.pop(context, level.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
