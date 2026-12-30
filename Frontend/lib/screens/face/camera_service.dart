import 'package:camera/camera.dart';

class CameraService {
  static CameraController? controller;

  static Future<void> initialize() async {
    final cameras = await availableCameras();

    CameraDescription frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    controller = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await controller!.initialize();
  }

  static Future<XFile> captureImage() async {
    if (controller == null) {
      throw Exception("Camera not initialized");
    }

    if (!controller!.value.isInitialized) {
      throw Exception("Camera not ready");
    }

    return await controller!.takePicture();
  }

  static void dispose() {
    controller?.dispose();
  }
}