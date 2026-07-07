/// Flutter Hand Gesture - Real-time hand gesture recognition package
/// by KalaiNova Infotech (kalainovainfotech.com)
///
/// Usage:
/// ```dart
/// final detector = HandGestureDetector();
/// await detector.initialize();
/// detector.gestureStream.listen((gesture) {
///   print('Detected: ${gesture.type}');
/// });
/// ```
library flutter_hand_gesture;

export 'src/models/hand_gesture.dart';
export 'src/models/hand_landmark.dart';
export 'src/models/gesture_result.dart';
export 'src/models/gesture_config.dart';
export 'src/detectors/hand_gesture_detector.dart';
export 'src/detectors/custom_gesture_trainer.dart';
export 'src/widgets/gesture_camera_view.dart';
export 'src/widgets/hand_landmark_painter.dart';
export 'src/utils/gesture_utils.dart';

// v2.0.0 — Tamil/ISL sign presets
export 'src/presets/finger_pattern.dart';
export 'src/presets/tamil_sign_preset.dart';
export 'src/presets/isl_alphabet_preset.dart';

// v2.0.0 — Gesture sequence recognition
export 'src/sequence/gesture_sequence_recognizer.dart';
export 'src/sequence/sequence_progress_painter.dart';

// v2.0.0 — Gesture → action mapping
export 'src/actions/gesture_action_mapper.dart';
