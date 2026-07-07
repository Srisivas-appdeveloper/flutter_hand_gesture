import '../detectors/custom_gesture_trainer.dart';
import 'finger_pattern.dart';

/// A single Tamil / Indian Sign Language (ISL) hand sign described as a static
/// finger pattern.
///
/// Note: some Tamil signs are distinguished in real use by motion (e.g. a
/// wagging finger for *illai*) or palm orientation (e.g. *nalla* vs *ketta*),
/// which a static [fingerPattern] cannot capture. Such signs are approximated
/// by their resting hand shape and may share a pattern with another sign.
class TamilSign {
  /// Romanized name, e.g. `'vanakkam'`.
  final String name;

  /// The word written in Tamil script, e.g. `'வணக்கம்'`.
  final String tamilScript;

  /// English meaning, e.g. `'Hello / Greetings'`.
  final String meaning;

  /// A representative emoji for the sign.
  final String emoji;

  /// Landmark-based finger pattern describing the hand shape.
  final Map<Finger, FingerState> fingerPattern;

  const TamilSign({
    required this.name,
    required this.tamilScript,
    required this.meaning,
    required this.emoji,
    required this.fingerPattern,
  });

  @override
  String toString() => 'TamilSign($name / $tamilScript)';
}

/// A ready-made preset of Tamil / ISL hand signs.
///
/// Load the signs into a [CustomGestureTrainer] and recognize them from live
/// landmarks:
/// ```dart
/// final trainer = CustomGestureTrainer();
/// await TamilSignPreset.loadInto(trainer);
/// final name = trainer.predict(landmarks); // e.g. 'vanakkam'
/// final sign = TamilSignPreset.getSign(name!);
/// print(sign?.tamilScript); // வணக்கம்
/// ```
class TamilSignPreset {
  const TamilSignPreset._();

