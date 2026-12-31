import 'dart:convert';
import 'dart:developer' as developer;

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

import '../../../core/constants/ai_models.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/models/scanned_object.dart';
import '../prompts/vision_analysis_prompt.dart';

/// Contract for vision analysis so unit tests can mock cleanly inside `test/`.
abstract interface class VisionAnalysisService {
  Future<ScannedObject> analyzeImage({
    required Uint8List jpegBytes,
    required String localPhotoPath,
    String? hintName,
  });
}

/// Real Firebase AI Logic implementation calling `AiModels.geminiModel`
/// (`gemini-4-hydrogen`) with low thinking level and structured JSON output.
class GeminiVisionService implements VisionAnalysisService {
  GeminiVisionService(this._firebaseAI);

  final FirebaseAI _firebaseAI;

  @override
  Future<ScannedObject> analyzeImage({
    required Uint8List jpegBytes,
    required String localPhotoPath,
    String? hintName,
  }) async {
    final model = _firebaseAI.generativeModel(
      model: AiModels.geminiModel,
      systemInstruction:
          Content.system(VisionAnalysisPrompt.systemInstruction),
      generationConfig: AiModels.baseGenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: VisionAnalysisPrompt.responseSchema,
      ),
    );

    final content = Content.multi([
      InlineDataPart('image/jpeg', jpegBytes),
      TextPart(VisionAnalysisPrompt.buildUserPrompt(hintName: hintName)),
    ]);

    final stopwatch = Stopwatch()..start();
    if (kDebugMode) {
      debugPrint(
        '[EchoClass.AI] START model=${AiModels.geminiModel} '
        'bytes=${jpegBytes.length} timeout=${AiModels.visionTimeout.inSeconds}s '
        'hint=${hintName != null}',
      );
    }
    try {
      final response = await model
          .generateContent([content])
          .timeout(AiModels.visionTimeout);
      stopwatch.stop();

      final elapsedMs = stopwatch.elapsedMilliseconds;
      if (kDebugMode) {
        debugPrint(
          '[EchoClass.AI] OK elapsed=${elapsedMs}ms '
          'model=${AiModels.geminiModel} bytes=${jpegBytes.length} '
          'textLen=${response.text?.length ?? 0}',
        );
      }
      developer.log(
        'Gemini vision analysis completed in ${elapsedMs}ms '
        '(model=${AiModels.geminiModel}, bytes=${jpegBytes.length}, '
        'hint=${hintName != null})',
        name: 'EchoClass.AI',
      );

      final rawText = response.text;
      if (rawText == null || rawText.trim().isEmpty) {
        final blockReason = response.promptFeedback?.blockReason;
        throw AppException(
          kind: AppFailureKind.invalidResponse,
          title: 'Could not read AI response',
          message: blockReason != null
              ? 'The AI declined to analyze this photo. Please try a clearer educational object.'
              : 'The AI returned an empty response. Your photo is still saved — tap Retry.',
          technicalDetails: blockReason?.name,
        );
      }

      return parseVisionResponseJson(
        rawText: rawText,
        localPhotoPath: localPhotoPath,
        analysisDurationMs: elapsedMs,
      );
    } catch (error) {
      stopwatch.stop();
      if (kDebugMode) {
        debugPrint(
          '[EchoClass.AI] ERROR elapsed=${stopwatch.elapsedMilliseconds}ms '
          'type=${error.runtimeType} error=$error',
        );
      }
      developer.log(
        'Gemini vision analysis failed after ${stopwatch.elapsedMilliseconds}ms '
        '(model=${AiModels.geminiModel}): $error',
        name: 'EchoClass.AI',
      );
      rethrow;
    }
  }

  /// Parses raw JSON returned by Gemini into a validated [ScannedObject].
  static ScannedObject parseVisionResponseJson({
    required String rawText,
    required String localPhotoPath,
    required int analysisDurationMs,
  }) {
    final decoded = jsonDecode(rawText.trim());
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected top-level JSON object.');
    }
    return ScannedObject.fromVisionJson(
      decoded,
      localPhotoPath: localPhotoPath,
      analysisDurationMs: analysisDurationMs,
    );
  }
}
