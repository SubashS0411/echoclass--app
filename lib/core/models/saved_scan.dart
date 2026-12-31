import '../constants/app_categories.dart';
import 'confidence_level.dart';
import 'object_part.dart';
import 'scanned_object.dart';

/// Text-only saved scan record stored at `users/{uid}/scans/{scanId}`.
///
/// Photos remain strictly on-device at [localPhotoPath] (Spark plan).
/// Mastery scores are intentionally excluded until Phase 5 (Quiz).
class SavedScan {
  const SavedScan({
    required this.id,
    required this.name,
    required this.category,
    required this.confidence,
    required this.localPhotoPath,
    required this.beginnerExplanation,
    required this.advancedExplanation,
    required this.alternatives,
    required this.parts,
    required this.uses,
    required this.safetyNotes,
    required this.analysisDurationMs,
    required this.scannedAt,
    this.subjectTag,
    this.keySpecLabel,
    this.keySpecValue,
  });

  final String id;
  final String name;
  final ScanCategory category;
  final String? subjectTag;
  final ConfidenceLevel confidence;
  final String localPhotoPath;
  final String beginnerExplanation;
  final String advancedExplanation;
  final String? keySpecLabel;
  final String? keySpecValue;
  final List<String> alternatives;
  final List<ObjectPart> parts;
  final List<String> uses;
  final List<String> safetyNotes;
  final int analysisDurationMs;
  final DateTime scannedAt;

  /// Converts a freshly analyzed [ScannedObject] into a savable [SavedScan].
  factory SavedScan.fromScannedObject({
    required String id,
    required ScannedObject object,
    DateTime? scannedAt,
  }) {
    final safePath = _sanitizeLocalPath(object.localPhotoPath);
    return SavedScan(
      id: id,
      name: object.name,
      category: ScanCategory.fromLabel(object.category),
      subjectTag: object.category,
      confidence: object.confidence,
      localPhotoPath: safePath,
      beginnerExplanation: object.beginnerExplanation,
      advancedExplanation: object.advancedExplanation,
      keySpecLabel: object.keySpecLabel,
      keySpecValue: object.keySpecValue,
      alternatives: object.alternatives,
      parts: object.parts,
      uses: object.uses,
      safetyNotes: object.safetyNotes,
      analysisDurationMs: object.analysisDurationMs.clamp(0, 600000),
      scannedAt: scannedAt ?? DateTime.now(),
    );
  }

  /// Rehydrates a [ScannedObject] so ResultScreen can display a saved scan
  /// offline with zero extra network calls.
  ScannedObject toScannedObject() {
    return ScannedObject(
      identified: true,
      name: name,
      confidence: confidence,
      category: subjectTag ?? category.label,
      keySpecLabel: keySpecLabel,
      keySpecValue: keySpecValue,
      alternatives: alternatives,
      beginnerExplanation: beginnerExplanation,
      advancedExplanation: advancedExplanation,
      parts: parts,
      uses: uses,
      safetyNotes: safetyNotes,
      localPhotoPath: localPhotoPath,
      analysisDurationMs: analysisDurationMs,
    );
  }

  /// Serializes strictly to fields permitted by `firestore.rules`.
  Map<String, Object?> toFirestoreMap({required Object scannedAtValue}) {
    final trimmedTag = subjectTag?.trim();
    final trimmedSpecLabel = keySpecLabel?.trim();
    final trimmedSpecValue = keySpecValue?.trim();
    return {
      'name': _clamp(name.trim(), 160),
      'category': category.label,
      if (trimmedTag != null && trimmedTag.isNotEmpty)
        'subjectTag': _clamp(trimmedTag, 60),
      'confidenceLevel': confidence.name,
      'localPhotoPath': _clamp(_sanitizeLocalPath(localPhotoPath), 512),
      'beginnerExplanation': _clamp(beginnerExplanation.trim(), 4000),
      'advancedExplanation': _clamp(advancedExplanation.trim(), 4000),
      if (trimmedSpecLabel != null && trimmedSpecLabel.isNotEmpty)
        'keySpecLabel': _clamp(trimmedSpecLabel, 120),
      if (trimmedSpecValue != null && trimmedSpecValue.isNotEmpty)
        'keySpecValue': _clamp(trimmedSpecValue, 240),
      'alternatives': alternatives
          .where((e) => e.trim().isNotEmpty)
          .take(10)
          .map((e) => _clamp(e.trim(), 120))
          .toList(growable: false),
      'parts': parts
          .where(
            (p) => p.name.trim().isNotEmpty && p.description.trim().isNotEmpty,
          )
          .take(12)
          .map(
            (p) => {
              'name': _clamp(p.name.trim(), 120),
              'description': _clamp(p.description.trim(), 500),
            },
          )
          .toList(growable: false),
      'uses': uses
          .where((e) => e.trim().isNotEmpty)
          .take(12)
          .map((e) => _clamp(e.trim(), 300))
          .toList(growable: false),
      'safetyNotes': safetyNotes
          .where((e) => e.trim().isNotEmpty)
          .take(12)
          .map((e) => _clamp(e.trim(), 400))
          .toList(growable: false),
      'analysisDurationMs': analysisDurationMs.clamp(0, 600000),
      'scannedAt': scannedAtValue,
    };
  }

  factory SavedScan.fromFirestoreMap({
    required String id,
    required Map<String, dynamic> data,
    required DateTime scannedAt,
  }) {
    final rawParts = (data['parts'] as List<Object?>?) ?? const [];
    final parts = <ObjectPart>[];
    for (final item in rawParts) {
      if (item is Map<Object?, Object?>) {
        final pName = item['name'];
        final pDesc = item['description'];
        if (pName is String && pDesc is String) {
          parts.add(ObjectPart(name: pName, description: pDesc));
        }
      }
    }

    ConfidenceLevel parsedConfidence;
    try {
      parsedConfidence = ConfidenceLevel.fromJson(data['confidenceLevel']);
    } on FormatException {
      parsedConfidence = ConfidenceLevel.medium;
    }

    return SavedScan(
      id: id,
      name: (data['name'] as String?)?.trim() ?? 'Saved object',
      category: ScanCategory.fromLabel(data['category'] as String?),
      subjectTag: data['subjectTag'] as String?,
      confidence: parsedConfidence,
      localPhotoPath: _sanitizeLocalPath(data['localPhotoPath'] as String? ?? ''),
      beginnerExplanation: (data['beginnerExplanation'] as String?) ?? '',
      advancedExplanation: (data['advancedExplanation'] as String?) ?? '',
      keySpecLabel: data['keySpecLabel'] as String?,
      keySpecValue: data['keySpecValue'] as String?,
      alternatives: _stringList(data['alternatives']),
      parts: List<ObjectPart>.unmodifiable(parts),
      uses: _stringList(data['uses']),
      safetyNotes: _stringList(data['safetyNotes']),
      analysisDurationMs: (data['analysisDurationMs'] as num?)?.toInt() ?? 0,
      scannedAt: scannedAt,
    );
  }

  static List<String> _stringList(Object? raw) {
    if (raw is! List<Object?>) return const [];
    return List<String>.unmodifiable(
      raw.whereType<String>().map((s) => s.trim()).where((s) => s.isNotEmpty),
    );
  }

  static String _sanitizeLocalPath(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        trimmed.startsWith('gs://')) {
      return '';
    }
    return trimmed;
  }

  static String _clamp(String value, int maxLen) =>
      value.length <= maxLen ? value : value.substring(0, maxLen);
}
