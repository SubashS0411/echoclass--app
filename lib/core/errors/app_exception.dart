/// Typed failure categories across camera, connectivity, and AI analysis.
enum AppFailureKind {
  cameraDenied,
  cameraPermanentlyDenied,
  cameraUnavailable,
  galleryFailed,
  offline,
  timeout,
  cancelled,
  rateLimited,
  invalidResponse,
  unrecognisedObject,
  lowConfidence,
  serviceNotEnabled,
  appCheckFailed,
  authCancelled,
  authNotConfigured,
  authFailed,
  storageFailed,
  unknown,
}

/// User-facing typed exception carrying an actionable message and optional
/// alternative identifications returned by Gemini.
class AppException implements Exception {
  const AppException({
    required this.kind,
    required this.title,
    required this.message,
    this.technicalDetails,
    this.alternatives = const [],
  });

  final AppFailureKind kind;
  final String title;
  final String message;
  final String? technicalDetails;
  final List<String> alternatives;

  bool get canRetrySamePhoto => switch (kind) {
        AppFailureKind.offline ||
        AppFailureKind.timeout ||
        AppFailureKind.rateLimited ||
        AppFailureKind.invalidResponse ||
        AppFailureKind.serviceNotEnabled ||
        AppFailureKind.appCheckFailed ||
        AppFailureKind.unknown =>
          true,
        _ => false,
      };

  @override
  String toString() =>
      'AppException($kind): $title — $message'
      '${technicalDetails == null ? '' : ' [$technicalDetails]'}';
}
