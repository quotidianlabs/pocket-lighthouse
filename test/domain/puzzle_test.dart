import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_lighthouse/domain/level.dart';
import 'package:pocket_lighthouse/domain/puzzle.dart';

Level levelWithRows(List<String> rows) => Level.fromRows(
  id: 'test-level',
  name: 'Test Level',
  difficulty: LevelDifficulty.tutorial,
  rows: rows,
);

void main() {
  test('A beam crosses a buoy and a lighthouse and stops before a cliff', () {
    final puzzle = Puzzle.start(
      levelWithRows(['.....', '..S..', 'E1N#0', '.....', '.....']),
    );

    expect(puzzle.beams[(row: 2, column: 0)], [
      (row: 2, column: 1),
      (row: 2, column: 2),
    ]);
  });

  test(
    'A turn rotates a lighthouse clockwise and preserves the prior board',
    () {
      const lighthouse = (row: 1, column: 1);
      final initial = Puzzle.start(levelWithRows(['...', '.N1', '...']));

      final east = initial.turn(lighthouse);
      final south = east.turn(lighthouse);
      final west = south.turn(lighthouse);
      final north = west.turn(lighthouse);

      expect(initial.beams[lighthouse], [(row: 0, column: 1)]);
      expect(east.beams[lighthouse], [(row: 1, column: 2)]);
      expect(south.beams[lighthouse], [(row: 2, column: 1)]);
      expect(west.beams[lighthouse], [(row: 1, column: 0)]);
      expect(north.directions, initial.directions);
    },
  );

  test('A two-beam buoy needs exactly two simultaneous hits', () {
    const buoy = (row: 2, column: 2);
    final over = Puzzle.start(
      levelWithRows(['..S..', '.....', 'E.2.W', '.....', '.....']),
    );
    final exact = over.turn((row: 0, column: 2));
    final under = exact.turn((row: 2, column: 0));

    expect(over.buoyCounts[buoy], 3);
    expect(over.isSolved, isFalse);
    expect(exact.buoyCounts[buoy], 2);
    expect(exact.isSolved, isTrue);
    expect(under.buoyCounts[buoy], 1);
    expect(under.isSolved, isFalse);
  });

  test('A zero-buoy is satisfied only in darkness', () {
    const buoy = (row: 1, column: 1);
    final lit = Puzzle.start(levelWithRows(['.S.', '.0.', '...']));
    final dark = lit.turn((row: 0, column: 1));

    expect(lit.buoyCounts[buoy], 1);
    expect(lit.isSolved, isFalse);
    expect(dark.buoyCounts[buoy], 0);
    expect(dark.isSolved, isTrue);
  });

  test('Only lighthouse cells can be turned', () {
    final puzzle = Puzzle.start(levelWithRows(['N1', '..']));

    expect(() => puzzle.turn((row: 0, column: 1)), throwsArgumentError);
  });

  test('Restored directions must refer to the level’s lighthouses', () {
    final level = levelWithRows(['N1', '..']);

    expect(
      () => Puzzle.restore(level, {(row: 0, column: 1): Direction.east}),
      throwsArgumentError,
    );
  });

  test('A level requires a square grid with a lighthouse and a buoy', () {
    for (final rows in <List<String>>[
      [],
      ['N1', '...'],
      ['.1', '..'],
      ['N.', '..'],
    ]) {
      expect(() => levelWithRows(rows), throwsFormatException, reason: '$rows');
    }
  });

  test('A level rejects an unrecognized tile', () {
    expect(() => levelWithRows(['N1', '.X']), throwsFormatException);
  });
}
