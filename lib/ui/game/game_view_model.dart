import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_lighthouse/data/progress_repository.dart';
import 'package:pocket_lighthouse/domain/game_progress.dart';
import 'package:pocket_lighthouse/domain/level.dart';
import 'package:pocket_lighthouse/domain/puzzle.dart';

typedef GameSession = ({GameProgress progress, bool saveFailed});

final progressRepositoryProvider = Provider(
  (ref) => const ProgressRepository(),
);

final gameProvider = AsyncNotifierProvider<GameViewModel, GameSession>(
  GameViewModel.new,
  retry: (_, _) => null,
);

class GameViewModel extends AsyncNotifier<GameSession> {
  final _history = <String, List<Puzzle>>{};
  var _pendingSave = Future<void>.value();
  var _saveRevision = 0;

  @override
  Future<GameSession> build() async {
    _history.clear();
    _saveRevision++;
    final progress = await ref.watch(progressRepositoryProvider).load();
    return (progress: progress, saveFailed: false);
  }

  GameProgress get _progress => state.requireValue.progress;

  bool get canUndo => _history[_progress.selectedLevelId]?.isNotEmpty ?? false;

  bool get canReset {
    final puzzle = _progress.selectedPuzzle;
    return canUndo ||
        puzzle.directions.entries.any(
          (entry) => entry.value != puzzle.level.startingDirections[entry.key],
        );
  }

  void selectLevel(String id) {
    if (id != _progress.selectedLevelId) {
      _commit(_progress.copyWith(selectedLevelId: id));
    }
  }

  void turn(Cell lighthouse) {
    final puzzle = _progress.selectedPuzzle;
    final next = puzzle.turn(lighthouse);
    (_history[puzzle.level.id] ??= []).add(puzzle);
    _replacePuzzle(next);
  }

  void undo() {
    final history = _history[_progress.selectedLevelId];
    if (history != null && history.isNotEmpty) {
      _replacePuzzle(history.removeLast());
    }
  }

  void reset() {
    final level = _progress.selectedPuzzle.level;
    _history.remove(level.id);
    _replacePuzzle(Puzzle.start(level));
  }

  void retrySave() => _commit(_progress);

  void _replacePuzzle(Puzzle puzzle) {
    final id = puzzle.level.id;
    _commit(
      _progress.copyWith(
        puzzles: {..._progress.puzzles, id: puzzle},
        completedLevelIds: {
          ..._progress.completedLevelIds,
          if (puzzle.isSolved) id,
        },
      ),
    );
  }

  void _commit(GameProgress progress) {
    state = AsyncData((
      progress: progress,
      saveFailed: state.requireValue.saveFailed,
    ));
    final revision = ++_saveRevision;
    final currentRef = ref;
    final repository = currentRef.read(progressRepositoryProvider);

    _pendingSave = _pendingSave.then((_) async {
      var failed = false;
      try {
        await repository.save(progress);
      } catch (_) {
        failed = true;
      }
      if (currentRef.mounted &&
          revision == _saveRevision &&
          state.requireValue.saveFailed != failed) {
        state = AsyncData((progress: progress, saveFailed: failed));
      }
    });
  }
}
