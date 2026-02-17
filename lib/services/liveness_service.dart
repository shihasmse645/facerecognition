import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

enum LivenessStep {
  noFace,
  alignFace,
  blink,
  turnHead,
  verified
}

class LivenessService {
  LivenessStep step = LivenessStep.noFace;

  bool eyesClosed = false;
  bool headTurned = false;

  String get instruction {
    switch (step) {
      case LivenessStep.noFace:
        return "Align your face";
      case LivenessStep.alignFace:
        return "Hold steady";
      case LivenessStep.blink:
        return "Blink your eyes";
      case LivenessStep.turnHead:
        return "Turn your head left or right";
      case LivenessStep.verified:
        return "Verified";
    }
  }

  bool process(Face face) {
    if (step == LivenessStep.noFace) {
      step = LivenessStep.alignFace;
      return false;
    }

    /// STEP 1 — Blink detection
    if (step == LivenessStep.alignFace || step == LivenessStep.blink) {
      step = LivenessStep.blink;

      final left = face.leftEyeOpenProbability ?? 1;
      final right = face.rightEyeOpenProbability ?? 1;

      if (left < 0.25 && right < 0.25) {
        eyesClosed = true;
      }

      if (eyesClosed && left > 0.8 && right > 0.8) {
        step = LivenessStep.turnHead;
      }

      return false;
    }

    /// STEP 2 — Head turn detection
    if (step == LivenessStep.turnHead) {
      final angle = face.headEulerAngleY ?? 0;

      if (angle > 15 || angle < -15) {
        headTurned = true;
        step = LivenessStep.verified;
        return true;
      }
    }

    return step == LivenessStep.verified;
  }
}
