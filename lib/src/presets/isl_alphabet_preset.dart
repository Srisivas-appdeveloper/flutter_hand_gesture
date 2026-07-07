import '../detectors/custom_gesture_trainer.dart';
import 'finger_pattern.dart';

/// A single Indian Sign Language (ISL) fingerspelling sign for a Tamil vowel
/// (உயிர் எழுத்து), described as a static finger pattern.
class IslAlphabetSign {
  /// Romanized name, e.g. `'a'`, `'aa'`.
  final String name;

  /// The vowel written in Tamil script, e.g. `'அ'`.
  final String tamilScript;

  /// Short description of the hand shape.
  final String description;

  /// Landmark-based finger pattern describing the hand shape.
  final Map<Finger, FingerState> fingerPattern;

  const IslAlphabetSign({
    required this.name,
    required this.tamilScript,
    required this.description,
    required this.fingerPattern,
  });

  @override
  String toString() => 'IslAlphabetSign($name / $tamilScript)';
}

/// A ready-made preset of ISL fingerspelling signs for the first five Tamil
/// vowels (அ, ஆ, இ, ஈ, உ).
///
/// ```dart
/// final trainer = CustomGestureTrainer();
/// await IslAlphabetPreset.loadInto(trainer);
/// final letter = trainer.predict(landmarks); // e.g. 'i'
/// final sign = IslAlphabetPreset.getSign(letter!);
/// print(sign?.tamilScript); // இ
/// ```
class IslAlphabetPreset {
  const IslAlphabetPreset._();

  /// The five bundled vowel signs.
  static const List<IslAlphabetSign> signs = [
    IslAlphabetSign(
      name: 'a',
      tamilScript: 'அ',
      description: 'Open palm, thumb out',
      fingerPattern: {
        Finger.thumb: FingerState.extended,
        Finger.index: FingerState.extended,
        Finger.middle: FingerState.extended,
        Finger.ring: FingerState.extended,
        Finger.pinky: FingerState.extended,
      },
    ),
    IslAlphabetSign(
      name: 'aa',
      tamilScript: 'ஆ',
      description: 'Open palm with wrist tilt',
      fingerPattern: {
        Finger.thumb: FingerState.extended,
        Finger.index: FingerState.extended,
        Finger.middle: FingerState.extended,
        Finger.ring: FingerState.extended,
        Finger.pinky: FingerState.folded,
      },
    ),
    IslAlphabetSign(
      name: 'i',
      tamilScript: 'இ',
      description: 'Pinky extended only',
      fingerPattern: {
        Finger.thumb: FingerState.folded,
        Finger.index: FingerState.folded,
        Finger.middle: FingerState.folded,
        Finger.ring: FingerState.folded,
        Finger.pinky: FingerState.extended,
      },
    ),
    IslAlphabetSign(
      name: 'ii',
      tamilScript: 'ஈ',
      description: 'Pinky + ring extended',
      fingerPattern: {
        Finger.thumb: FingerState.folded,
        Finger.index: FingerState.folded,
        Finger.middle: FingerState.folded,
        Finger.ring: FingerState.extended,
        Finger.pinky: FingerState.extended,
      },
    ),
    IslAlphabetSign(
      name: 'u',
      tamilScript: 'உ',
      description: 'Fist with thumb tucked',
      fingerPattern: {
        Finger.thumb: FingerState.folded,
        Finger.index: FingerState.folded,
        Finger.middle: FingerState.folded,
        Finger.ring: FingerState.folded,
        Finger.pinky: FingerState.folded,
      },
    ),
  ];

  /// How many synthetic samples to generate per sign. Must exceed
  /// [CustomGestureTrainer.minSamplesRequired] so each sign is predict-ready.
  static const int samplesPerSign = 6;

  /// Train [trainer] on every bundled vowel sign.
  ///
  /// Each sign's [IslAlphabetSign.fingerPattern] is synthesized into several
  /// slightly varied [HandLandmarks] samples and added under the sign's
  /// [IslAlphabetSign.name].
  static Future<void> loadInto(CustomGestureTrainer trainer) async {
    for (final sign in signs) {
      for (var variant = 0; variant < samplesPerSign; variant++) {
        await trainer.addSample(
          sign.name,
          FingerPatternSynthesizer.synthesize(
            sign.fingerPattern,
            variant: variant,
          ),
        );
      }
    }
  }

  /// Look up a vowel sign by its romanized [name], or null if not found.
  static IslAlphabetSign? getSign(String name) {
    for (final sign in signs) {
      if (sign.name == name) return sign;
    }
    return null;
  }
}
