import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pocket_lighthouse/domain/level.dart';
import 'package:pocket_lighthouse/domain/puzzle.dart';

const _amber = Color(0xffffd18b);

class PuzzleBoard extends StatefulWidget {
  const PuzzleBoard({required this.puzzle, required this.onTurn, super.key});

  final Puzzle puzzle;
  final ValueChanged<Cell> onTurn;

  @override
  State<PuzzleBoard> createState() => _PuzzleBoardState();
}

class _PuzzleBoardState extends State<PuzzleBoard>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  bool get _reduceMotion =>
      MediaQuery.disableAnimationsOf(context) ||
      WidgetsBinding
          .instance
          .platformDispatcher
          .accessibilityFeatures
          .reduceMotion;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduceMotion) _pulse.reset();
  }

  @override
  void didChangeAccessibilityFeatures() {
    if (WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .reduceMotion) {
      _pulse.reset();
    }
  }

  @override
  void didUpdateWidget(PuzzleBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.puzzle == widget.puzzle) return;
    _pulse.reset();
    if (oldWidget.puzzle.level.id == widget.puzzle.level.id &&
        !oldWidget.puzzle.isSolved &&
        widget.puzzle.isSolved &&
        !_reduceMotion) {
      _pulse.forward();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final puzzle = widget.puzzle;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xff142e3b),
        border: Border.all(color: const Color(0xff3a5966)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 1,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tile = constraints.maxWidth / puzzle.level.size;

                return Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _BoardPainter(puzzle, _pulse),
                      ),
                    ),
                    for (final cliff in puzzle.level.cliffs)
                      Positioned(
                        left: tile * cliff.column,
                        top: tile * cliff.row,
                        width: tile,
                        height: tile,
                        child: Semantics(
                          container: true,
                          label:
                              'Cliff at row ${cliff.row + 1}, column ${cliff.column + 1}',
                          child: const SizedBox.expand(),
                        ),
                      ),
                    for (final entry in puzzle.directions.entries)
                      Positioned(
                        left: tile * entry.key.column,
                        top: tile * entry.key.row,
                        width: tile,
                        height: tile,
                        child: Semantics(
                          label:
                              'Lighthouse at row ${entry.key.row + 1}, '
                              'column ${entry.key.column + 1}, '
                              'facing ${entry.value.name}',
                          button: true,
                          onTap: () => widget.onTurn(entry.key),
                          excludeSemantics: true,
                          child: Material(
                            type: MaterialType.transparency,
                            child: InkWell(
                              onTap: () => widget.onTurn(entry.key),
                            ),
                          ),
                        ),
                      ),
                    for (final entry in puzzle.level.buoyTargets.entries)
                      Positioned(
                        left: tile * entry.key.column,
                        top: tile * entry.key.row,
                        width: tile,
                        height: tile,
                        child: _BuoyMarker(
                          cell: entry.key,
                          count: puzzle.buoyCounts[entry.key]!,
                          target: entry.value,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _BuoyMarker extends StatelessWidget {
  const _BuoyMarker({
    required this.cell,
    required this.count,
    required this.target,
  });

  final Cell cell;
  final int count;
  final int target;

  @override
  Widget build(BuildContext context) {
    final (fill, outline, ink, badge) = switch (count.compareTo(target)) {
      0 => (
        const Color(0xff19514a),
        const Color(0xff9be6d4),
        const Color(0xffd7fff1),
        Icons.check,
      ),
      > 0 => (
        const Color(0xff573939),
        const Color(0xffecac92),
        const Color(0xffffddc7),
        Icons.priority_high,
      ),
      _ => (
        const Color(0xff153441),
        const Color(0xff89acb9),
        const Color(0xffe5f0f0),
        null,
      ),
    };

    return Semantics(
      label:
          'Buoy at row ${cell.row + 1}, column ${cell.column + 1}, '
          'receives $count, needs $target',
      excludeSemantics: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: FractionallySizedBox(
              widthFactor: .72,
              heightFactor: .72,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: fill,
                  border: Border.all(color: outline),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$count/$target',
                        style: TextStyle(
                          color: ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (badge != null)
            Align(
              alignment: const Alignment(.82, -.82),
              child: FractionallySizedBox(
                widthFactor: .3,
                heightFactor: .3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: outline,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(1),
                    child: FittedBox(child: Icon(badge, color: fill)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter(this.puzzle, this.progress) : super(repaint: progress);

  final Puzzle puzzle;
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final tile = size.width / puzzle.level.size;
    Offset center(Cell cell) =>
        Offset((cell.column + .5) * tile, (cell.row + .5) * tile);

    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff245266), Color(0xff0f3448)],
        ).createShader(bounds),
    );

    final grid = Paint()..color = const Color(0x28b0e3ea);
    for (var index = 1; index < puzzle.level.size; index++) {
      final line = tile * index;
      canvas.drawLine(Offset(line, 0), Offset(line, size.height), grid);
      canvas.drawLine(Offset(0, line), Offset(size.width, line), grid);
    }

    final phase = progress.value;
    final pulse = phase > 0 && phase < 1 ? math.sin(phase * math.pi) : 0.0;
    final beamGlow = Paint()
      ..color = Color.lerp(
        const Color(0x22ffce83),
        const Color(0x80ffce83),
        pulse,
      )!
      ..strokeWidth = tile * .23;
    final beamCore = Paint()
      ..color = Color.lerp(
        const Color(0xa6ffce83),
        const Color(0xffffe6af),
        pulse,
      )!
      ..strokeWidth = tile * .11;
    for (final entry in puzzle.beams.entries) {
      final direction = puzzle.directions[entry.key]!;
      final start = center(entry.key);
      final distance = (entry.value.length + .5) * tile;
      final end =
          start +
          Offset(
            direction.columnDelta * distance,
            direction.rowDelta * distance,
          );
      canvas.drawLine(start, end, beamGlow);
      canvas.drawLine(start, end, beamCore);
    }

    if (pulse > 0) {
      final rim = Paint()
        ..color = const Color(0xff9be6d4).withValues(alpha: pulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = tile * .025;
      for (final buoy in puzzle.level.buoyTargets.keys) {
        canvas.drawCircle(center(buoy), tile * (.38 + .07 * phase), rim);
      }
    }

    for (final cliff in puzzle.level.cliffs) {
      _paintCliff(canvas, center(cliff), tile);
    }

    for (final entry in puzzle.directions.entries) {
      _paintLighthouse(canvas, center(entry.key), tile, entry.value);
    }
  }

  void _paintCliff(Canvas canvas, Offset center, double tile) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(tile);
    final rock = Path()
      ..addPolygon(const [
        Offset(-.47, -.3),
        Offset(-.34, -.48),
        Offset(.22, -.48),
        Offset(.48, -.29),
        Offset(.47, .34),
        Offset(.29, .48),
        Offset(-.29, .48),
        Offset(-.47, .3),
      ], true);
    canvas.drawPath(
      rock,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xffb4a68c), Color(0xff504b4d)],
        ).createShader(const Rect.fromLTRB(-.5, -.5, .5, .5)),
    );
    canvas.clipPath(rock);
    final stratum = Paint()
      ..color = const Color(0x54534d45)
      ..strokeWidth = .025;
    for (var index = 0; index < 5; index++) {
      final y = index * .17 - .3;
      canvas.drawLine(Offset(-.5, y + .25), Offset(.5, y - .25), stratum);
    }
    canvas.restore();
  }

  void _paintLighthouse(
    Canvas canvas,
    Offset center,
    double tile,
    Direction direction,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(tile);
    canvas.drawCircle(
      Offset.zero,
      .32,
      Paint()..color = const Color(0xff332f30),
    );
    canvas.drawCircle(
      Offset.zero,
      .32,
      Paint()
        ..color = _amber
        ..style = PaintingStyle.stroke
        ..strokeWidth = .015,
    );

    final cream = Paint()..color = const Color(0xffffeed0);
    canvas.drawPath(
      Path()..addPolygon(const [
        Offset(-.07, -.08),
        Offset(.07, -.08),
        Offset(.12, .18),
        Offset(-.12, .18),
      ], true),
      cream,
    );
    canvas.drawPath(
      Path()..addPolygon(const [
        Offset(-.12, -.1),
        Offset(0, -.23),
        Offset(.12, -.1),
      ], true),
      cream,
    );
    canvas.drawRect(
      const Rect.fromLTRB(-.087, .01, .087, .065),
      Paint()..color = const Color(0xffd77f65),
    );

    canvas.rotate(direction.index * math.pi / 2);
    canvas.drawPath(
      Path()..addPolygon(const [
        Offset(0, -.48),
        Offset(.10, -.29),
        Offset(-.10, -.29),
      ], true),
      Paint()..color = _amber,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BoardPainter oldDelegate) => oldDelegate.puzzle != puzzle;
}
