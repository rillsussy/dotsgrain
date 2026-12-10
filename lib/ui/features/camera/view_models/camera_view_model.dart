import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../../data/services/camera_service.dart';
import '../../../../data/services/image_processor.dart';
import '../../../../data/services/media_service.dart';
import '../../../../domain/models/dot_frame.dart';
import '../../../../domain/models/photo_edit_state.dart';

enum CameraFlashMode {
  off,
  auto,
  always,
  torch;

  FlashMode get pluginMode => switch (this) {
        CameraFlashMode.off => FlashMode.off,
        CameraFlashMode.auto => FlashMode.auto,
        CameraFlashMode.always => FlashMode.always,
        CameraFlashMode.torch => FlashMode.torch,
      };

  IconData get icon => switch (this) {
        CameraFlashMode.off => Icons.flash_off,
        CameraFlashMode.auto => Icons.flash_auto,
        CameraFlashMode.always => Icons.flash_on,
        CameraFlashMode.torch => Icons.flashlight_on,
      };

  String get label => switch (this) {
        CameraFlashMode.off => 'Off',
        CameraFlashMode.auto => 'Auto',
        CameraFlashMode.always => 'Flash',
        CameraFlashMode.torch => 'Torch',
      };
}

enum CameraAspectRatio {
  ratio34,
  square11,
  ratio43,
  ratio916,
  ratio169;

  String get label => switch (this) {
        CameraAspectRatio.ratio34 => '3:4',
        CameraAspectRatio.square11 => '1:1',
        CameraAspectRatio.ratio43 => '4:3',
        CameraAspectRatio.ratio916 => '9:16',
        CameraAspectRatio.ratio169 => '16:9',
      };

  double get ratio => switch (this) {
        CameraAspectRatio.ratio34 => 3 / 4,
        CameraAspectRatio.square11 => 1.0,
        CameraAspectRatio.ratio43 => 4 / 3,
        CameraAspectRatio.ratio916 => 9 / 16,
        CameraAspectRatio.ratio169 => 16 / 9,
      };
}

class LensPreset {
  const LensPreset({
    required this.label,
    required this.zoom,
    required this.focalLength,
  });

  final String label;
  final double zoom;
  final String focalLength;
}

class CameraViewModel extends ChangeNotifier {
  CameraViewModel({
    required this._cameraService,
    required this._imageProcessor,
    required this._mediaService,
  });

  final CameraService _cameraService;
  final ImageProcessor _imageProcessor;
  final MediaService _mediaService;

  static const List<LensPreset> lensPresets = [
    LensPreset(label: '0.5x', zoom: 0.7, focalLength: '16MM'),
    LensPreset(label: '1x', zoom: 1.0, focalLength: '35MM'),
    LensPreset(label: '2x', zoom: 1.4, focalLength: '50MM'),
    LensPreset(label: '3x', zoom: 1.8, focalLength: '85MM'),
  ];

  List<CameraDescription> _cameras = const [];
  int _cameraIndex = 0;
  CameraController? _controller;
  double _hardwareMinZoom = 1.0;
  double _hardwareMaxZoom = 4.0;

  bool _isInitializing = true;
  bool _isCapturing = false;
  CameraFlashMode _flashMode = CameraFlashMode.off;
  CameraAspectRatio _aspectRatio = CameraAspectRatio.ratio34;
  bool _dotsOn = true;
  bool _gridOn = true;
  bool _shutterFlashVisible = false;
  DotFrameType _selectedFrame = DotFrameType.mountains;
  DotOverlayStyle _selectedStyle = DotOverlayStyle.whiteDots;
  final double _dotOpacity = 1.0;
  final double _dotSize = 1.0;
  final double _dotScale = 1.0;
  final Offset _dotOffset = Offset.zero;
  double _zoom = 1.0;
  String _activeFocal = '35MM';
  Offset _focusPoint = const Offset(0.52, 0.44);
  Uint8List? _recentPhotoBytes;
  int _captureCounter = 482;
  bool _disposed = false;

