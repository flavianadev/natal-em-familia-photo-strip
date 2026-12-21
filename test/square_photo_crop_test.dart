import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:photo_strip/features/photo_session/domain/square_photo_crop.dart';

void main() {
  test('uses the centered square for landscape and portrait photos', () {
    for (final dimensions in [(8, 4), (4, 8)]) {
      final source = img.Image(width: dimensions.$1, height: dimensions.$2);
      for (var y = 0; y < source.height; y++) {
        for (var x = 0; x < source.width; x++) {
          source.setPixelRgb(x, y, x, y, 0);
        }
      }
      final crop = SquarePhotoCrop.fromImage(source);
      expect(crop.width, 4);
      expect(crop.height, 4);
      expect(crop.getPixel(0, 0).r, dimensions.$1 == 8 ? 2 : 0);
      expect(crop.getPixel(0, 0).g, dimensions.$2 == 8 ? 2 : 0);
    }
  });
}
