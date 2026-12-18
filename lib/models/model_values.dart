void requirePositive(int? value, String field) {
  if (value != null && value <= 0) {
    throw ArgumentError.value(value, field, 'Must be positive');
  }
}

bool readFlag(Object? value) => switch (value) {
  0 => false,
  1 => true,
  _ => throw FormatException('Expected a SQLite flag (0 or 1)', value),
};

/// All database timestamps count microseconds since the Unix epoch.
DateTime readTimestamp(Object? value) =>
    DateTime.fromMicrosecondsSinceEpoch(value as int, isUtc: true);
