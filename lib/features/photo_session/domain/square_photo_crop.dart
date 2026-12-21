import 'package:image/image.dart' as img;

/// The camera guide and the printed photo both use the centered square.
abstract final class SquarePhotoCrop {
  static img.Image fromImage(img.Image image) {
    final oriented = img.bakeOrientation(image);
    final size = oriented.width < oriented.height
        ? oriented.width
        : oriented.height;
    return img.copyCrop(
      oriented,
      x: (oriented.width - size) ~/ 2,
      y: (oriented.height - size) ~/ 2,
      width: size,
      height: size,
    );
  }
}
