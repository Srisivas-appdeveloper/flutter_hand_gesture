import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path_provider/path_provider.dart';

import '../models/hand_landmark.dart';

/// Allows users to train and recognize custom hand gestures.
///
/// Usage:
/// ```dart
/// final trainer = CustomGestureTrainer();
/// await trainer.load();
///
/// // Training phase
/// await trainer.addSample('my_gesture', landmarks);
/// await trainer.addSample('my_gesture', landmarks2);
/// await trainer.save();
///
/// // Recognition phase
/// final label = trainer.predict(landmarks);
/// ```
class CustomGestureTrainer {
  /// Stored training samples: label → list of feature vectors
  final Map<String, List<List<double>>> _samples = {};

  /// Minimum samples needed per gesture before prediction
  static const int minSamplesRequired = 5;

  /// Add a training sample for a custom gesture label
  Future<void> addSample(String label, HandLandmarks landmarks) async {
    _samples.putIfAbsent(label, () => []);
    _samples[label]!.add(landmarks.toFeatureVector());
  }

  /// Remove all samples for a label
  void clearLabel(String label) => _samples.remove(label);

  /// Remove all training data
  void clearAll() => _samples.clear();

  /// List of trained gesture labels
  List<String> get trainedLabels => _samples.keys.toList();

  /// Number of samples for a label
  int sampleCount(String label) => _samples[label]?.length ?? 0;

  /// Whether a label has enough samples to predict
  bool isReady(String label) =>
      sampleCount(label) >= minSamplesRequired;

  /// Distance at which confidence reaches 0.0. Also the default match cutoff.
  static const double maxMatchDistance = 0.5;

  /// Find the nearest trained sample (1-NN) to [query].
  /// Returns the best label and its distance, or null if nothing is ready.
  MapEntry<String, double>? _nearest(List<double> query) {
    String? bestLabel;
    double bestDist = double.infinity;

    for (final entry in _samples.entries) {
      if (!isReady(entry.key)) continue;
      for (final sample in entry.value) {
        final dist = _euclideanDistance(query, sample);
        if (dist < bestDist) {
          bestDist = dist;
          bestLabel = entry.key;
        }
      }
    }

    return bestLabel == null ? null : MapEntry(bestLabel, bestDist);
  }

  /// Predict the closest trained gesture using 1-NN (Euclidean distance).
  /// Returns null if no trained label is within [threshold].
  String? predict(HandLandmarks landmarks, {double threshold = maxMatchDistance}) {
    if (_samples.isEmpty) return null;
    final nearest = _nearest(landmarks.toFeatureVector());
    if (nearest == null) return null;
    return nearest.value < threshold ? nearest.key : null;
  }

  /// Predict with confidence score (0.0 - 1.0).
  /// Confidence scales linearly from 1.0 (exact match) to 0.0 at
  /// [maxMatchDistance].
  MapEntry<String, double>? predictWithConfidence(HandLandmarks landmarks) {
    if (_samples.isEmpty) return null;
    final nearest = _nearest(landmarks.toFeatureVector());
    if (nearest == null) return null;

    final confidence = (1.0 - (nearest.value / maxMatchDistance)).clamp(0.0, 1.0);
    return MapEntry(nearest.key, confidence);
  }

  /// Euclidean distance between two feature vectors
  double _euclideanDistance(List<double> a, List<double> b) {
    double sum = 0;
    for (int i = 0; i < a.length; i++) {
      final diff = a[i] - b[i];
      sum += diff * diff;
    }
    return sqrt(sum);
  }

  // ── Persistence ──────────────────────────────

  Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/hand_gesture_custom_samples.json');
  }

  /// Save training data to disk
  Future<void> save() async {
    final file = await _getFile();
    await file.writeAsString(jsonEncode(_samples));
  }

  /// Load training data from disk
  Future<void> load() async {
    try {
      final file = await _getFile();
      if (!await file.exists()) return;
      final raw = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      _samples.clear();
      raw.forEach((key, value) {
        _samples[key] = (value as List)
            .map((v) => (v as List).map((e) => (e as num).toDouble()).toList())
            .toList();
      });
    } catch (_) {
      // Ignore load errors (first launch)
    }
  }

  /// Delete saved training data
  Future<void> deleteSaved() async {
    final file = await _getFile();
    if (await file.exists()) await file.delete();
  }
}
