import 'dart:typed_data';

import 'package:image/image.dart' as img;

class ExportImage {
  const ExportImage(this.bytes, this.filename, this.mimeType);

  final Uint8List bytes;
  final String filename;
  final String mimeType;

  factory ExportImage.photo(Uint8List bytes, int index) {
    final name = 'foto-${index + 1}';
    if (bytes.length >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff) {
      return ExportImage(bytes, '$name.jpg', 'image/jpeg');
    }
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4e &&
        bytes[3] == 0x47) {
      return ExportImage(bytes, '$name.png', 'image/png');
    }
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw const FormatException('Foto inválida.');
    return ExportImage(
      Uint8List.fromList(
        img.encodeJpg(img.bakeOrientation(decoded), quality: 95),
      ),
      '$name.jpg',
      'image/jpeg',
    );
  }
}
