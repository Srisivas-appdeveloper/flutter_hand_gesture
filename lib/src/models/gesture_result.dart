import 'hand_gesture.dart';
import 'hand_landmark.dart';

/// Full result from one detection frame
class GestureResult {
  /// All detected hands in the frame
  final List<HandResult> hands;

  /// Frame timestamp
  final DateTime timestamp;

  /// Processing time in milliseconds
  final int processingTimeMs;

  const GestureResult({
    required this.hands,
    required this.timestamp,
    required this.processingTimeMs,
  });

  /// Whether any hands were detected
  bool get hasHands => hands.isNotEmpty;

  /// Primary (first) hand result, or null
  HandResult? get primaryHand => hands.isEmpty ? null : hands.first;

  /// Primary gesture, or null
  HandGesture? get primaryGesture => primaryHand?.gesture;

  /// Empty result (no hands)
  static GestureResult empty() => GestureResult(
        hands: [],
        timestamp: DateTime.now(),
        processingTimeMs: 0,
      );
}

/// Result for a single detected hand
class HandResult {
  /// Detected gesture
  final HandGesture gesture;

  /// 21 hand landmarks
  final HandLandmarks landmarks;

  /// Bounding box (normalized 0.0 - 1.0)
  final NormalizedRect boundingBox;

  const HandResult({
    required this.gesture,
    required this.landmarks,
    required this.boundingBox,
  });
}

/// Normalized bounding rectangle
class NormalizedRect {
  final double left;
  final double top;
  final double right;
  final double bottom;

  const NormalizedRect({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  double get width => right - left;
  double get height => bottom - top;
}
