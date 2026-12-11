import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../../../domain/models/dot_frame.dart';
import '../../../../domain/models/photo_edit_state.dart';

enum EditorMode { edit, crop, frames }

class EditorViewModel extends ChangeNotifier {
  EditorViewModel({required PhotoEditState initialState})
      : _state = initialState;

  PhotoEditState _state;
  final List<PhotoEditState> _undoStack = [];
  PhotoEditState? _dragStartSnapshot;
  PhotoEditState? _transformStartSnapshot;
  PhotoEditState? _cropStartSnapshot;

  EditorMode _mode = EditorMode.edit;
  AdjustmentType _activeAdjustment = AdjustmentType.brightness;
  DotAdjustmentType _activeDotAdjustment = DotAdjustmentType.patternSize;
  CropAspectPreset _cropPreset = CropAspectPreset.free;
  bool _showingOriginal = false;

  PhotoEditState get state => _state;
  EditorMode get mode => _mode;
  AdjustmentType get activeAdjustment => _activeAdjustment;
  DotAdjustmentType get activeDotAdjustment => _activeDotAdjustment;
  CropAspectPreset get cropPreset => _cropPreset;
  bool get showingOriginal => _showingOriginal;
  bool get canUndo => _undoStack.isNotEmpty;

  void setMode(EditorMode next) {
    if (_mode == next) return;
    _mode = next;
    notifyListeners();
  }

  void selectAdjustment(AdjustmentType type) {
    if (_activeAdjustment == type) return;
    _activeAdjustment = type;
    notifyListeners();
  }

  void updateActiveAdjustment(double value) {
    _dragStartSnapshot ??= _state;
    _state = _state.withAdjustment(_activeAdjustment, value);
    notifyListeners();
  }

  void commitActiveAdjustment(double _) {
    if (_dragStartSnapshot != null) {
      _pushUndo(_dragStartSnapshot!);
      _dragStartSnapshot = null;
      notifyListeners();
    }
  }

  void selectFrame(DotFrameType frame) {
    if (_state.frame == frame) return;
    _pushUndo(_state);
    _state = _state.copyWith(frame: frame);
    notifyListeners();
  }

  void selectStyle(DotOverlayStyle style) {
    if (_state.dotStyle == style) return;
    _pushUndo(_state);
    _state = _state.copyWith(dotStyle: style);
    notifyListeners();
  }

  void selectDotAdjustment(DotAdjustmentType type) {
    if (_activeDotAdjustment == type) return;
    _activeDotAdjustment = type;
    notifyListeners();
  }

  void updateActiveDotAdjustment(double value) {
    _dragStartSnapshot ??= _state;
    _state = _state.withDotAdjustment(_activeDotAdjustment, value);
    notifyListeners();
  }

  void commitActiveDotAdjustment(double _) {
    if (_dragStartSnapshot != null) {
      _pushUndo(_dragStartSnapshot!);
      _dragStartSnapshot = null;
      notifyListeners();
    }
  }

  void beginDotTransform() {
    _transformStartSnapshot = _state;
  }

  void updateDotTransform({
    required double scaleMultiplier,
    required Offset normalizedDelta,
  }) {
    final base = _transformStartSnapshot ?? _state;
    final nextScale = (base.dotScale * scaleMultiplier).clamp(
      DotAdjustmentType.patternSize.min,
      DotAdjustmentType.patternSize.max,
    );
    final nextOffset = Offset(
      (base.dotOffset.dx + normalizedDelta.dx).clamp(-0.45, 0.45),
      (base.dotOffset.dy + normalizedDelta.dy).clamp(-0.45, 0.45),
    );
    _state = _state.copyWith(dotScale: nextScale, dotOffset: nextOffset);
    notifyListeners();
  }

  void commitDotTransform() {
    final start = _transformStartSnapshot;
    _transformStartSnapshot = null;
    if (start != null &&
        (start.dotScale != _state.dotScale ||
            start.dotOffset != _state.dotOffset)) {
      _pushUndo(start);
      notifyListeners();
    }
  }

  void resetDotPosition() {
    if (!_state.hasCustomDotTransform) return;
    _pushUndo(_state);
    _state = _state.copyWith(dotScale: 1.0, dotOffset: Offset.zero);
    notifyListeners();
  }

  void resetDots() {
    final next = _state.resetDotLayout();
    if (next.dotOpacity == _state.dotOpacity &&
        next.dotSize == _state.dotSize &&
        next.dotScale == _state.dotScale &&
        next.dotOffset == _state.dotOffset) {
      return;
    }
    _pushUndo(_state);
    _state = next;
    notifyListeners();
  }

  void selectCropPreset(CropAspectPreset preset) {
    _cropPreset = preset;
    final ratio = preset.ratioFor(_state.orientedAspectRatio);
    if (ratio == null) {
      notifyListeners();
      return;
    }

    final imgRatio = _state.orientedAspectRatio;
    // Normalized rectangle dimensions in 0..1 space such that (w * imgRatio) / h == ratio.
    final normTarget = ratio / imgRatio;
    final double w;
    final double h;
    if (normTarget >= 1.0) {
      w = 1.0;
      h = (1.0 / normTarget).clamp(0.15, 1.0);
    } else {
      h = 1.0;
      w = normTarget.clamp(0.15, 1.0);
    }
    final nextRect = Rect.fromLTWH((1.0 - w) / 2, (1.0 - h) / 2, w, h);
    if (_state.cropRect != nextRect) {
      _pushUndo(_state);
      _state = _state.copyWith(cropRect: nextRect);
    }
    notifyListeners();
  }

  void beginCropGesture() {
    _cropStartSnapshot = _state;
  }

  void updateCropRect(Rect nextRect) {
    final clampedW = nextRect.width.clamp(0.15, 1.0).toDouble();
    final clampedH = nextRect.height.clamp(0.15, 1.0).toDouble();
    final clampedL =
        nextRect.left.clamp(0.0, math.max<double>(0.0, 1.0 - clampedW)).toDouble();
    final clampedT =
        nextRect.top.clamp(0.0, math.max<double>(0.0, 1.0 - clampedH)).toDouble();
    _state = _state.copyWith(
      cropRect: Rect.fromLTWH(clampedL, clampedT, clampedW, clampedH),
    );
    notifyListeners();
  }

  void commitCropGesture() {
    final start = _cropStartSnapshot;
    _cropStartSnapshot = null;
    if (start != null && start.cropRect != _state.cropRect) {
      _pushUndo(start);
      notifyListeners();
    }
  }

  void rotateRight() {
    _pushUndo(_state);
    _cropPreset = CropAspectPreset.free;
    _state = _state.copyWith(
      quarterTurns: (_state.quarterTurns + 1) % 4,
      cropRect: const Rect.fromLTWH(0, 0, 1, 1),
    );
    notifyListeners();
  }

  void resetCrop() {
    if (!_state.hasCustomCrop && _cropPreset == CropAspectPreset.free) return;
    _pushUndo(_state);
    _cropPreset = CropAspectPreset.free;
    _state = _state.resetCrop();
    notifyListeners();
  }

  void resetAll() {
    _pushUndo(_state);
    _state = _state.resetAdjustments();
    notifyListeners();
  }

  void undo() {
    if (_undoStack.isEmpty) return;
    _state = _undoStack.removeLast();
    notifyListeners();
  }

  void toggleCompareOriginal() {
    _showingOriginal = !_showingOriginal;
    notifyListeners();
  }

  void _pushUndo(PhotoEditState snapshot) {
    _undoStack.add(snapshot);
    if (_undoStack.length > 30) {
      _undoStack.removeAt(0);
    }
  }
}
