import 'package:flutter/material.dart';

/// Draws a step-dot progress indicator for one or more gesture sequences.
///
/// For each sequence it renders a row of dots — filled for completed steps,
/// outlined for pending ones — e.g. `● ● ○ ○` for "2 of 4 completed".
///
/// ```dart
/// CustomPaint(
///   painter: SequenceProgressPainter(
///     progress: recognizer.progress,
///     totalSteps: recognizer.totalSteps,
///   ),
/// )
/// ```
class SequenceProgressPainter extends CustomPainter {
  /// Completed step count per sequence (`recognizer.progress`).
  final Map<String, int> progress;

  /// Total step count per sequence (`recognizer.totalSteps`).
  final Map<String, int> totalSteps;

  /// Color for completed step dots.
  final Color completedColor;

  /// Color for pending step dots.
  final Color pendingColor;

  /// Radius of each step dot.
  final double dotRadius;

  /// Horizontal gap between the centers of adjacent dots.
  final double dotSpacing;

  /// Vertical gap between the centers of adjacent sequence rows.
  final double rowSpacing;

  SequenceProgressPainter({
    required this.progress,
    required this.totalSteps,
    this.completedColor = const Color(0xFF76FF03),
    this.pendingColor = const Color(0x55FFFFFF),
    this.dotRadius = 6.0,
    this.dotSpacing = 20.0,
    this.rowSpacing = 24.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final completedPaint = Paint()
      ..color = completedColor
      ..style = PaintingStyle.fill;
    final pendingPaint = Paint()
      ..color = pendingColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    var rowY = dotRadius;
    for (final entry in totalSteps.entries) {
      final total = entry.value;
      final done = progress[entry.key] ?? 0;

      var dotX = dotRadius;
      for (var i = 0; i < total; i++) {
        final center = Offset(dotX, rowY);
        if (i < done) {
          canvas.drawCircle(center, dotRadius, completedPaint);
        } else {
          canvas.drawCircle(center, dotRadius, pendingPaint);
        }
        dotX += dotSpacing;
      }
      rowY += rowSpacing;
    }
  }

  @override
  bool shouldRepaint(SequenceProgressPainter oldDelegate) {
    return !_mapEquals(oldDelegate.progress, progress) ||
        !_mapEquals(oldDelegate.totalSteps, totalSteps) ||
        oldDelegate.completedColor != completedColor ||
        oldDelegate.pendingColor != pendingColor;
  }

  static bool _mapEquals(Map<String, int> a, Map<String, int> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }
}
