import 'package:firebase_ai/firebase_ai.dart';

/// Prompt instructions and strict structured JSON schema for vision analysis.
///
/// Kept completely separate from UI widgets and service invocation code.
abstract final class VisionAnalysisPrompt {
  static const String systemInstruction = '''
You are EchoClass, a calm, technically accurate engineering and science lab tutor for students.
Analyze the provided photograph of a real-world object, machine, circuit, tool, plant, or lab apparatus.
Return ONLY valid JSON matching the requested schema.

Rules:
- Be honest about uncertainty. Never invent nameplate ratings, voltages, serial numbers, or model numbers unless clearly legible in the photo.
- If the image is blurry, dark, obstructed, blank, too far away, or does not clearly show an identifiable educational object, set "identified": false and "confidence": "low".
- Use "confidence": "high" only when the object is clearly visible and unambiguous.
- Use "confidence": "medium" when the general object type is clear but exact subtype or details are partially uncertain.
- Use "confidence": "low" when identification is doubtful.
- Keep "alternatives" to 0-3 plausible alternative names (empty array if none).
- Keep explanations concise, clear, and accurate for students:
  - "beginnerExplanation": 2-3 simple plain-language sentences.
  - "advancedExplanation": 2-3 technical sentences with accurate principles/formulas when genuinely applicable.
- List up to 4 main visible or core internal "parts", each with a short name and 1-sentence description.
- List 2-4 concise practical "uses".
- List 1-3 concrete "safetyNotes" for lab/real-world handling; always remind students to follow proper isolation, supervision, or PPE where relevant.
- Never include percentage values in the confidence field.
''';

  static String buildUserPrompt({String? hintName}) {
    final trimmedHint = hintName?.trim();
    if (trimmedHint != null && trimmedHint.isNotEmpty) {
      return 'The student indicated this object might be "$trimmedHint". '
          'Re-inspect the photo carefully. If it matches "$trimmedHint", identify and explain it accurately. '
          'If the photo clearly does not show "$trimmedHint" or is unreadable, set identified to false and confidence to "low".';
    }
    return 'Identify the main object inside this photo and explain how it works, its key parts, practical uses, and safety considerations.';
  }

  /// Strict OpenAPI-subset JSON Schema enforced by Gemini Developer API.
  ///
  /// All properties are required unless listed in `optionalProperties`.
  static final Schema responseSchema = Schema.object(
    properties: {
      'identified': Schema.boolean(
        description:
            'True only if a real educational object or equipment item can be meaningfully identified.',
      ),
      'name': Schema.string(
        description:
            'Concise canonical name of the identified object (empty string if not identified).',
      ),
      'confidence': Schema.enumString(
        enumValues: const ['high', 'medium', 'low'],
        description: 'Qualitative identification confidence only.',
      ),
      'category': Schema.string(
        description:
            'Short subject label such as Electrical, Machines, Electronics, Tools, Optics, Plants, or Science.',
      ),
      'keySpecLabel': Schema.string(
        description:
            'Optional concise key metric label (e.g. "Operating principle" or "Typical supply"). Do not guess ratings not visible.',
      ),
      'keySpecValue': Schema.string(
        description: 'Optional concise value paired with keySpecLabel.',
      ),
      'alternatives': Schema.array(
        description:
            'Up to 3 plausible alternative object names for "Not this?" selection.',
        items: Schema.string(),
      ),
      'beginnerExplanation': Schema.string(
        description: 'Clear 2-3 sentence explanation for a beginner student.',
      ),
      'advancedExplanation': Schema.string(
        description:
            'Technical 2-3 sentence explanation for an advanced student.',
      ),
      'parts': Schema.array(
        description: 'Up to 4 key parts of the object.',
        items: Schema.object(
          properties: {
            'name': Schema.string(description: 'Short part name.'),
            'description': Schema.string(
              description: 'Concise 1-sentence role of the part.',
            ),
          },
        ),
      ),
      'uses': Schema.array(
        description: '2-4 concise practical uses.',
        items: Schema.string(),
      ),
      'safetyNotes': Schema.array(
        description: '1-3 concise safety considerations or precautions.',
        items: Schema.string(),
      ),
    },
    optionalProperties: const [
      'category',
      'keySpecLabel',
      'keySpecValue',
    ],
  );
}
