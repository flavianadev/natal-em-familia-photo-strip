import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:photo_strip/features/photo_session/domain/photo.dart';
import 'package:photo_strip/features/photo_strip/data/image_strip_composer.dart';
import 'package:photo_strip/features/photo_strip/domain/strip_layout.dart';

void main() {
  test('medidas iniciais correspondem à faixa proposta', () {
    const layout = StripLayout();
    layout.validate();
    expect(layout.photoSize, 40);
    expect(layout.length, 132);
  });

  test('rejeita medidas inválidas', () {
    expect(() => const StripLayout(side: 25).validate(), throwsArgumentError);
  });

  test('gera PNG com margens e dimensões previstas', () async {
    final image = img.Image(width: 60, height: 40);
    img.fill(image, color: img.ColorRgb8(20, 30, 40));
    final photo = Photo(img.encodePng(image));
    final bytes = await ImageStripComposer().compose([
      photo,
      photo,
      photo,
    ], const StripLayout());
    final result = img.decodePng(bytes)!;
    expect(result.width, 400);
    expect(result.height, 1056);
    expect(result.getPixel(0, 0).r, 255);
    expect(result.getPixel(40, 24).r, 20);
    expect(result.getPixel(40, 344).r, 255);
    expect(result.getPixel(40, 368).r, 20);
  });

  test('rejeita quantidade incorreta e arquivos inválidos', () async {
    final composer = ImageStripComposer();
    await expectLater(
      composer.compose([], const StripLayout()),
      throwsArgumentError,
    );
    final invalid = Photo(
      img.encodePng(img.Image(width: 1, height: 1)).sublist(0, 2),
    );
    await expectLater(
      composer.compose([invalid, invalid, invalid], const StripLayout()),
      throwsFormatException,
    );
  });
}
