/// The eight emotions supported by the diary.
///
/// The declaration order is part of the domain contract: it is used as the
/// deterministic tie-breaker for the dominant emotion in weekly statistics.
/// Never rename or reorder existing values without a database migration,
/// because drift stores the enum by its [name].
enum Emotion { happy, sad, angry, anxious, calm, excited, tired, neutral }
