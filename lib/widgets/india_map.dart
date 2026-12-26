import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/india_map.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// The state outlines as Paths in map units (made once).
final Map<String, Path> _paths = {
  for (final entry in indiaMapRings.entries)
    entry.key: () {
      final path = Path();
      for (final ring in entry.value) {
        path.moveTo(ring[0], ring[1]);
        for (var i = 2; i < ring.length; i += 2) {
          path.lineTo(ring[i], ring[i + 1]);
        }
        path.close();
      }
      return path;
    }(),
};

/// Land area of a state in map units (shoelace formula over its rings).
double _area(List<List<double>> rings) {
  var total = 0.0;
  for (final r in rings) {
    var a = 0.0;
    for (var i = 0; i < r.length; i += 2) {
      final j = (i + 2) % r.length;
      a += r[i] * r[j + 1] - r[j] * r[i + 1];
    }
    total += a.abs() / 2;
  }
  return total;
}

final List<MapEntry<String, Path>> _smallestFirst = _paths.entries.toList()
  ..sort(
    (a, b) =>
        _area(indiaMapRings[a.key]!).compareTo(_area(indiaMapRings[b.key]!)),
  );

/// Which state is at [point] (in map units). A tap just off the coast or
/// a tiny state counts for the state with a border within [reach].
String? stateAt(Offset point, {double reach = 12}) {
  // Smallest first: smoothed borders overlap a little, and a tiny state
  // next to a big one should win.
  for (final entry in _smallestFirst) {
    if (entry.value.contains(point)) return entry.key;
  }
  String? nearest;
  var best = reach;
  for (final entry in indiaMapRings.entries) {
    for (final ring in entry.value) {
      for (var i = 0; i < ring.length; i += 2) {
        final d = math.sqrt(
          math.pow(ring[i] - point.dx, 2) + math.pow(ring[i + 1] - point.dy, 2),
        );
        if (d < best) {
          best = d;
          nearest = entry.key;
        }
      }
    }
  }
  return nearest;
}

/// 🗺️ India's map (official boundary). Tap a state to get its key.
class IndiaMap extends StatelessWidget {
  const IndiaMap({
    super.key,
    this.colours = const {},
    this.names = const {},
    this.onTapState,
  });

  /// Fill colours for some states (the rest are plain).
  final Map<String, Color> colours;

  /// Names to write on the map: state key → text.
  final Map<String, String> names;
  final ValueChanged<String>? onTapState;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: indiaMapWidth / indiaMapHeight,
      child: LayoutBuilder(
        builder: (context, box) {
          final scale = box.maxWidth / indiaMapWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: onTapState == null
                ? null
                : (details) {
                    final state = stateAt(details.localPosition / scale);
                    if (state != null) onTapState!(state);
                  },
            child: CustomPaint(
              size: Size(
                box.maxWidth,
                box.maxWidth / indiaMapWidth * indiaMapHeight,
              ),
              painter: _MapPainter(
                scale: scale,
                colours: colours,
                names: names,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({
    required this.scale,
    required this.colours,
    required this.names,
  });

  final double scale;
  final Map<String, Color> colours;
  final Map<String, String> names;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(scale);
    final fill = Paint()..style = PaintingStyle.fill;
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppColors.isDark
          ? AppColors.muted.withValues(alpha: 0.8)
          : AppColors.indigo.withValues(alpha: 0.55)
      ..strokeWidth = 1.2 / scale
      ..strokeJoin = StrokeJoin.round;
    for (final entry in _paths.entries) {
      fill.color = colours[entry.key] ?? AppColors.card;
      canvas.drawPath(entry.value, fill);
      canvas.drawPath(entry.value, border);
    }
    canvas.restore();

    // Names on top, in screen pixels so they stay readable.
    for (final entry in names.entries) {
      final at = indiaMapLabels[entry.key];
      if (at == null) continue;
      final text = TextPainter(
        text: TextSpan(
          text: entry.value,
          style: AppTextStyles.label.copyWith(
            color: AppColors.ink,
            fontSize: 12,
            backgroundColor: AppColors.card.withValues(alpha: 0.85),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(
        canvas,
        Offset(at.$1 * scale - text.width / 2, at.$2 * scale - text.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.scale != scale || old.colours != colours || old.names != names;
}
