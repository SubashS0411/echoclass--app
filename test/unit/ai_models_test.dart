import 'package:echoclass/core/constants/ai_models.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AiModels', () {
    test('targets gemini-4-hydrogen with low thinking level', () {
      expect(AiModels.geminiModel, 'gemini-4-hydrogen');
      expect(AiModels.defaultThinkingLevel, ThinkingLevel.low);
    });

    test('defines positive timeouts for all AI operations', () {
      expect(AiModels.visionTimeout.inSeconds, greaterThan(0));
      expect(AiModels.chatTimeout.inSeconds, greaterThan(0));
      expect(AiModels.quizTimeout.inSeconds, greaterThan(0));
    });

    test('baseGenerationConfig encodes low thinking level', () {
      final config = AiModels.baseGenerationConfig(
        responseMimeType: 'application/json',
      );
      expect(config.responseMimeType, 'application/json');
      expect(config.thinkingConfig?.thinkingLevel, ThinkingLevel.low);
    });
  });
}
