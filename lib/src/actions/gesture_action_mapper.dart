import '../models/hand_gesture.dart';

/// Maps gestures and named sequences to application-defined action strings.
///
/// This is a thin lookup layer: you decide what the action strings mean and how
/// to handle them. Pair it with [GestureSequenceRecognizer] to also resolve
/// multi-step sequences.
///
/// ```dart
/// final mapper = GestureActionMapper.accessibility();
/// final action = mapper.resolve(GestureType.thumbsUp); // 'scroll_up'
/// ```
class GestureActionMapper {
  final Map<GestureType, String> _gestureActions = {};
  final Map<String, String> _sequenceActions = {};

  /// Map a single [gesture] to an [action] string. Overwrites any existing
  /// mapping for that gesture.
  void on(GestureType gesture, String action) {
    _gestureActions[gesture] = action;
  }

  /// Map a sequence (by its [GestureSequence.name]) to an [action] string.
  void onSequence(String sequenceName, String action) {
    _sequenceActions[sequenceName] = action;
  }

  /// Resolve a detected [gesture] to its action string, or null if unmapped.
  String? resolve(GestureType gesture) => _gestureActions[gesture];

  /// Resolve a completed sequence (by name) to its action string, or null if
  /// unmapped.
  String? resolveSequence(String sequenceName) =>
      _sequenceActions[sequenceName];

  /// All registered gesture → action mappings.
  Map<GestureType, String> get gestureActions =>
      Map.unmodifiable(_gestureActions);

  /// All registered sequence → action mappings.
  Map<String, String> get sequenceActions => Map.unmodifiable(_sequenceActions);

  /// A predefined mapping geared toward accessibility / hands-free control.
  static GestureActionMapper accessibility() => GestureActionMapper()
    ..on(GestureType.thumbsUp, 'scroll_up')
    ..on(GestureType.thumbsDown, 'scroll_down')
    ..on(GestureType.openPalm, 'pause')
    ..on(GestureType.fist, 'stop')
    ..on(GestureType.pointing, 'select')
    ..on(GestureType.peace, 'back');

  /// A predefined mapping geared toward slide presentations.
  static GestureActionMapper presentation() => GestureActionMapper()
    ..on(GestureType.pointing, 'next_slide')
    ..on(GestureType.thumbsDown, 'prev_slide')
    ..on(GestureType.openPalm, 'pause_timer')
    ..on(GestureType.fist, 'black_screen');
}
