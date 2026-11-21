import 'dart:convert';

import 'package:pocket_lighthouse/data/levels.dart';
import 'package:pocket_lighthouse/domain/game_progress.dart';
import 'package:pocket_lighthouse/domain/level.dart';
import 'package:pocket_lighthouse/domain/puzzle.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class ProgressRepository {
  const ProgressRepository({
    this.storageKey = 'pocket_lighthouse.progress',
    this._preferences = SharedPreferences.getInstance,
  });

  final String storageKey;
  final Future<SharedPreferences> Function() _preferences;

  Future<GameProgress> load() async {
    final preferences = await _preferences();
    final encoded = preferences.get(storageKey);
    Object? saved;
    if (encoded is String) {
      try {
        saved = jsonDecode(encoded);
      } on FormatException {
        saved = null;
      }
    }

    if (saved case {
      'version': 1,
      'selectedLevelId': final String selectedLevelId,
      'puzzles': final Map<String, Object?> boards,
      'completedLevelIds': final List<Object?> completed,
    }) {
      final puzzles = {
        for (final level in levels)
          level.id: _restorePuzzle(level, boards[level.id]),
      };
      return GameProgress(
        selectedLevelId: puzzles.containsKey(selectedLevelId)
            ? selectedLevelId
            : levels.first.id,
        puzzles: puzzles,
        completedLevelIds: completed
            .whereType<String>()
            .where(puzzles.containsKey)
            .toSet(),
      );
    }
    return GameProgress.start(levels);
  }

  Future<void> save(GameProgress progress) async {
    final preferences = await _preferences();
    final encoded = jsonEncode({
      'version': 1,
      'selectedLevelId': progress.selectedLevelId,
      'puzzles': {
        for (final entry in progress.puzzles.entries)
          entry.key: {
            for (final direction in entry.value.directions.entries)
              _cellKey(direction.key): direction.value.name,
          },
      },
      'completedLevelIds': progress.completedLevelIds.toList(),
    });
    if (!await preferences.setString(storageKey, encoded)) {
      throw StateError('The device did not accept the progress save.');
    }
  }
}

final _directionByName = {
  for (final direction in Direction.values) direction.name: direction,
};

Puzzle _restorePuzzle(Level level, Object? saved) {
  if (saved is! Map<String, Object?> ||
      saved.length != level.startingDirections.length) {
    return Puzzle.start(level);
  }

  final directions = <Cell, Direction>{};
  for (final cell in level.startingDirections.keys) {
    final direction = _directionByName[saved[_cellKey(cell)]];
    if (direction == null) return Puzzle.start(level);

    directions[cell] = direction;
  }
  return Puzzle.restore(level, directions);
}

String _cellKey(Cell cell) => '${cell.row},${cell.column}';
