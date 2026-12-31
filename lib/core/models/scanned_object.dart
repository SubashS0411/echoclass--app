import 'confidence_level.dart';
import 'object_part.dart';

/// Structured vision-analysis result returned by Gemini and paired with the
/// compressed local photo on the user's device.
class ScannedObject {
  const ScannedObject({
    required this.identified,
    required this.name,
    required this.confidence,
    required this.alternatives,
    required this.beginnerExplanation,
    required this.advancedExplanation,
    required this.parts,
    required this.uses,
    required this.safetyNotes,
    required this.localPhotoPath,
    required this.analysisDurationMs,
    this.category,
    this.keySpecLabel,
    this.keySpecValue,
  });

  final bool identified;
  final String name;
  final ConfidenceLevel confidence;
  final String? category;
  final String? keySpecLabel;
  final String? keySpecValue;
  final List<String> alternatives;
  final String beginnerExplanation;
  final String advancedExplanation;
  final List<ObjectPart> parts;
  final List<String> uses;
  final List<String> safetyNotes;
  final String localPhotoPath;
  final int analysisDurationMs;

  bool get hasKeySpec =>
      keySpecLabel != null &&
      keySpecLabel!.trim().isNotEmpty &&
      keySpecValue != null &&
      keySpecValue!.trim().isNotEmpty;

  /// Strictly parses Gemini structured JSON output.
  ///
  /// Throws [FormatException] when required fields are missing or malformed.
  factory ScannedObject.fromVisionJson(
    Map<String, dynamic> json, {
    required String localPhotoPath,
    required int analysisDurationMs,
  }) {
    final identified = json['identified'];
    if (identified is! bool) {
      throw const FormatException('Missing boolean field "identified".');
    }

    final confidence = ConfidenceLevel.fromJson(json['confidence']);
    final name = _readString(json['name'], 'name', allowEmpty: !identified);
    final beginner = _readString(
      json['beginnerExplanation'],
      'beginnerExplanation',
      allowEmpty: !identified,
    );
    final advanced = _readString(
      json['advancedExplanation'],
      'advancedExplanation',
      allowEmpty: !identified,
    );

    final alternatives = _readStringList(json['alternatives'], 'alternatives');
    final uses = _readStringList(json['uses'], 'uses');
    final safetyNotes = _readStringList(json['safetyNotes'], 'safetyNotes');

    final rawParts = json['parts'];
    if (rawParts is! List<Object?>) {
      throw const FormatException('Expected list field "parts".');
    }
    final parts = rawParts
        .map(ObjectPart.fromJson)
        .toList(growable: false);

    return ScannedObject(
      identified: identified,
      name: name,
      confidence: confidence,
      category: _readOptionalString(json['category']),
      keySpecLabel: _readOptionalString(json['keySpecLabel']),
      keySpecValue: _readOptionalString(json['keySpecValue']),
      alternatives: alternatives,
      beginnerExplanation: beginner,
      advancedExplanation: advanced,
      parts: parts,
      uses: uses,
      safetyNotes: safetyNotes,
      localPhotoPath: localPhotoPath,
      analysisDurationMs: analysisDurationMs,
    );
  }

  static String _readString(
    Object? raw,
    String field, {
    required bool allowEmpty,
  }) {
    if (raw is! String) {
      throw FormatException('Expected string field "$field".');
    }
    final trimmed = raw.trim();
    if (!allowEmpty && trimmed.isEmpty) {
      throw FormatException('Field "$field" must not be empty.');
    }
    return trimmed;
  }

  static String? _readOptionalString(Object? raw) {
    if (raw == null) return null;
    if (raw is! String) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static List<String> _readStringList(Object? raw, String field) {
    if (raw is! List<Object?>) {
      throw FormatException('Expected list field "$field".');
    }
    final result = <String>[];
    for (final item in raw) {
      if (item is! String) {
        throw FormatException('Expected string item in "$field".');
      }
      final trimmed = item.trim();
      if (trimmed.isNotEmpty) {
        result.add(trimmed);
      }
    }
    return List<String>.unmodifiable(result);
  }
}
