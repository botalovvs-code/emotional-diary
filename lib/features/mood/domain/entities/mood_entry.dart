import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:meta/meta.dart';

/// A single emotional check-in.
///
/// [id] is `null` until the entry has been persisted by a repository.
/// [intensity] is an integer from [minIntensity] to [maxIntensity] inclusive.
/// [timestamp] is the instant of the check-in; both UTC and local values are
/// accepted and keep their time zone flag when stored by the drift repository.
@immutable
class MoodEntry {
  MoodEntry({
    this.id,
    required this.emotion,
    required int intensity,
    this.note = '',
    required this.timestamp,
  }) : intensity = _validateIntensity(intensity);

  /// Lowest allowed value of [intensity].
  static const int minIntensity = 1;

  /// Highest allowed value of [intensity].
  static const int maxIntensity = 10;

  /// Database identifier; `null` for an entry that has not been saved yet.
  final int? id;

  /// The emotion recorded by the user.
  final Emotion emotion;

  /// Strength of the emotion, from 1 (barely noticeable) to 10 (overwhelming).
  final int intensity;

  /// Optional free-form text. Empty by default.
  final String note;

  /// When the emotion was experienced.
  final DateTime timestamp;

  /// Returns a copy of this entry with the provided fields replaced.
  ///
  /// Passing `null` for [id] keeps the current id; use the repository to
  /// persist a new entry instead of manually clearing the identifier.
  MoodEntry copyWith({
    int? id,
    Emotion? emotion,
    int? intensity,
    String? note,
    DateTime? timestamp,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      emotion: emotion ?? this.emotion,
      intensity: intensity ?? this.intensity,
      note: note ?? this.note,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  static int _validateIntensity(int value) {
    if (value < minIntensity || value > maxIntensity) {
      throw RangeError.range(
        value,
        minIntensity,
        maxIntensity,
        'intensity',
        'Intensity must be between $minIntensity and $maxIntensity.',
      );
    }
    return value;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is MoodEntry &&
        other.id == id &&
        other.emotion == emotion &&
        other.intensity == intensity &&
        other.note == note &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode => Object.hash(id, emotion, intensity, note, timestamp);

  @override
  String toString() {
    return 'MoodEntry(id: $id, emotion: ${emotion.name}, '
        'intensity: $intensity, note: $note, '
        'timestamp: ${timestamp.toIso8601String()})';
  }
}
