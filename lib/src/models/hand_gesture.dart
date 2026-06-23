/// Enum of all supported built-in hand gestures
enum GestureType {
  /// ✊ Closed fist
  fist,

  /// 🖐 Open palm / all 5 fingers extended
  openPalm,

  /// 👍 Thumbs up
  thumbsUp,

  /// 👎 Thumbs down
  thumbsDown,

  /// ✌️ Peace / Victory sign (index + middle finger)
  peace,

  /// 👆 Pointing (index finger only)
  pointing,

  /// 🤘 Rock sign (index + pinky)
  rockSign,

  /// 🤙 Call me / Shaka (thumb + pinky)
  callMe,

  /// 👌 OK sign (thumb + index circle)
  okSign,

  /// 🖖 Vulcan salute (index+middle gap from ring+pinky)
  vulcanSalute,

  /// Custom user-trained gesture
  custom,

  /// No gesture / unknown
  unknown,
}

/// Represents a detected hand gesture
class HandGesture {
  /// The type of gesture detected
  final GestureType type;

  /// Confidence score from 0.0 to 1.0
  final double confidence;

  /// Which hand (left or right)
  final Handedness handedness;

  /// Custom gesture label (only when type == GestureType.custom)
  final String? customLabel;

  /// Timestamp of detection
  final DateTime timestamp;

  const HandGesture({
    required this.type,
    required this.confidence,
    required this.handedness,
    this.customLabel,
    required this.timestamp,
  });

  /// Returns display name for the gesture
  String get displayName {
    if (type == GestureType.custom && customLabel != null) {
      return customLabel!;
    }
    return type.name
        .replaceAllMapped(
          RegExp(r'[A-Z]'),
          (m) => ' ${m.group(0)}',
        )
        .trim()
        .split(' ')
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  /// Returns emoji for built-in gestures
  String get emoji {
    switch (type) {
      case GestureType.fist:
        return '✊';
      case GestureType.openPalm:
        return '🖐';
      case GestureType.thumbsUp:
        return '👍';
      case GestureType.thumbsDown:
        return '👎';
      case GestureType.peace:
        return '✌️';
      case GestureType.pointing:
        return '👆';
      case GestureType.rockSign:
        return '🤘';
      case GestureType.callMe:
        return '🤙';
      case GestureType.okSign:
        return '👌';
      case GestureType.vulcanSalute:
        return '🖖';
      case GestureType.custom:
        return '🤚';
      case GestureType.unknown:
        return '❓';
    }
  }

  bool get isUnknown => type == GestureType.unknown;

  @override
  String toString() =>
      'HandGesture(type: $type, confidence: ${confidence.toStringAsFixed(2)}, hand: $handedness)';
}

/// Which hand was detected
enum Handedness {
  left,
  right,
  unknown,
}
