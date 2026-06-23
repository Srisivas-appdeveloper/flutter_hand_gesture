import 'hand_gesture.dart';

/// Configuration for the hand gesture detector
class GestureConfig {
  /// Minimum confidence to report a gesture (0.0 - 1.0)
  final double minConfidence;

  /// Maximum number of hands to detect simultaneously
  final int maxHands;

  /// Whether to enable landmark overlay drawing
  final bool showLandmarks;

  /// Whether to enable bounding box drawing
  final bool showBoundingBox;

  /// Which gestures to listen for (empty = all)
  final List<GestureType> targetGestures;

  /// Debounce duration — ignore repeated same gesture within this window
  final Duration debounceDuration;

  /// Whether to mirror the camera feed (selfie cam)
  final bool mirrorCamera;

  /// Whether to run on background isolate (recommended: true)
  final bool useBackgroundIsolate;

  const GestureConfig({
    this.minConfidence = 0.75,
    this.maxHands = 1,
    this.showLandmarks = true,
    this.showBoundingBox = false,
    this.targetGestures = const [],
    this.debounceDuration = const Duration(milliseconds: 500),
    this.mirrorCamera = true,
    this.useBackgroundIsolate = true,
  });

  GestureConfig copyWith({
    double? minConfidence,
    int? maxHands,
    bool? showLandmarks,
    bool? showBoundingBox,
    List<GestureType>? targetGestures,
    Duration? debounceDuration,
    bool? mirrorCamera,
    bool? useBackgroundIsolate,
  }) {
    return GestureConfig(
      minConfidence: minConfidence ?? this.minConfidence,
      maxHands: maxHands ?? this.maxHands,
      showLandmarks: showLandmarks ?? this.showLandmarks,
      showBoundingBox: showBoundingBox ?? this.showBoundingBox,
      targetGestures: targetGestures ?? this.targetGestures,
      debounceDuration: debounceDuration ?? this.debounceDuration,
      mirrorCamera: mirrorCamera ?? this.mirrorCamera,
      useBackgroundIsolate: useBackgroundIsolate ?? this.useBackgroundIsolate,
    );
  }
}
