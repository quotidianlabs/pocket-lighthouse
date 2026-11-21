import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_lighthouse/data/levels.dart';
import 'package:pocket_lighthouse/domain/level.dart';
import 'package:pocket_lighthouse/domain/puzzle.dart';

int countSolutions(Puzzle puzzle, List<Cell> lighthouses, int index) {
  if (index == lighthouses.length) {
    return puzzle.isSolved ? 1 : 0;
  }

  var count = 0;
  var candidate = puzzle;
  for (var turn = 0; turn < Direction.values.length; turn++) {
    count += countSolutions(candidate, lighthouses, index + 1);
    candidate = candidate.turn(lighthouses[index]);
  }
  return count;
}

void main() {
  test('The bundled levels retain their IDs and playtest order', () {
    expect(levels.map((level) => level.id), [
      'first-light',
      'breakwater',
      'rocky-cove',
      'keep-it-dark',
      'darkwater-channel',
      'crossing-lights',
      'twin-beams',
      'two-harbors',
      'strait-of-shadows',
      'split-headland',
      'the-outer-reefs',
      'last-light',
    ]);
  });

  for (final level in levels) {
    test('${level.name} starts unsolved and has exactly one solution', () {
      final puzzle = Puzzle.start(level);
      final lighthouses = level.startingDirections.keys.toList();

      expect(puzzle.isSolved, isFalse);
      expect(countSolutions(puzzle, lighthouses, 0), 1);
    });
  }
}
