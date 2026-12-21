import 'package:flutter_test/flutter_test.dart';
import 'package:photo_strip/features/photo_session/presentation/camera_error.dart';

void main() {
  test('explica permissão negada pelos navegadores', () {
    for (final code in [
      'NotAllowedError',
      'PermissionDeniedError',
      'CameraAccessDenied',
    ]) {
      expect(cameraErrorMessage(code), contains('configurações do site'));
    }
  });
  test('distingue câmera ausente e câmera em uso', () {
    expect(cameraErrorMessage('NotFoundError'), contains('Nenhuma câmera'));
    expect(cameraErrorMessage('NotReadableError'), contains('em uso'));
  });
  test('oferece orientação para falhas desconhecidas', () {
    expect(cameraErrorMessage('unknown'), contains('tente novamente'));
  });
}
