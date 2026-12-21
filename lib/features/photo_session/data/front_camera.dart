import 'package:camera/camera.dart';

/// Never silently substitute a rear camera for a requested selfie.
CameraDescription? selectFrontCamera(Iterable<CameraDescription> cameras) {
  for (final camera in cameras) {
    if (camera.lensDirection == CameraLensDirection.front) return camera;
  }
  return null;
}