  CameraController? get controller => _controller;
  bool get isCameraReady =>
      _controller != null && _controller!.value.isInitialized;
  bool get isInitializing => _isInitializing;
  bool get isCapturing => _isCapturing;
  CameraFlashMode get flashMode => _flashMode;
  CameraAspectRatio get aspectRatio => _aspectRatio;
  bool get isFlashActive => _flashMode != CameraFlashMode.off;
  bool get dotsOn => _dotsOn;
  bool get gridOn => _gridOn;
  bool get shutterFlashVisible => _shutterFlashVisible;
  DotFrameType get selectedFrame => _selectedFrame;
  DotOverlayStyle get selectedStyle => _selectedStyle;
  double get dotOpacity => _dotOpacity;
  double get dotSize => _dotSize;
  double get dotScale => _dotScale;
  Offset get dotOffset => _dotOffset;
  double get zoom => _zoom;
  String get activeFocal => _activeFocal;
  Offset get focusPoint => _focusPoint;
  Uint8List? get recentPhotoBytes => _recentPhotoBytes;
  bool get canFlipCamera => _cameras.length > 1;

  String get telemetryText => '$_activeFocal · ISO 400';

  Future<void> initialize() async {
    _isInitializing = true;
    notifyListeners();

    // Generate a studio preview photo for the simulator fallback.
    _recentPhotoBytes ??= await _imageProcessor.generateStudioSamplePhoto(
      width: 900,
      height: 1200,
    );

    _cameras = await _cameraService.getAvailableCameras();
    if (_cameras.isNotEmpty) {
      await _initController(_cameras[_cameraIndex]);
    }

    _isInitializing = false;
    notifyListeners();
  }

  Future<void> _initController(CameraDescription description) async {
    final previous = _controller;
    _controller = null;
    if (previous != null) {
      await previous.dispose();
    }

    final next = _cameraService.createController(description);
    try {
      await next.initialize();
      _hardwareMinZoom = await next.getMinZoomLevel();
      _hardwareMaxZoom = await next.getMaxZoomLevel();
      await next.setFlashMode(_flashMode.pluginMode);
      _controller = next;
    } catch (_) {
      await next.dispose();
      _controller = null;
    }
  }

  Future<void> cycleFlashMode() async {
    const modes = CameraFlashMode.values;
    _flashMode = modes[(_flashMode.index + 1) % modes.length];
    notifyListeners();
    if (isCameraReady) {
      try {
        await _controller!.setFlashMode(_flashMode.pluginMode);
      } catch (_) {}
    }
  }

  void toggleDots() {
    _dotsOn = !_dotsOn;
    notifyListeners();
  }

  void selectAspectRatio(CameraAspectRatio next) {
    if (_aspectRatio == next) return;
    _aspectRatio = next;
    notifyListeners();
  }

  void toggleGrid() {
    _gridOn = !_gridOn;
    notifyListeners();
  }

  void selectFrame(DotFrameType frame) {
    _selectedFrame = frame;
    if (frame != DotFrameType.clean && !_dotsOn) {
      _dotsOn = true;
    }
    notifyListeners();
  }

  void selectStyle(DotOverlayStyle style) {
    _selectedStyle = style;
    if (_selectedFrame != DotFrameType.clean && !_dotsOn) {
      _dotsOn = true;
    }
    notifyListeners();
  }

  Future<void> selectLensPreset(LensPreset preset) async {
    _activeFocal = preset.focalLength;
    await setZoom(preset.zoom);
  }

  Future<void> setZoom(double value) async {
    _zoom = value.clamp(0.5, 3.0);
    if (_zoom < 0.85) {
      _activeFocal = '16MM';
    } else if (_zoom < 1.25) {
      _activeFocal = '35MM';
    } else if (_zoom < 1.65) {
      _activeFocal = '50MM';
    } else {
      _activeFocal = '85MM';
    }
    notifyListeners();

    if (isCameraReady) {
      final mapped = _zoom.clamp(_hardwareMinZoom, _hardwareMaxZoom);
      try {
        await _controller!.setZoomLevel(mapped);
      } catch (_) {}
    }
  }

