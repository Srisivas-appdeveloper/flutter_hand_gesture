import '../models/hand_landmark.dart';

/// The five fingers of a hand, used to describe a static gesture pattern
/// independently of raw landmark coordinates.
///
/// Implemented as a const class rather than an enum so the index finger can be
/// named [Finger.index] (Dart enums reserve `index` for the ordinal getter).
class Finger {
  /// Human-readable name, e.g. `'index'`.
  final String name;

  /// Position from the thumb (0) to the pinky (4).
  final int position;

  const Finger._(this.name, this.position);

  /// 👍 Thumb
  static const Finger thumb = Finger._('thumb', 0);

  /// ☝️ Index finger
  static const Finger index = Finger._('index', 1);

  /// 🖕 Middle finger
  static const Finger middle = Finger._('middle', 2);

  /// 💍 Ring finger
  static const Finger ring = Finger._('ring', 3);

  /// 🤙 Pinky (little) finger
  static const Finger pinky = Finger._('pinky', 4);

  /// All fingers, thumb → pinky.
  static const List<Finger> values = [thumb, index, middle, ring, pinky];

  @override
  String toString() => 'Finger.$name';
}

/// Whether a [Finger] is extended (straight) or folded (curled into the palm).
///
/// Static finger states are enough to describe many sign-language hand shapes,
/// but cannot capture motion (e.g. a wagging finger) or palm orientation
/// (e.g. thumbs-up vs thumbs-down). Presets built on top of [FingerState]
/// therefore approximate such signs by their resting hand shape.
enum FingerState {
  /// The finger is straight / pointing out.
  extended,

  /// The finger is curled into the palm.
  folded,
}

/// Converts a high-level [Finger] → [FingerState] map into synthetic
/// [HandLandmarks] that are geometrically consistent with the existing
/// rule-based classifier and KNN trainer.
///
/// This lets sign-language presets ship as readable finger patterns while still
/// feeding the landmark-based [CustomGestureTrainer] used elsewhere in the
/// package. The synthesized hand is an idealized, upright right hand; small
/// deterministic [variant] offsets shift the whole hand so multiple distinct
/// training samples can be generated from one pattern.
class FingerPatternSynthesizer {
  const FingerPatternSynthesizer._();

  /// Base x position of each non-thumb finger column (normalized 0–1).
  static const Map<Finger, double> _columnX = {
    Finger.index: 0.40,
    Finger.middle: 0.50,
    Finger.ring: 0.60,
    Finger.pinky: 0.68,
  };

  /// Landmark indices for each non-thumb finger, ordered mcp → pip → dip → tip.
  static const Map<Finger, List<LandmarkIndex>> _fingerJoints = {
    Finger.index: [
      LandmarkIndex.indexMcp,
      LandmarkIndex.indexPip,
      LandmarkIndex.indexDip,
      LandmarkIndex.indexTip,
    ],
    Finger.middle: [
      LandmarkIndex.middleMcp,
      LandmarkIndex.middlePip,
      LandmarkIndex.middleDip,
      LandmarkIndex.middleTip,
    ],
    Finger.ring: [
      LandmarkIndex.ringMcp,
      LandmarkIndex.ringPip,
      LandmarkIndex.ringDip,
      LandmarkIndex.ringTip,
    ],
    Finger.pinky: [
      LandmarkIndex.pinkyMcp,
      LandmarkIndex.pinkyPip,
      LandmarkIndex.pinkyDip,
      LandmarkIndex.pinkyTip,
    ],
  };

  /// Build a synthetic [HandLandmarks] for [pattern].
  ///
  /// Any finger missing from [pattern] is treated as [FingerState.folded].
  /// [variant] applies a small, deterministic whole-hand offset so repeated
  /// calls yield slightly different (but equivalent) samples — useful for
  /// satisfying the trainer's minimum-sample requirement.
  static HandLandmarks synthesize(
    Map<Finger, FingerState> pattern, {
    int variant = 0,
  }) {
    // Deterministic offset, centered around variant 0 (range roughly ±0.0125).
    final dx = (variant % 5 - 2) * 0.005;
    final dy = ((variant ~/ 5) % 5 - 2) * 0.005;

    final points = List<HandLandmark>.filled(
      21,
      const HandLandmark(
        landmark: LandmarkIndex.wrist,
        x: 0,
        y: 0,
        z: 0,
      ),
    );

    void put(LandmarkIndex idx, double x, double y) {
      points[idx.index] = HandLandmark(
        landmark: idx,
        x: x + dx,
        y: y + dy,
        z: 0,
      );
    }

    // Wrist at the bottom-center.
    put(LandmarkIndex.wrist, 0.50, 0.92);

    // Four straight fingers fan up from a common mcp row.
    const mcpY = 0.62;
    for (final finger in _columnX.keys) {
      final x = _columnX[finger]!;
      final joints = _fingerJoints[finger]!;
      final extended = (pattern[finger] ?? FingerState.folded) ==
          FingerState.extended;

      put(joints[0], x, mcpY); // mcp
      if (extended) {
        // Tip well above mcp → isFingerExtended (tip.y < mcp.y) is true.
        put(joints[1], x, mcpY - 0.12); // pip
        put(joints[2], x, mcpY - 0.22); // dip
        put(joints[3], x, mcpY - 0.30); // tip
      } else {
        // Curled: tip drops below mcp → not extended.
        put(joints[1], x, mcpY - 0.04); // pip
        put(joints[2], x, mcpY - 0.01); // dip
        put(joints[3], x, mcpY + 0.04); // tip
      }
    }

    // Thumb sits to the side; "extended" pushes the tip out horizontally so
    // HandLandmarks.isThumbExtended (|tipX - mcpX| > 0.05) reports true.
    final thumbExtended =
        (pattern[Finger.thumb] ?? FingerState.folded) == FingerState.extended;
    put(LandmarkIndex.thumbCmc, 0.40, 0.78);
    put(LandmarkIndex.thumbMcp, 0.36, 0.70);
    if (thumbExtended) {
      put(LandmarkIndex.thumbIp, 0.30, 0.66);
      put(LandmarkIndex.thumbTip, 0.24, 0.62);
    } else {
      put(LandmarkIndex.thumbIp, 0.39, 0.66);
      put(LandmarkIndex.thumbTip, 0.38, 0.63);
    }

    return HandLandmarks(points);
  }
}
