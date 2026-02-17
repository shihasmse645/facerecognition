import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;

class ImageConvertService {

  static img.Image convert(CameraImage image) {

    final int width = image.width;
    final int height = image.height;

    final img.Image imgImage = img.Image(width: width, height: height);

    final planeY = image.planes[0];
    final planeU = image.planes[1];
    final planeV = image.planes[2];

    final int uvRowStride = planeU.bytesPerRow;
    final int uvPixelStride = planeU.bytesPerPixel!;

    for (int y = 0; y < height; y++) {

      for (int x = 0; x < width; x++) {

        final int uvIndex =
            uvPixelStride * (x ~/ 2) + uvRowStride * (y ~/ 2);

        final yp = planeY.bytes[y * planeY.bytesPerRow + x];
        final up = planeU.bytes[uvIndex];
        final vp = planeV.bytes[uvIndex];

        // YUV420 → RGB conversion
        int r = (yp + 1.402 * (vp - 128)).round();
        int g = (yp - 0.344136 * (up - 128) - 0.714136 * (vp - 128)).round();
        int b = (yp + 1.772 * (up - 128)).round();

        // clamp
        r = r.clamp(0, 255);
        g = g.clamp(0, 255);
        b = b.clamp(0, 255);

        imgImage.setPixelRgb(x, y, r, g, b);
      }
    }

    return imgImage;
  }
}
