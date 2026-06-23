import '../models/hand_gesture.dart';
import '../models/hand_landmark.dart';

/// Rule-based gesture classifier using landmark geometry.
/// No external ML model needed for built-in gestures.
class GestureClassifier {
  /// Classify gesture from 21 hand landmarks
  static GestureType classify(HandLandmarks landmarks) {
    final bool thumb = landmarks.isThumbExtended;
    final bool index = landmarks.isIndexExtended;
    final bool middle = landmarks.isMiddleExtended;
    final bool ring = landmarks.isRingExtended;
    final bool pinky = landmarks.isPinkyExtended;

    // ✊ Fist — no fingers extended
    if (!thumb && !index && !middle && !ring && !pinky) {
      return GestureType.fist;
    }

    // 🖖 Vulcan — all extended with a gap between middle and ring fingers
    // (checked before open palm, which otherwise matches the same fingers)
    if (thumb && index && middle && ring && pinky && _isVulcan(landmarks)) {
      return GestureType.vulcanSalute;
    }

    // 🖐 Open palm — all extended
    if (thumb && index && middle && ring && pinky) {
      return GestureType.openPalm;
    }

    // 👍 Thumbs up — only thumb extended
    if (thumb && !index && !middle && !ring && !pinky) {
      return GestureType.thumbsUp;
    }

    // 👎 Thumbs down — thumb down (special check below)
    if (_isThumbsDown(landmarks)) {
      return GestureType.thumbsDown;
    }

    // ✌️ Peace — index + middle only
    if (!thumb && index && middle && !ring && !pinky) {
      return GestureType.peace;
    }

    // 👆 Pointing — index only
    if (!thumb && index && !middle && !ring && !pinky) {
      return GestureType.pointing;
    }

    // 🤘 Rock — index + pinky
    if (!thumb && index && !middle && !ring && pinky) {
      return GestureType.rockSign;
    }

    // 🤙 Call me — thumb + pinky
    if (thumb && !index && !middle && !ring && pinky) {
      return GestureType.callMe;
    }

    // 👌 OK sign — thumb tip close to index tip, others extended
    if (_isOkSign(landmarks)) {
      return GestureType.okSign;
    }

    return GestureType.unknown;
  }

  /// Thumbs down: thumb tip is below wrist
  static bool _isThumbsDown(HandLandmarks l) {
    final thumb = l.thumbTip;
    final wrist = l.wrist;
    // In image coords, y increases downward
    return thumb.y > wrist.y &&
        !l.isIndexExtended &&
        !l.isMiddleExtended &&
        !l.isRingExtended &&
        !l.isPinkyExtended;
  }

  /// OK sign: thumb tip and index tip are very close
  static bool _isOkSign(HandLandmarks l) {
    final dist = l.distanceBetween(LandmarkIndex.thumbTip, LandmarkIndex.indexTip);
    return dist < 0.07 && l.isMiddleExtended && l.isRingExtended && l.isPinkyExtended;
  }

  /// Vulcan: gap between middle and ring finger tips
  static bool _isVulcan(HandLandmarks l) {
    final middleTip = l[LandmarkIndex.middleTip];
    final ringTip = l[LandmarkIndex.ringTip];
    final gap = (middleTip.x - ringTip.x).abs();
    return gap > 0.06;
  }

  /// Estimate confidence based on landmark clarity
  static double estimateConfidence(HandLandmarks landmarks) {
    // Simple heuristic: average z-depth variance (flatter = more confident)
    final zValues = landmarks.landmarks.map((l) => l.z).toList();
    final mean = zValues.reduce((a, b) => a + b) / zValues.length;
    final variance = zValues.map((z) => (z - mean) * (z - mean)).reduce((a, b) => a + b) / zValues.length;
    // Lower variance in z = clearer hand = higher confidence
    return (1.0 - variance.clamp(0.0, 1.0)).clamp(0.7, 1.0);
  }
}
