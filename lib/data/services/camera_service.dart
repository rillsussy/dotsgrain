import 'package:camera/camera.dart';

/// Stateless wrapper around the `camera` plugin for device camera discovery.
class CameraService {
  const CameraService();

  Future<List<CameraDescription>> getAvailableCameras() async {
    try {
      return await availableCameras();
    } catch (_) {
      return const [];
    }
  }

  CameraController createController(CameraDescription description) {
    return CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
  }
}
