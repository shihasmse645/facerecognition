import 'dart:typed_data';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceEmbeddingService {
  late Interpreter interpreter;

  Future init() async {
    interpreter = await Interpreter.fromAsset('models/mobilefacenet.tflite');
  }

  Future<List<double>> generateEmbedding(img.Image image, Face face) async {

    /// Crop face safely inside image bounds
    final rect = face.boundingBox;

    final cropped = img.copyCrop(
      image,
      x: rect.left.clamp(0, image.width - 1).toInt(),
      y: rect.top.clamp(0, image.height - 1).toInt(),
      width: rect.width.clamp(1, image.width).toInt(),
      height: rect.height.clamp(1, image.height).toInt(),
    );

    /// Resize to model input size
    final resized = img.copyResize(cropped, width: 112, height: 112);

    /// Convert to Float32 input tensor
    final input = _imageToByteListFloat32(resized);

    /// Output embedding
    final output = List.generate(1, (_) => List.filled(128, 0.0));

    interpreter.run(input, output);

    return List<double>.from(output[0]);
  }

  /// Convert image → normalized float tensor
  Float32List _imageToByteListFloat32(img.Image image) {
    final Float32List buffer = Float32List(1 * 112 * 112 * 3);

    int index = 0;

    for (int y = 0; y < 112; y++) {
      for (int x = 0; x < 112; x++) {

        final pixel = image.getPixel(x, y);

        // image package v4 pixel channels
        final r = pixel.r.toDouble();
        final g = pixel.g.toDouble();
        final b = pixel.b.toDouble();

        // normalize [-1, 1]
        buffer[index++] = (r - 128) / 128;
        buffer[index++] = (g - 128) / 128;
        buffer[index++] = (b - 128) / 128;
      }
    }

    return buffer;
  }
}
