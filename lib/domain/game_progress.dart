import 'package:pocket_lighthouse/domain/level.dart';
import 'package:pocket_lighthouse/domain/puzzle.dart';

final class GameProgress {
  GameProgress({
    required this.selectedLevelId,
    required Map<String, Puzzle> puzzles,
    required Set<String> completedLevelIds,
  }) : puzzles = Map.unmodifiable(puzzles),
       completedLevelIds = Set.unmodifiable(completedLevelIds);

  factory GameProgress.start(List<Level> levels) => GameProgress(
    selectedLevelId: levels.first.id,
    puzzles: {for (final level in levels) level.id: Puzzle.start(level)},
    completedLevelIds: const {},
  );

  final String selectedLevelId;
  final Map<String, Puzzle> puzzles;
  final Set<String> completedLevelIds;

  Puzzle get selectedPuzzle => puzzles[selectedLevelId]!;

  GameProgress copyWith({
    String? selectedLevelId,
    Map<String, Puzzle>? puzzles,
    Set<String>? completedLevelIds,
  }) => GameProgress(
    selectedLevelId: selectedLevelId ?? this.selectedLevelId,
    puzzles: puzzles ?? this.puzzles,
    completedLevelIds: completedLevelIds ?? this.completedLevelIds,
  );
}
