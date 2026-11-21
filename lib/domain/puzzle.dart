import 'package:pocket_lighthouse/domain/level.dart';

final class Puzzle {
  Puzzle.start(Level level) : this._(level, level.startingDirections);

  factory Puzzle.restore(Level level, Map<Cell, Direction> directions) {
    if (directions.length != level.startingDirections.length ||
        !level.startingDirections.keys.every(directions.containsKey)) {
      throw ArgumentError('Saved directions must match the level lighthouses.');
    }
    return Puzzle._(level, Map.unmodifiable(directions));
  }

  Puzzle._(this.level, this.directions);

  final Level level;
  final Map<Cell, Direction> directions;

  late final Map<Cell, List<Cell>> beams = Map.unmodifiable({
    for (final entry in directions.entries)
      entry.key: _traceBeam(entry.key, entry.value),
  });

  late final Map<Cell, int> buoyCounts = Map.unmodifiable({
    for (final buoy in level.buoyTargets.keys)
      buoy: beams.values.where((path) => path.contains(buoy)).length,
  });

  late final int matchedBuoyCount = level.buoyTargets.entries
      .where((target) => buoyCounts[target.key] == target.value)
      .length;

  bool get isSolved => matchedBuoyCount == level.buoyTargets.length;

  Puzzle turn(Cell lighthouse) {
    final direction = directions[lighthouse];
    if (direction == null) {
      throw ArgumentError.value(lighthouse, 'lighthouse', 'No lighthouse here');
    }

    final next =
        Direction.values[(direction.index + 1) % Direction.values.length];
    return Puzzle._(level, Map.unmodifiable({...directions, lighthouse: next}));
  }

  List<Cell> _traceBeam(Cell source, Direction direction) {
    final path = <Cell>[];
    var row = source.row + direction.rowDelta;
    var column = source.column + direction.columnDelta;

    while (row >= 0 && row < level.size && column >= 0 && column < level.size) {
      final cell = (row: row, column: column);
      if (level.cliffs.contains(cell)) {
        break;
      }

      path.add(cell);
      row += direction.rowDelta;
      column += direction.columnDelta;
    }

    return List.unmodifiable(path);
  }
}
