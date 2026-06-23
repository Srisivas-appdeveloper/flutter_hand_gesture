import 'dart:async';
import 'dart:io' show Platform;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:hand_detection/hand_detection.dart' as hd;

import '../models/gesture_config.dart';
import '../models/gesture_result.dart';
import '../models/hand_gesture.dart';
import '../models/hand_landmark.dart';
import '../utils/gesture_utils.dart';

/// Main detector class. Processes camera frames and emits gesture results.
///
/// Real on-device hand-landmark detection is provided by the `hand_detection`
/// package (MediaPipe/TFLite, runs in a background isolate). The resulting
/// 21 landmarks are fed into [GestureClassifier] for built-in gestures.
///
/// Usage:
/// ```dart
/// final detector = HandGestureDetector();
/// await detector.initialize();
/// detector.gestureStream.listen((result) {
///   print(result.primaryGesture?.type);
/// });
/// await detector.startDetection();
/// // ...
/// await detector.dispose();
/// ```
class HandGestureDetector {
  final GestureConfig config;

  HandGestureDetector({this.config = const GestureConfig()});

  CameraController? _cameraController;
  CameraDescription? _camera;
  hd.HandDetector? _handDetector;

  final _gestureStreamController = StreamController<GestureResult>.broadcast();
  final _rawLandmarkController =
      StreamController<List<HandLandmarks>>.broadcast();

  bool _isInitialized = false;
  bool _isProcessing = false;

  /// Minimum gap between processed frames (~8 fps) to limit CPU/GPU load.
  static const Duration _minFrameInterval = Duration(milliseconds: 120);
  DateTime? _lastFrameStart;

  DateTime? _lastGestureTime;
  GestureType? _lastGestureType;

  /// Stream of gesture detection results
  Stream<GestureResult> get gestureStream => _gestureStreamController.stream;

  /// Stream of raw landmarks (for custom use)
  Stream<List<HandLandmarks>> get landmarkStream =>
      _rawLandmarkController.stream;

  /// Whether the detector is ready
  bool get isInitialized => _isInitialized;

  /// Access to camera controller (for preview widget)
  CameraController? get cameraController => _cameraController;

