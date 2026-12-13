import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/services/camera_service.dart';
import 'data/services/image_processor.dart';
import 'data/services/media_service.dart';
import 'ui/core/theme/dotgrain_theme.dart';
import 'ui/features/camera/views/camera_capture_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: DotGrainColors.surface,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const DotGrainApp());
}

class DotGrainApp extends StatelessWidget {
  const DotGrainApp({
    super.key,
    this.cameraService = const CameraService(),
    this.imageProcessor = const ImageProcessor(),
    this.mediaService,
  });

  final CameraService cameraService;
  final ImageProcessor imageProcessor;
  final MediaService? mediaService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DotGrain',
      debugShowCheckedModeBanner: false,
      theme: buildDotGrainTheme(),
      home: CameraCaptureScreen(
        cameraService: cameraService,
        imageProcessor: imageProcessor,
        mediaService: mediaService ?? MediaService(),
      ),
    );
  }
}
