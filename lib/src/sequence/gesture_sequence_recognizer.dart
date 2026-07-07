import 'dart:async';

import '../models/gesture_result.dart';
import '../models/hand_gesture.dart';

/// An ordered sequence of gestures that, when performed in order, fire as a
/// single named action.
///
/// Example: `thumbsUp → peace → openPalm` = `'unlock'`.
class GestureSequence {
  /// Unique machine-readable identifier, e.g. `'unlock'`.
  final String name;

  /// Human-readable label, e.g. `'Unlock'`.
  final String label;

  /// The ordered gestures that make up the sequence.
  final List<GestureType> steps;

  /// Optional per-sequence override for the inter-step timeout. When null the
  /// recognizer's global timeout applies.
  final Duration? stepTimeout;

  const GestureSequence({
    required this.name,
    required this.label,
    required this.steps,
    this.stepTimeout,
  });

  @override
  String toString() => 'GestureSequence($name: ${steps.map((s) => s.name).join(' → ')})';
}

/// Mutable progress for one in-flight [GestureSequence].
class _SequenceState {
  /// Number of leading steps matched so far.
  int matched = 0;

  /// Timestamp of the most recently matched step.
  DateTime? lastStepTime;

  /// Timestamp the sequence last completed (for cooldown).
  DateTime? lastFiredTime;
}

/// Recognizes ordered sequences of gestures as single named actions.
///
/// Feed each detected gesture into [update] (or pipe a gesture stream through
/// [bind]); when the gestures arrive in a registered order within the allowed
/// timing, the matching [GestureSequence] is returned.
///
/// ```dart
/// final recognizer = GestureSequenceRecognizer()
///   ..registerAll(GestureSequenceRecognizer.defaults);
///
/// recognizer.bind(detector.gestureStream).listen((seq) {
///   print('Matched: ${seq.label}');
/// });
/// ```
class GestureSequenceRecognizer {
  /// Maximum milliseconds allowed between consecutive steps before an in-flight
  /// sequence resets. Overridden per-sequence by [GestureSequence.stepTimeout].
  final int stepTimeoutMs;

  /// Milliseconds that must elapse after a sequence fires before the same
  /// sequence can fire again.
  final int cooldownMs;

  final List<GestureSequence> _sequences = [];
  final Map<String, _SequenceState> _states = {};

  GestureSequenceRecognizer({
    this.stepTimeoutMs = 2000,
    this.cooldownMs = 1500,
  });

  /// Register a single sequence.
  void register(GestureSequence sequence) {
    _sequences.add(sequence);
    _states[sequence.name] = _SequenceState();
  }

  /// Register several sequences at once.
  void registerAll(List<GestureSequence> sequences) {
    for (final sequence in sequences) {
      register(sequence);
    }
  }

  /// All registered sequences, in registration order.
  List<GestureSequence> get sequences => List.unmodifiable(_sequences);

  /// Feed a single detected gesture and timestamp.
  ///
  /// Returns the [GestureSequence] that just completed, or null if none did.
  /// If multiple sequences complete on the same gesture, the one registered
  /// first is returned.
  GestureSequence? update(GestureType gesture, DateTime timestamp) {
    GestureSequence? matchedSequence;

    for (final sequence in _sequences) {
      final state = _states[sequence.name]!;

      // Respect cooldown: a recently-fired sequence ignores input until the
      // cooldown elapses.
      if (state.lastFiredTime != null &&
          timestamp.difference(state.lastFiredTime!).inMilliseconds <
              cooldownMs) {
        continue;
      }

      // Reset an in-flight sequence whose last step is too old.
      final timeout = sequence.stepTimeout?.inMilliseconds ?? stepTimeoutMs;
      if (state.matched > 0 &&
          state.lastStepTime != null &&
          timestamp.difference(state.lastStepTime!).inMilliseconds > timeout) {
        state.matched = 0;
        state.lastStepTime = null;
      }

      final expected = sequence.steps[state.matched];
      if (gesture == expected) {
        state.matched++;
        state.lastStepTime = timestamp;

        if (state.matched >= sequence.steps.length) {
          // Sequence complete.
          state.matched = 0;
          state.lastStepTime = null;
          state.lastFiredTime = timestamp;
          matchedSequence ??= sequence;
        }
      } else if (gesture == sequence.steps.first) {
        // Wrong gesture, but it's a fresh start of this sequence.
        state.matched = 1;
        state.lastStepTime = timestamp;
      } else {
        // Unrelated gesture breaks the in-flight sequence.
        state.matched = 0;
        state.lastStepTime = null;
      }
    }

    return matchedSequence;
  }

  /// Pipe a [GestureResult] stream (e.g. `detector.gestureStream`) and emit a
  /// [GestureSequence] each time one completes.
  ///
  /// The returned stream is a broadcast stream. Only the primary gesture of
  /// each result is considered, and `unknown` gestures are ignored.
  Stream<GestureSequence> bind(Stream<GestureResult> gestureStream) {
    late final StreamController<GestureSequence> controller;
    StreamSubscription<GestureResult>? subscription;

    controller = StreamController<GestureSequence>.broadcast(
      onListen: () {
        subscription = gestureStream.listen(
          (result) {
            final gesture = result.primaryGesture;
            if (gesture == null || gesture.isUnknown) return;
            final matched = update(gesture.type, result.timestamp);
            if (matched != null && !controller.isClosed) {
              controller.add(matched);
            }
          },
          onError: controller.addError,
          onDone: controller.close,
        );
      },
      onCancel: () async {
        await subscription?.cancel();
        subscription = null;
      },
    );

    return controller.stream;
  }

  /// Current progress toward each sequence: sequence name → steps completed.
  Map<String, int> get progress {
    return {
      for (final sequence in _sequences)
        sequence.name: _states[sequence.name]!.matched,
    };
  }

  /// Total step count for each sequence: sequence name → total steps.
  ///
  /// Convenient to pass alongside [progress] to a progress painter.
  Map<String, int> get totalSteps {
    return {
      for (final sequence in _sequences) sequence.name: sequence.steps.length,
    };
  }

  /// Reset all in-flight progress (cooldown timers are preserved).
  void reset() {
    for (final state in _states.values) {
      state.matched = 0;
      state.lastStepTime = null;
    }
  }

  /// A handful of generally-useful predefined sequences.
  static List<GestureSequence> get defaults => const [
        GestureSequence(
          name: 'unlock',
          label: 'Unlock',
          steps: [
            GestureType.thumbsUp,
            GestureType.peace,
            GestureType.openPalm,
          ],
        ),
        GestureSequence(
          name: 'screenshot',
          label: 'Screenshot',
          steps: [GestureType.peace, GestureType.fist],
        ),
        GestureSequence(
          name: 'dismiss',
          label: 'Dismiss',
          steps: [GestureType.openPalm, GestureType.fist],
        ),
      ];
}
