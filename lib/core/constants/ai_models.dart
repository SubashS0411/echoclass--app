import 'package:firebase_ai/firebase_ai.dart';

/// Single source of truth for all Gemini / Firebase AI Logic configuration.
///
/// Do not duplicate model IDs or thinking-level defaults anywhere else.
abstract final class AiModels {
  static const String geminiModel = 'gemini-4-hydrogen';

  static const ThinkingLevel defaultThinkingLevel = ThinkingLevel.low;

  static const Duration visionTimeout = Duration(seconds: 30);
  static const Duration chatTimeout = Duration(seconds: 30);
  static const Duration quizTimeout = Duration(seconds: 30);

  /// Builds a baseline [GenerationConfig] using the required low thinking level.
  static GenerationConfig baseGenerationConfig({
    String? responseMimeType,
    Schema? responseSchema,
  }) {
    return GenerationConfig(
      responseMimeType: responseMimeType,
      responseSchema: responseSchema,
      thinkingConfig: ThinkingConfig.withThinkingLevel(defaultThinkingLevel),
    );
  }
}
