import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../detectors/hand_gesture_detector.dart';
import '../models/gesture_config.dart';
import '../models/gesture_result.dart';
import '../models/hand_gesture.dart';
import 'hand_landmark_painter.dart';

/// A ready-to-use camera widget with hand gesture detection overlay.
///
/// Handles camera lifecycle, landmark painting, and gesture callbacks.
///
/// Usage:
/// ```dart
/// GestureCameraView(
///   config: GestureConfig(minConfidence: 0.8),
///   onGestureDetected: (gesture) {
///     print('${gesture.emoji} ${gesture.displayName}');
///   },
/// )
/// ```
class GestureCameraView extends StatefulWidget {
  /// Gesture detection configuration
  final GestureConfig config;

  /// Called when a gesture is detected
  final void Function(HandGesture gesture)? onGestureDetected;

  /// Called with full detection result (includes landmarks)
  final void Function(GestureResult result)? onResult;

  /// Custom overlay builder (receives result for custom painting)
  final Widget Function(BuildContext context, GestureResult? result)? overlayBuilder;

  /// Show gesture name label on screen
  final bool showGestureLabel;

  /// Show landmark skeleton overlay
  final bool showLandmarks;

  const GestureCameraView({
    super.key,
    this.config = const GestureConfig(),
    this.onGestureDetected,
    this.onResult,
    this.overlayBuilder,
    this.showGestureLabel = true,
    this.showLandmarks = true,
  });

  @override
  State<GestureCameraView> createState() => _GestureCameraViewState();
}

class _GestureCameraViewState extends State<GestureCameraView> {
  late final HandGestureDetector _detector;
  GestureResult? _lastResult;
  bool _isReady = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _detector = HandGestureDetector(config: widget.config);
    try {
      await _detector.initialize();
      await _detector.startDetection();

      _detector.gestureStream.listen((result) {
        if (!mounted) return;
        setState(() => _lastResult = result);
        widget.onResult?.call(result);
        if (result.primaryGesture != null &&
            !result.primaryGesture!.isUnknown) {
          widget.onGestureDetected?.call(result.primaryGesture!);
        }
      });

      if (mounted) setState(() => _isReady = true);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  @override
  void dispose() {
    _detector.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return _ErrorView(error: _error!);
    }

    if (!_isReady || _detector.cameraController == null) {
      return const _LoadingView();
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        // Camera preview
        CameraPreview(_detector.cameraController!),

        // Landmark overlay
        if (widget.showLandmarks && _lastResult != null)
          CustomPaint(
            painter: HandLandmarkPainter(
              result: _lastResult!,
              mirrorX: widget.config.mirrorCamera,
            ),
          ),

        // Custom overlay
        if (widget.overlayBuilder != null)
          widget.overlayBuilder!(context, _lastResult),

        // Gesture label
        if (widget.showGestureLabel)
          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: _GestureLabel(result: _lastResult),
          ),
      ],
    );
  }
}

class _GestureLabel extends StatefulWidget {
  final GestureResult? result;
  const _GestureLabel({this.result});

  @override
  State<_GestureLabel> createState() => _GestureLabelState();
}

class _GestureLabelState extends State<_GestureLabel> {
  /// Last gesture worth showing — retained while fading out so the content
  /// doesn't vanish abruptly when detection momentarily drops.
  HandGesture? _shown;

  @override
  void didUpdateWidget(_GestureLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final gesture = widget.result?.primaryGesture;
    if (gesture != null && !gesture.isUnknown) {
      _shown = gesture;
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.result?.primaryGesture;
    final visible = current != null && !current.isUnknown;
    final gesture = _shown;

    // A single persistent widget faded via opacity — avoids AnimatedSwitcher's
    // overlapping keyed children, which crash when detection flaps every frame.
    return IgnorePointer(
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: visible ? 1.0 : 0.0,
        child: gesture == null
            ? const SizedBox.shrink()
            : Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(gesture.emoji,
                          style: const TextStyle(fontSize: 28)),
                      const SizedBox(width: 10),
                      Text(
                        gesture.displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${(gesture.confidence * 100).round()}%',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Initializing camera...',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  const _ErrorView({required this.error});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              Text(
                'Camera Error',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                error,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
