typedef Cell = ({int row, int column});

enum Direction {
  north(-1, 0),
  east(0, 1),
  south(1, 0),
  west(0, -1);

  const Direction(this.rowDelta, this.columnDelta);

  final int rowDelta;
  final int columnDelta;
}

enum LevelDifficulty { tutorial, easy, medium, hard, expert }

final class Level {
  Level._({
    required this.id,
    required this.name,
    required this.difficulty,
    required this.size,
    required Map<Cell, Direction> startingDirections,
    required Map<Cell, int> buoyTargets,
    required Set<Cell> cliffs,
  }) : startingDirections = Map.unmodifiable(startingDirections),
       buoyTargets = Map.unmodifiable(buoyTargets),
       cliffs = Set.unmodifiable(cliffs);

  factory Level.fromRows({
    required String id,
    required String name,
    required LevelDifficulty difficulty,
    required List<String> rows,
  }) {
    final size = rows.length;
    if (size == 0 || rows.any((row) => row.length != size)) {
      throw FormatException('Level "$id" needs a nonempty square grid.');
    }

    final startingDirections = <Cell, Direction>{};
    final buoyTargets = <Cell, int>{};
    final cliffs = <Cell>{};

    for (var row = 0; row < size; row++) {
      for (var column = 0; column < size; column++) {
        final cell = (row: row, column: column);
        final symbol = rows[row][column];

        switch (symbol) {
          case '.':
            break;
          case '#':
            cliffs.add(cell);
          case 'N':
            startingDirections[cell] = Direction.north;
          case 'E':
            startingDirections[cell] = Direction.east;
          case 'S':
            startingDirections[cell] = Direction.south;
          case 'W':
            startingDirections[cell] = Direction.west;
          default:
            final target = int.tryParse(symbol);
            if (target == null) {
              throw FormatException(
                'Level "$id" has an unknown tile "$symbol" at '
                'row ${row + 1}, column ${column + 1}.',
              );
            }
            buoyTargets[cell] = target;
        }
      }
    }

    if (startingDirections.isEmpty || buoyTargets.isEmpty) {
      throw FormatException('Level "$id" needs a lighthouse and a buoy.');
    }

    return Level._(
      id: id,
      name: name,
      difficulty: difficulty,
      size: size,
      startingDirections: startingDirections,
      buoyTargets: buoyTargets,
      cliffs: cliffs,
    );
  }

  final String id;
  final String name;
  final LevelDifficulty difficulty;
  final int size;
  final Map<Cell, Direction> startingDirections;
  final Map<Cell, int> buoyTargets;
  final Set<Cell> cliffs;
}
