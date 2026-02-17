import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../services/camera_service.dart';
import '../services/face_detector_service.dart';
import '../services/liveness_service.dart';


import '../services/face_embedding_service.dart';
import '../services/face_match_service.dart';
import '../services/firebase_service.dart';
import '../services/image_convert_service.dart';

class CameraVerifyScreen extends StatefulWidget {
  const CameraVerifyScreen({super.key});

  @override
  State<CameraVerifyScreen> createState() => _CameraVerifyScreenState();
}

class _CameraVerifyScreenState extends State<CameraVerifyScreen> {

  final cameraService = CameraService();
  final faceService = FaceDetectorService();
  final liveness = LivenessService();
  final embeddingService = FaceEmbeddingService();

  bool ready = false;
  bool processing = false;
  bool recognizing = false;

  String instruction = "Align your face";

  @override
  void initState() {
    super.initState();
    initAll();
  }

  Future initAll() async {
    await embeddingService.init();
    await cameraService.initialize();
    await cameraService.startStream(processFrame);
    setState(() => ready = true);
  }

  Future processFrame(CameraImage image) async {
    if (processing || recognizing) return;
    processing = true;

    final inputImage = _convertToInputImage(image);
    final faces = await faceService.detect(inputImage);

    if (faces.isEmpty) {
      setState(() => instruction = "Align your face");
      processing = false;
      return;
    }

    final face = faces.first;

    bool verified = liveness.process(face);
    setState(() => instruction = liveness.instruction);

    /// AFTER LIVENESS SUCCESS → RECOGNIZE
    if (verified) {
      recognizing = true;
      await recognizePerson(image, face);
    }

    processing = false;
  }

  Future recognizePerson(CameraImage image, Face face) async {

    await cameraService.stop();

    setState(() => instruction = "Recognizing...");

    try {
      final converted = ImageConvertService.convert(image);

      final embedding =
          await embeddingService.generateEmbedding(converted, face);

      final employees = await FirebaseService().getEmployees();

      for (var emp in employees) {

        if (FaceMatchService.isMatch(embedding, emp["embedding"])) {

          await FirebaseService().markAttendance(emp["id"], emp["name"]);

          if (!mounted) return;
          Navigator.pop(context);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Welcome ${emp["name"]} 👋 Attendance marked")),
          );

          return;
        }
      }

      if (!mounted) return;
      setState(() => instruction = "Unknown person ❌");

      await Future.delayed(const Duration(seconds: 2));
      Navigator.pop(context);

    } catch (e) {
      if (!mounted) return;
      setState(() => instruction = "Error recognizing face");
    }
  }

  InputImage _convertToInputImage(CameraImage image) {
    final camera = cameraService.controller!.description;

    final rotation =
        InputImageRotationValue.fromRawValue(camera.sensorOrientation) ??
            InputImageRotation.rotation0deg;

    final format =
        InputImageFormatValue.fromRawValue(image.format.raw) ??
            InputImageFormat.nv21;

    return InputImage.fromBytes(
      bytes: image.planes[0].bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  @override
  void dispose() {
    cameraService.stop();
    faceService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!ready || cameraService.controller == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          CameraPreview(cameraService.controller!),

          /// FACE GUIDE
          Center(
            child: Container(
              width: 260,
              height: 340,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(200),
                border: Border.all(color: Colors.green, width: 3),
              ),
            ),
          ),

          /// INSTRUCTION TEXT
          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                instruction,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
