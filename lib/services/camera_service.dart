import 'package:camera/camera.dart';

class CameraService {
  CameraController? controller;

  Future<void> initializeCamera() async {
    final cameras = await availableCameras();

    controller = CameraController(cameras[0], ResolutionPreset.max);

    await controller!.initialize();
  }

  Future<void> disposeCamera() async {
    await controller?.dispose();
    controller = null;
  }
}