  /// All bundled Tamil signs (15 total).
  static const List<TamilSign> signs = [
    TamilSign(
      name: 'vanakkam',
      tamilScript: 'வணக்கம்',
      meaning: 'Hello / Greetings',
      emoji: '🙏',
      fingerPattern: {
        Finger.thumb: FingerState.extended,
        Finger.index: FingerState.extended,
        Finger.middle: FingerState.extended,
        Finger.ring: FingerState.extended,
        Finger.pinky: FingerState.extended,
      },
    ),
    TamilSign(
      name: 'aamam',
      tamilScript: 'ஆமாம்',
      meaning: 'Yes',
      emoji: '👍',
      fingerPattern: {
        Finger.thumb: FingerState.extended,
        Finger.index: FingerState.folded,
        Finger.middle: FingerState.folded,
        Finger.ring: FingerState.folded,
        Finger.pinky: FingerState.folded,
      },
    ),
    TamilSign(
      name: 'illai',
      tamilScript: 'இல்லை',
      meaning: 'No (wagging index)',
      emoji: '☝️',
      fingerPattern: {
        Finger.thumb: FingerState.folded,
        Finger.index: FingerState.extended,
        Finger.middle: FingerState.folded,
        Finger.ring: FingerState.folded,
        Finger.pinky: FingerState.folded,
      },
    ),
    TamilSign(
      name: 'nandri',
      tamilScript: 'நன்றி',
      meaning: 'Thank you (flat hand from chin)',
      emoji: '🤲',
      fingerPattern: {
        Finger.thumb: FingerState.folded,
        Finger.index: FingerState.extended,
        Finger.middle: FingerState.extended,
        Finger.ring: FingerState.extended,
        Finger.pinky: FingerState.extended,
      },
    ),
    TamilSign(
      name: 'sollu',
      tamilScript: 'சொல்லு',
      meaning: 'Speak / Say (pointing index)',
      emoji: '👆',
      fingerPattern: {
        Finger.thumb: FingerState.extended,
        Finger.index: FingerState.extended,
        Finger.middle: FingerState.folded,
        Finger.ring: FingerState.folded,
        Finger.pinky: FingerState.folded,
      },
    ),
    TamilSign(
      name: 'paar',
      tamilScript: 'பார்',
      meaning: 'Look / See (V toward eyes)',
      emoji: '✌️',
      fingerPattern: {
        Finger.thumb: FingerState.folded,
        Finger.index: FingerState.extended,
        Finger.middle: FingerState.extended,
        Finger.ring: FingerState.folded,
        Finger.pinky: FingerState.folded,
      },
    ),
    TamilSign(
      name: 'vaa',
      tamilScript: 'வா',
      meaning: 'Come (beckoning palm)',
      emoji: '👋',
      fingerPattern: {
        Finger.thumb: FingerState.extended,
        Finger.index: FingerState.extended,
        Finger.middle: FingerState.extended,
        Finger.ring: FingerState.extended,
        Finger.pinky: FingerState.folded,
      },
    ),
    TamilSign(
      name: 'po',
      tamilScript: 'போ',
      meaning: 'Go (pointing away)',
      emoji: '👉',
      fingerPattern: {
        Finger.thumb: FingerState.folded,
        Finger.index: FingerState.extended,
        Finger.middle: FingerState.folded,
        Finger.ring: FingerState.folded,
        Finger.pinky: FingerState.folded,
      },
    ),
    TamilSign(
      name: 'sari',
      tamilScript: 'சரி',
      meaning: 'OK / Alright',
      emoji: '👌',
      fingerPattern: {
        Finger.thumb: FingerState.folded,
        Finger.index: FingerState.folded,
        Finger.middle: FingerState.extended,
        Finger.ring: FingerState.extended,
        Finger.pinky: FingerState.extended,
      },
    ),
    TamilSign(
      name: 'kadavul',
      tamilScript: 'கடவுள்',
      meaning: 'God (namaste)',
      emoji: '🙏',
      fingerPattern: {
        Finger.thumb: FingerState.folded,
        Finger.index: FingerState.extended,
        Finger.middle: FingerState.extended,
        Finger.ring: FingerState.extended,
        Finger.pinky: FingerState.extended,
      },
    ),
    TamilSign(
      name: 'kaadhal',
      tamilScript: 'காதல்',
      meaning: 'Love (I-Love-You sign)',
      emoji: '🤟',
      fingerPattern: {
        Finger.thumb: FingerState.extended,
        Finger.index: FingerState.extended,
        Finger.middle: FingerState.folded,
        Finger.ring: FingerState.folded,
        Finger.pinky: FingerState.extended,
      },
    ),
    TamilSign(
      name: 'nalla',
      tamilScript: 'நல்ல',
      meaning: 'Good (thumbs up)',
      emoji: '👍',
      fingerPattern: {
        Finger.thumb: FingerState.extended,
        Finger.index: FingerState.folded,
        Finger.middle: FingerState.folded,
        Finger.ring: FingerState.folded,
        Finger.pinky: FingerState.folded,
      },
    ),
    TamilSign(
      name: 'ketta',
      tamilScript: 'கெட்ட',
      meaning: 'Bad (thumbs down)',
      emoji: '👎',
      fingerPattern: {
        Finger.thumb: FingerState.extended,
        Finger.index: FingerState.folded,
        Finger.middle: FingerState.folded,
        Finger.ring: FingerState.folded,
        Finger.pinky: FingerState.folded,
      },
    ),
    TamilSign(
      name: 'yaaru',
      tamilScript: 'யாரு',
      meaning: 'Who (open palms, shrug)',
      emoji: '🤷',
      fingerPattern: {
        Finger.thumb: FingerState.extended,
        Finger.index: FingerState.extended,
        Finger.middle: FingerState.extended,
        Finger.ring: FingerState.extended,
        Finger.pinky: FingerState.extended,
      },
    ),
    TamilSign(
      name: 'enna',
      tamilScript: 'என்ன',
      meaning: 'What (questioning index up)',
      emoji: '🤔',
      fingerPattern: {
        Finger.thumb: FingerState.folded,
        Finger.index: FingerState.extended,
        Finger.middle: FingerState.folded,
        Finger.ring: FingerState.folded,
        Finger.pinky: FingerState.folded,
      },
    ),
  ];

  /// How many synthetic samples to generate per sign. Must exceed
  /// [CustomGestureTrainer.minSamplesRequired] so each sign is predict-ready.
  static const int samplesPerSign = 6;

  /// Train [trainer] on every bundled sign.
  ///
  /// Each sign's [TamilSign.fingerPattern] is synthesized into several slightly
  /// varied [HandLandmarks] samples (via [FingerPatternSynthesizer]) and added
  /// under the sign's [TamilSign.name]. After loading, `trainer.predict(...)`
  /// returns a sign name.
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

  /// Look up a sign by its romanized [name], or null if not found.
  static TamilSign? getSign(String name) {
    for (final sign in signs) {
      if (sign.name == name) return sign;
    }
    return null;
  }
}