  Future<void> setFocusAt(Offset normalizedPoint) async {
    final clamped = Offset(
      normalizedPoint.dx.clamp(0.12, 0.88),
      normalizedPoint.dy.clamp(0.12, 0.88),
    );
    _focusPoint = clamped;
    notifyListeners();

    if (isCameraReady) {
      try {
        await _controller!.setFocusPoint(clamped);
        await _controller!.setExposurePoint(clamped);
      } catch (_) {}
    }
  }

  Future<void> flipCamera() async {
    if (_cameras.length < 2) return;
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _initController(_cameras[_cameraIndex]);
    notifyListeners();
  }

  Rect _centeredCropRectForRatio(int width, int height, double targetRatio) {
    final srcRatio = height > 0 ? width / height : 3 / 4;
    if ((srcRatio - targetRatio).abs() < 0.005) {
      return const Rect.fromLTWH(0, 0, 1, 1);
    }
    final normTarget = targetRatio / srcRatio;
    final double w;
    final double h;
    if (normTarget >= 1.0) {
      w = 1.0;
      h = (1.0 / normTarget).clamp(0.15, 1.0).toDouble();
    } else {
      h = 1.0;
      w = normTarget.clamp(0.15, 1.0).toDouble();
    }
    return Rect.fromLTWH((1.0 - w) / 2, (1.0 - h) / 2, w, h);
  }

  PhotoEditState _buildEditState({
    required Uint8List bytes,
    required String fileName,
    required int width,
    required int height,
    bool applyCaptureAspectRatio = false,
  }) {
    return PhotoEditState(
      imageBytes: bytes,
      fileName: fileName,
      sourceWidth: width,
      sourceHeight: height,
      focalLengthLabel: _activeFocal,
      frame: _dotsOn ? _selectedFrame : DotFrameType.clean,
      dotStyle: _selectedStyle,
      dotOpacity: _dotOpacity,
      dotSize: _dotSize,
      dotScale: _dotScale,
      dotOffset: _dotOffset,
      cropRect: applyCaptureAspectRatio
          ? _centeredCropRectForRatio(width, height, _aspectRatio.ratio)
          : const Rect.fromLTWH(0, 0, 1, 1),
    );
  }

  Future<PhotoEditState?> capturePhoto() async {
    if (_isCapturing) return null;
    _isCapturing = true;
    _shutterFlashVisible = true;
    notifyListeners();

    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 120), () {
        if (_disposed) return;
        _shutterFlashVisible = false;
        notifyListeners();
      }),
    );

    try {
      Uint8List bytes;
      if (isCameraReady) {
        final xFile = await _controller!.takePicture();
        bytes = await xFile.readAsBytes();
      } else {
        bytes = _recentPhotoBytes ??
            await _imageProcessor.generateStudioSamplePhoto();
      }

      _recentPhotoBytes = bytes;
      final (w, h) = await _imageProcessor.decodeDimensions(bytes);
      final name = 'IMG_${_captureCounter.toString().padLeft(4, '0')}';
      _captureCounter++;

      return _buildEditState(
        bytes: bytes,
        fileName: name,
        width: w,
        height: h,
        applyCaptureAspectRatio: true,
      );
    } finally {
      _isCapturing = false;
      notifyListeners();
    }
  }

  Future<PhotoEditState?> pickFromGallery() async {
    final picked = await _mediaService.pickFromGallery();
    if (picked == null) return null;

    _recentPhotoBytes = picked.bytes;
    final (w, h) = await _imageProcessor.decodeDimensions(picked.bytes);
    notifyListeners();

    return _buildEditState(
      bytes: picked.bytes,
      fileName: picked.fileName,
      width: w,
      height: h,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _controller?.dispose();
    super.dispose();
  }
}
