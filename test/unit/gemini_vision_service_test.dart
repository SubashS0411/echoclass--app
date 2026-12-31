import 'package:echoclass/core/models/confidence_level.dart';
import 'package:echoclass/features/analyzing/data/gemini_vision_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/vision_response_fixtures.dart';

void main() {
  group('GeminiVisionService.parseVisionResponseJson', () {
    test('parses valid high-confidence response with all fields', () {
      final result = GeminiVisionService.parseVisionResponseJson(
        rawText: VisionResponseFixtures.validHighConfidenceJson,
        localPhotoPath: '/data/scans/scan_1.jpg',
        analysisDurationMs: 1234,
      );

      expect(result.identified, isTrue);
      expect(result.name, '3-Phase Induction Motor');
      expect(result.confidence, ConfidenceLevel.high);
      expect(result.category, 'Electrical');
      expect(result.hasKeySpec, isTrue);
      expect(result.alternatives, hasLength(2));
      expect(result.parts, hasLength(2));
      expect(result.uses, hasLength(3));
      expect(result.safetyNotes, hasLength(2));
      expect(result.localPhotoPath, '/data/scans/scan_1.jpg');
      expect(result.analysisDurationMs, 1234);
    });

    test('parses unrecognised response cleanly', () {
      final result = GeminiVisionService.parseVisionResponseJson(
        rawText: VisionResponseFixtures.unrecognisedJson,
        localPhotoPath: '/data/scans/scan_2.jpg',
        analysisDurationMs: 900,
      );

      expect(result.identified, isFalse);
      expect(result.confidence, ConfidenceLevel.low);
      expect(result.alternatives, contains('Bench Power Supply'));
    });

    test('parses low-confidence response cleanly', () {
      final result = GeminiVisionService.parseVisionResponseJson(
        rawText: VisionResponseFixtures.lowConfidenceJson,
        localPhotoPath: '/data/scans/scan_3.jpg',
        analysisDurationMs: 1100,
      );

      expect(result.identified, isTrue);
      expect(result.confidence, ConfidenceLevel.low);
    });

    test('throws FormatException on malformed JSON or percentage confidence', () {
      expect(
        () => GeminiVisionService.parseVisionResponseJson(
          rawText: 'not json',
          localPhotoPath: '/tmp/a.jpg',
          analysisDurationMs: 100,
        ),
        throwsFormatException,
      );

      expect(
        () => GeminiVisionService.parseVisionResponseJson(
          rawText: '["array"]',
          localPhotoPath: '/tmp/a.jpg',
          analysisDurationMs: 100,
        ),
        throwsFormatException,
      );

      expect(
        () => GeminiVisionService.parseVisionResponseJson(
          rawText: '''
          {
            "identified": true,
            "name": "Motor",
            "confidence": "96%",
            "alternatives": [],
            "beginnerExplanation": "b",
            "advancedExplanation": "a",
            "parts": [],
            "uses": [],
            "safetyNotes": []
          }
          ''',
          localPhotoPath: '/tmp/a.jpg',
          analysisDurationMs: 100,
        ),
        throwsFormatException,
      );
    });

    test('throws FormatException when identified object has empty name', () {
      expect(
        () => GeminiVisionService.parseVisionResponseJson(
          rawText: '''
          {
            "identified": true,
            "name": "   ",
            "confidence": "medium",
            "alternatives": [],
            "beginnerExplanation": "b",
            "advancedExplanation": "a",
            "parts": [],
            "uses": [],
            "safetyNotes": []
          }
          ''',
          localPhotoPath: '/tmp/a.jpg',
          analysisDurationMs: 100,
        ),
        throwsFormatException,
      );
    });
  });
}
