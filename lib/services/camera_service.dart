import 'package:camera/camera.dart';

class CameraService {
  static final CameraService _instance = CameraService._internal();
  factory CameraService() => _instance;
  CameraService._internal();

  CameraController? controller;
  List<CameraDescription>? cameras;

  Future initialize() async {
    cameras = await availableCameras();

    final frontCamera = cameras!.firstWhere(
      (cam) => cam.lensDirection == CameraLensDirection.front,
    );

    controller = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    await controller!.initialize();
  }

  Future startStream(Function(CameraImage) onFrame) async {
    await controller?.startImageStream((image) {
      onFrame(image);
    });
  }

  Future stop() async {
    await controller?.stopImageStream();
    await controller?.dispose();
    controller = null;
  }
}
