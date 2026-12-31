/// Qualitative confidence level returned by AI identification.
///
/// EchoClass displays confidence strictly as High, Medium, or Low (never `%`).
enum ConfidenceLevel {
  high('High'),
  medium('Medium'),
  low('Low');

  const ConfidenceLevel(this.label);

  final String label;

  /// Parses a strict JSON string (`"high"`, `"medium"`, or `"low"`).
  ///
  /// Throws [FormatException] when the value is missing or unsupported.
  static ConfidenceLevel fromJson(Object? raw) {
    if (raw is! String) {
      throw FormatException('Expected string confidence level, got $raw.');
    }
    return switch (raw.trim().toLowerCase()) {
      'high' => ConfidenceLevel.high,
      'medium' => ConfidenceLevel.medium,
      'low' => ConfidenceLevel.low,
      _ => throw FormatException('Unsupported confidence level: "$raw".'),
    };
  }
}
