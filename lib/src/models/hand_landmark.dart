import 'dart:math';
import 'dart:ui';

/// MediaPipe hand landmark indices (21 points)
/// Declared in MediaPipe order so each value's built-in [Enum.index]
/// (0–20) matches its landmark index.
enum LandmarkIndex {
  wrist,
  thumbCmc,
  thumbMcp,
  thumbIp,
  thumbTip,
  indexMcp,
  indexPip,
  indexDip,
  indexTip,
  middleMcp,
  middlePip,
  middleDip,
  middleTip,
  ringMcp,
  ringPip,
  ringDip,
  ringTip,
  pinkyMcp,
  pinkyPip,
  pinkyDip,
  pinkyTip,
}

/// A single 3D hand landmark point
class HandLandmark {
  /// Landmark type
  final LandmarkIndex landmark;

  /// Normalized x position (0.0 - 1.0)
  final double x;

  /// Normalized y position (0.0 - 1.0)
  final double y;

  /// Normalized z depth (relative to wrist)
  final double z;

  const HandLandmark({
    required this.landmark,
    required this.x,
    required this.y,
    required this.z,
  });

  /// Convert to Flutter Offset (for painting)
  Offset toOffset(Size canvasSize) =>
      Offset(x * canvasSize.width, y * canvasSize.height);

  @override
  String toString() =>
      'HandLandmark(${landmark.name}: x=${x.toStringAsFixed(3)}, y=${y.toStringAsFixed(3)}, z=${z.toStringAsFixed(3)})';
}

/// Complete set of 21 landmarks for one hand
class HandLandmarks {
  final List<HandLandmark> landmarks;

  const HandLandmarks(this.landmarks);

  /// Get a specific landmark by index enum
  HandLandmark operator [](LandmarkIndex index) =>
      landmarks[index.index];

  /// Convenience getters for key points
  HandLandmark get wrist => this[LandmarkIndex.wrist];
  HandLandmark get thumbTip => this[LandmarkIndex.thumbTip];
  HandLandmark get indexTip => this[LandmarkIndex.indexTip];
  HandLandmark get middleTip => this[LandmarkIndex.middleTip];
  HandLandmark get ringTip => this[LandmarkIndex.ringTip];
  HandLandmark get pinkyTip => this[LandmarkIndex.pinkyTip];

  HandLandmark get indexMcp => this[LandmarkIndex.indexMcp];
  HandLandmark get middleMcp => this[LandmarkIndex.middleMcp];
  HandLandmark get ringMcp => this[LandmarkIndex.ringMcp];
  HandLandmark get pinkyMcp => this[LandmarkIndex.pinkyMcp];

  /// Check if a finger is extended (tip above mcp in y-axis)
  bool isFingerExtended(LandmarkIndex tip, LandmarkIndex mcp) {
    return this[tip].y < this[mcp].y;
  }

  bool get isThumbExtended =>
      (thumbTip.x - this[LandmarkIndex.thumbMcp].x).abs() > 0.05;

  bool get isIndexExtended =>
      isFingerExtended(LandmarkIndex.indexTip, LandmarkIndex.indexMcp);

  bool get isMiddleExtended =>
      isFingerExtended(LandmarkIndex.middleTip, LandmarkIndex.middleMcp);

  bool get isRingExtended =>
      isFingerExtended(LandmarkIndex.ringTip, LandmarkIndex.ringMcp);

  bool get isPinkyExtended =>
      isFingerExtended(LandmarkIndex.pinkyTip, LandmarkIndex.pinkyMcp);

  /// Count how many fingers are extended (thumb excluded)
  int get extendedFingerCount {
    int count = 0;
    if (isIndexExtended) count++;
    if (isMiddleExtended) count++;
    if (isRingExtended) count++;
    if (isPinkyExtended) count++;
    return count;
  }

  /// Euclidean distance between two landmarks (in normalized units)
  double distanceBetween(LandmarkIndex a, LandmarkIndex b) {
    final la = this[a];
    final lb = this[b];
    final dx = la.x - lb.x;
    final dy = la.y - lb.y;
    return sqrt(dx * dx + dy * dy);
  }

  /// Flatten to a feature vector (for custom gesture ML)
  List<double> toFeatureVector() {
    return landmarks.expand((l) => [l.x, l.y, l.z]).toList();
  }
}