  /// Initialize the detector, the ML model, and the camera.
  Future<void> initialize({CameraDescription? camera}) async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) throw Exception('No cameras available');

    // Prefer front camera for selfie-mode gesture control
    final selectedCamera = camera ??
        cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.front,
          orElse: () => cameras.first,
        );
    _camera = selectedCamera;

    // Low resolution keeps frame conversion and inference cheap (less heat).
    _cameraController = CameraController(
      selectedCamera,
      ResolutionPreset.low,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );
    await _cameraController!.initialize();

    // Create the detector with MediaPipe's trained gesture recognizer enabled
    // (far more robust to hand rotation than rule-based geometry). Detection
    // runs in a background isolate inside the plugin.
    _handDetector = await hd.HandDetector.create(
      maxDetections: config.maxHands,
      detectorConf: config.minConfidence,
      enableGestures: true,
      gestureMinConfidence: config.minConfidence,
    );

    _isInitialized = true;
  }

  /// Start processing camera frames
  Future<void> startDetection() async {
    if (!_isInitialized) throw Exception('Call initialize() first');

    await _cameraController!.startImageStream((CameraImage image) {
      final now = DateTime.now();
      // Throttle: skip if a frame is in flight, or if we processed one too
      // recently. Caps inference to ~8 fps regardless of camera frame rate —
      // this is the main lever against lag and overheating.
      if (_isProcessing) return;
      if (_lastFrameStart != null &&
          now.difference(_lastFrameStart!) < _minFrameInterval) {
        return;
      }
      _lastFrameStart = now;
      _isProcessing = true;
      _processFrame(image).whenComplete(() => _isProcessing = false);
    });
  }

  /// Stop detection but keep camera alive
  Future<void> stopDetection() async {
    await _cameraController?.stopImageStream();
  }

  /// Process a single camera frame
  Future<void> _processFrame(CameraImage image) async {
    final detector = _handDetector;
    if (detector == null) return;

    final stopwatch = Stopwatch()..start();
    try {
      final hands = await detector.detectFromCameraImage(
        image,
        rotation: _rotationFor(_camera?.sensorOrientation ?? 0),
        isBgra: Platform.isMacOS,
        maxDim: 256,
      );
      stopwatch.stop();

      final result = _buildResult(hands, stopwatch.elapsedMilliseconds);
      _emit(result);
    } catch (e) {
      debugPrint('[HandGestureDetector] Frame error: $e');
    }
  }

  /// Convert detector output into a [GestureResult].
  GestureResult _buildResult(List<hd.Hand> hands, int elapsedMs) {
    final handResults = <HandResult>[];

    for (final hand in hands.take(config.maxHands)) {
      if (hand.landmarks.length < 21) continue;

      final landmarks = _mapLandmarks(hand);

      // Prefer MediaPipe's trained gesture recognizer. Fall back to the
      // rule-based classifier for gestures it doesn't cover (rock, call me,
      // OK, vulcan) or when it's unsure.
      final mapped =
          hand.gesture == null ? null : _mapGesture(hand.gesture!.type);
      final GestureType type;
      final double confidence;
      if (mapped != null) {
        type = mapped;
        confidence = hand.gesture!.confidence.clamp(0.0, 1.0).toDouble();
      } else {
        type = GestureClassifier.classify(landmarks);
        confidence = hand.score.clamp(0.0, 1.0).toDouble();
      }

      handResults.add(
        HandResult(
          gesture: HandGesture(
            type: type,
            confidence: confidence,
            handedness: _mapHandedness(hand.handedness),
            timestamp: DateTime.now(),
          ),
          landmarks: landmarks,
          boundingBox: _boundingBoxOf(landmarks),
        ),
      );
    }

    return GestureResult(
      hands: handResults,
      timestamp: DateTime.now(),
      processingTimeMs: elapsedMs,
    );
  }

  /// Emit a result, applying debounce and target-gesture filtering.
  void _emit(GestureResult result) {
    if (result.hasHands) {
      final gesture = result.primaryGesture!;
      final now = DateTime.now();

      if (_lastGestureType == gesture.type &&
          _lastGestureTime != null &&
          now.difference(_lastGestureTime!) < config.debounceDuration) {
        return; // Skip debounced
      }

      if (config.targetGestures.isNotEmpty &&
          !config.targetGestures.contains(gesture.type)) {
        return;
      }

      _lastGestureType = gesture.type;
      _lastGestureTime = now;
    }

    if (!_gestureStreamController.isClosed) {
      _gestureStreamController.add(result);
    }

    if (result.hasHands && !_rawLandmarkController.isClosed) {
      _rawLandmarkController
          .add(result.hands.map((h) => h.landmarks).toList());
    }
  }

  /// Map the plugin's 21 landmarks (MediaPipe order) onto [HandLandmarks].
  ///
  /// The plugin reports coordinates in image pixel space, so we normalize to
  /// 0..1 — the range [GestureClassifier] and the painter expect.
  HandLandmarks _mapLandmarks(hd.Hand hand) {
    final w = hand.imageWidth == 0 ? 1 : hand.imageWidth;
    final h = hand.imageHeight == 0 ? 1 : hand.imageHeight;
    return HandLandmarks(
      List.generate(21, (i) {
        final lm = hand.landmarks[i];
        return HandLandmark(
          landmark: LandmarkIndex.values[i],
          x: lm.x / w,
          y: lm.y / h,
          z: lm.z,
        );
      }),
    );
  }

  /// Map a camera sensor orientation (degrees) to the plugin's rotation enum.
  /// A 0° orientation needs no rotation, expressed as null.
  hd.CameraFrameRotation? _rotationFor(int degrees) {
    switch (degrees % 360) {
      case 90:
        return hd.CameraFrameRotation.cw90;
      case 180:
        return hd.CameraFrameRotation.cw180;
      case 270:
        return hd.CameraFrameRotation.cw270;
      default:
        return null;
    }
  }

  /// Compute a normalized bounding box from the landmarks themselves
  /// (robust regardless of the plugin's box coordinate convention).
  NormalizedRect _boundingBoxOf(HandLandmarks landmarks) {
    var minX = 1.0, minY = 1.0, maxX = 0.0, maxY = 0.0;
    for (final lm in landmarks.landmarks) {
      if (lm.x < minX) minX = lm.x;
      if (lm.y < minY) minY = lm.y;
      if (lm.x > maxX) maxX = lm.x;
      if (lm.y > maxY) maxY = lm.y;
    }
    return NormalizedRect(left: minX, top: minY, right: maxX, bottom: maxY);
  }

  /// Map the plugin's trained gesture types onto built-in [GestureType]s.
  /// Returns null for gestures with no built-in equivalent (or unknown), so
  /// the caller can fall back to the rule-based classifier.
  GestureType? _mapGesture(hd.GestureType g) {
    switch (g) {
      case hd.GestureType.closedFist:
        return GestureType.fist;
      case hd.GestureType.openPalm:
        return GestureType.openPalm;
      case hd.GestureType.pointingUp:
        return GestureType.pointing;
      case hd.GestureType.thumbUp:
        return GestureType.thumbsUp;
      case hd.GestureType.thumbDown:
        return GestureType.thumbsDown;
      case hd.GestureType.victory:
        return GestureType.peace;
      case hd.GestureType.iLoveYou:
      case hd.GestureType.unknown:
        return null;
    }
  }

  Handedness _mapHandedness(hd.Handedness? h) {
    switch (h) {
      case hd.Handedness.left:
        return Handedness.left;
      case hd.Handedness.right:
        return Handedness.right;
      case null:
        return Handedness.unknown;
    }
  }

  /// Process a static image (for photo-based detection).
  Future<GestureResult> detectFromImage(Uint8List imageBytes) async {
    final detector = _handDetector;
    if (detector == null) {
      throw Exception('Call initialize() first');
    }
    final hands = await detector.detect(imageBytes);
    return _buildResult(hands, 0);
  }

  /// Dispose all resources
  Future<void> dispose() async {
    await stopDetection();
    await _cameraController?.dispose();
    _handDetector?.dispose();
    await _gestureStreamController.close();
    await _rawLandmarkController.close();
    _isInitialized = false;
  }
}
