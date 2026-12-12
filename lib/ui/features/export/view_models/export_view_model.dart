import 'package:flutter/foundation.dart';

import '../../../../data/services/image_processor.dart';
import '../../../../data/services/media_service.dart';
import '../../../../domain/models/export_config.dart';
import '../../../../domain/models/photo_edit_state.dart';

class ExportViewModel extends ChangeNotifier {
  ExportViewModel({
    required this._editState,
    required this._imageProcessor,
    required this._mediaService,
  });

  final PhotoEditState _editState;
  final ImageProcessor _imageProcessor;
  final MediaService _mediaService;

  ExportConfig _config = const ExportConfig();
  bool _isExporting = false;
  bool _isSaved = false;
  String? _statusMessage;

  PhotoEditState get editState => _editState;
  ExportConfig get config => _config;
  bool get isExporting => _isExporting;
  bool get isSaved => _isSaved;
  String? get statusMessage => _statusMessage;

  String get estimatedSizeLabel {
    final mb = _config.estimatedMegabytes(
      _editState.croppedWidth,
      _editState.croppedHeight,
    );
    return '${mb.toStringAsFixed(1)} MB';
  }

  String get resolutionReadout => _config.resolutionReadout(
        _editState.croppedWidth,
        _editState.croppedHeight,
        _editState.focalLengthLabel,
      );

  void setFormat(ExportFormat format) {
    if (_config.format == format) return;
    _config = _config.copyWith(format: format);
    _isSaved = false;
    _statusMessage = null;
    notifyListeners();
  }

  void setScale(ExportScale scale) {
    if (_config.scale == scale) return;
    _config = _config.copyWith(scale: scale);
    _isSaved = false;
    _statusMessage = null;
    notifyListeners();
  }

  void setQuality(int quality) {
    final clamped = quality.clamp(60, 100);
    if (_config.quality == clamped) return;
    _config = _config.copyWith(quality: clamped);
    _isSaved = false;
    _statusMessage = null;
    notifyListeners();
  }

  void toggleEmbedMetadata() {
    _config = _config.copyWith(embedMetadata: !_config.embedMetadata);
    _isSaved = false;
    notifyListeners();
  }

  Future<bool> saveToPhotos() async {
    if (_isExporting) return false;
    _isExporting = true;
    _statusMessage = null;
    notifyListeners();

    try {
      final bytes = await _imageProcessor.renderAndEncode(
        state: _editState,
        config: _config,
      );
      final location = await _mediaService.saveToPhotos(
        bytes: bytes,
        fileName: _editState.fileName,
        extension: _config.format.extension,
      );
      _isSaved = true;
      _statusMessage = 'Saved to $location';
      return true;
    } catch (e) {
      _statusMessage = 'Export failed: $e';
      return false;
    } finally {
      _isExporting = false;
      notifyListeners();
    }
  }

  Future<void> quickShare(String targetLabel) async {
    if (_isExporting) return;
    _isExporting = true;
    _statusMessage = null;
    notifyListeners();

    try {
      final bytes = await _imageProcessor.renderAndEncode(
        state: _editState,
        config: _config,
      );
      await _mediaService.shareImage(
        bytes: bytes,
        fileName: _editState.fileName,
        extension: _config.format.extension,
        mimeType: _config.format.mimeType,
        subject: 'DotGrain · ${_editState.fileName} ($targetLabel)',
      );
    } catch (e) {
      _statusMessage = 'Share unavailable: $e';
    } finally {
      _isExporting = false;
      notifyListeners();
    }
  }
}
