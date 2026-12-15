import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraPreviewScreen extends StatelessWidget {
  final CameraController controller;

  const CameraPreviewScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Camera')),
      body: CameraPreview(controller),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          try {
            final image = await controller.takePicture();

            debugPrint('Image path: ${image.path}');

            if (context.mounted) {
              Navigator.pop(context);
            }
          } catch (e) {
            debugPrint('Capture error: $e');
          }
        },
        child: const Icon(Icons.camera),
      ),
    );
  }
}
