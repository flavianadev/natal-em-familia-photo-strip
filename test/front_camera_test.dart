import 'package:camera/camera.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_strip/features/photo_session/data/front_camera.dart';

void main() {
  const rear = CameraDescription(
    name: 'rear',
    lensDirection: CameraLensDirection.back,
    sensorOrientation: 0,
  );
  const front = CameraDescription(
    name: 'front',
    lensDirection: CameraLensDirection.front,
    sensorOrientation: 0,
  );

  test('selects the front camera even when the rear camera is first', () {
    expect(selectFrontCamera([rear, front]), same(front));
  });

  test('does not silently select the rear camera', () {
    expect(selectFrontCamera([rear]), isNull);
    expect(selectFrontCamera([]), isNull);
  });
}
