import 'package:echoclass/core/models/confidence_level.dart';
import 'package:echoclass/core/models/object_part.dart';
import 'package:echoclass/core/models/scanned_object.dart';

/// Test-only fixtures for vision analysis tests (never imported by `lib/`).
abstract final class VisionResponseFixtures {
  static const String validHighConfidenceJson = '''
{
  "identified": true,
  "name": "3-Phase Induction Motor",
  "confidence": "high",
  "category": "Electrical",
  "keySpecLabel": "Operating principle",
  "keySpecValue": "Electromagnetic induction",
  "alternatives": ["Single-Phase Induction Motor", "Synchronous Motor"],
  "beginnerExplanation": "Alternating current flows into the outer coils to make a spinning magnetic field that turns the inner rotor without brushes.",
  "advancedExplanation": "Balanced 120-degree phase-shifted stator currents induce a rotating MMF (Ns = 120f/P), producing torque through rotor slip.",
  "parts": [
    {
      "name": "Stator Windings",
      "description": "Copper coils in laminated steel slots that create the rotating magnetic field."
    },
    {
      "name": "Squirrel-Cage Rotor",
      "description": "Shorted conductive bars that carry induced current and develop torque."
    }
  ],
  "uses": [
    "Industrial centrifugal pumps",
    "HVAC air blowers and fans",
    "Conveyor belt drives"
  ],
  "safetyNotes": [
    "Isolate and lock out power before inspecting the terminal box.",
    "Verify frame earthing prior to energizing."
  ]
}
''';

  static const String unrecognisedJson = '''
{
  "identified": false,
  "name": "",
  "confidence": "low",
  "alternatives": ["Bench Power Supply", "Multimeter"],
  "beginnerExplanation": "",
  "advancedExplanation": "",
  "parts": [],
  "uses": [],
  "safetyNotes": []
}
''';

  static const String lowConfidenceJson = '''
{
  "identified": true,
  "name": "DC Gear Motor",
  "confidence": "low",
  "category": "Machines",
  "alternatives": ["Servo Motor"],
  "beginnerExplanation": "A small motor paired with a gearbox to trade speed for higher turning force.",
  "advancedExplanation": "Brush-commutated armature drives a reduction gear train increasing output torque by gear ratio.",
  "parts": [
    {
      "name": "Gearbox",
      "description": "Reduces shaft RPM while multiplying torque."
    }
  ],
  "uses": ["Small robotics wheels"],
  "safetyNotes": ["Disconnect battery power before adjusting gears."]
}
''';

  static ScannedObject sampleHighObject({
    String localPhotoPath = '/tmp/test_scan.jpg',
    int analysisDurationMs = 1450,
  }) {
    return ScannedObject(
      identified: true,
      name: '3-Phase Induction Motor',
      confidence: ConfidenceLevel.high,
      category: 'Electrical',
      keySpecLabel: 'Operating principle',
      keySpecValue: 'Electromagnetic induction',
      alternatives: const ['Single-Phase Induction Motor', 'Synchronous Motor'],
      beginnerExplanation:
          'Alternating current flows into the outer coils to make a spinning magnetic field that turns the inner rotor without brushes.',
      advancedExplanation:
          'Balanced 120-degree phase-shifted stator currents induce a rotating MMF (Ns = 120f/P), producing torque through rotor slip.',
      parts: const [
        ObjectPart(
          name: 'Stator Windings',
          description:
              'Copper coils in laminated steel slots that create the rotating magnetic field.',
        ),
        ObjectPart(
          name: 'Squirrel-Cage Rotor',
          description:
              'Shorted conductive bars that carry induced current and develop torque.',
        ),
      ],
      uses: const [
        'Industrial centrifugal pumps',
        'HVAC air blowers and fans',
      ],
      safetyNotes: const [
        'Isolate and lock out power before inspecting the terminal box.',
      ],
      localPhotoPath: localPhotoPath,
      analysisDurationMs: analysisDurationMs,
    );
  }
}
