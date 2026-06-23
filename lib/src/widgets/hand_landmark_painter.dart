import 'package:flutter/material.dart';

import '../models/gesture_result.dart';
import '../models/hand_landmark.dart';

/// Paints hand landmark skeleton overlay on top of camera preview
class HandLandmarkPainter extends CustomPainter {
  final GestureResult result;
  final bool mirrorX;
  final Color jointColor;
  final Color boneColor;
  final Color fingertipColor;
  final double jointRadius;
  final double boneWidth;

  HandLandmarkPainter({
    required this.result,
    this.mirrorX = true,
    this.jointColor = Colors.white,
    this.boneColor = const Color(0xFF00E5FF),
    this.fingertipColor = const Color(0xFF76FF03),
    this.jointRadius = 5.0,
    this.boneWidth = 2.5,
  });

  /// MediaPipe hand skeleton connections
  static const List<List<int>> _connections = [
    // Thumb
    [0, 1], [1, 2], [2, 3], [3, 4],
    // Index
    [0, 5], [5, 6], [6, 7], [7, 8],
    // Middle
    [0, 9], [9, 10], [10, 11], [11, 12],
    // Ring
    [0, 13], [13, 14], [14, 15], [15, 16],
    // Pinky
    [0, 17], [17, 18], [18, 19], [19, 20],
    // Palm
    [5, 9], [9, 13], [13, 17],
  ];

  /// Fingertip indices
  static const Set<int> _fingertips = {4, 8, 12, 16, 20};

  @override
  void paint(Canvas canvas, Size size) {
    for (final hand in result.hands) {
      _paintHand(canvas, size, hand.landmarks);
    }
  }

  void _paintHand(Canvas canvas, Size size, HandLandmarks landmarks) {
    final bonePaint = Paint()
      ..color = boneColor
      ..strokeWidth = boneWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Draw bones
    for (final conn in _connections) {
      final a = _getOffset(landmarks.landmarks[conn[0]], size);
      final b = _getOffset(landmarks.landmarks[conn[1]], size);
      canvas.drawLine(a, b, bonePaint);
    }

    // Draw joints
    for (final lm in landmarks.landmarks) {
      final offset = _getOffset(lm, size);
      final isTip = _fingertips.contains(lm.landmark.index);

      final paint = Paint()
        ..color = isTip ? fingertipColor : jointColor
        ..style = PaintingStyle.fill;

      canvas.drawCircle(offset, isTip ? jointRadius + 2 : jointRadius, paint);

      // Outline
      canvas.drawCircle(
        offset,
        isTip ? jointRadius + 2 : jointRadius,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  Offset _getOffset(HandLandmark lm, Size size) {
    final x = mirrorX ? (1.0 - lm.x) * size.width : lm.x * size.width;
    final y = lm.y * size.height;
    return Offset(x, y);
  }

  @override
  bool shouldRepaint(HandLandmarkPainter oldDelegate) =>
      oldDelegate.result != result;
}
