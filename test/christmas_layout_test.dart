import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:photo_strip/features/photo_session/domain/photo.dart';
import 'package:photo_strip/features/photo_strip/data/canvas_strip_decorator.dart';
import 'package:photo_strip/features/photo_strip/data/image_strip_composer.dart';
import 'package:photo_strip/features/photo_strip/domain/strip_layout.dart';
import 'package:photo_strip/features/photo_strip/domain/strip_style.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('renders every approved layout with three square photos', () async {
    final source = img.Image(width: 60, height: 40);
    img.fill(source, color: img.ColorRgb8(30, 60, 90));
    final photo = Photo(img.encodePng(source));
    const layout = StripLayout(header: 13, footer: 9);
    final base = await ImageStripComposer().compose([
      photo,
      photo,
      photo,
    ], layout);
    for (final style in StripStyle.values) {
      final bytes = await CanvasStripDecorator().decorate(base, layout, style);
      final result = img.decodePng(bytes)!;
      expect(result.width, 400);
      expect(result.height, 1232);
      for (final y in [128, 472, 816]) {
        expect(result.getPixel(45, y + 10).r, closeTo(30, 1));
      }
      var ink = 0;
      for (var y = 0; y < 120; y++) {
        for (var x = 0; x < 400; x++) {
          if (result.getPixel(x, y).r < 200) ink++;
        }
      }
      expect(ink, greaterThan(20), reason: style.name);
    }
  });
}
