import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_lighthouse/data/levels.dart';
import 'package:pocket_lighthouse/domain/level.dart';
import 'package:pocket_lighthouse/domain/puzzle.dart';

final firstLightProvider = NotifierProvider<FirstLightViewModel, Puzzle>(
  FirstLightViewModel.new,
);

class FirstLightViewModel extends Notifier<Puzzle> {
  final _history = <Puzzle>[];

  @override
  Puzzle build() {
    _history.clear();
    return Puzzle.start(levels.first);
  }

  bool get canUndo => _history.isNotEmpty;

  void turn(Cell lighthouse) {
    final next = state.turn(lighthouse);
    _history.add(state);
    state = next;
  }

  void undo() {
    if (canUndo) {
      state = _history.removeLast();
    }
  }

  void reset() {
    _history.clear();
    state = Puzzle.start(state.level);
  }
}
