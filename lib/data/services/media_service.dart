import 'dart:io';
import 'dart:typed_data';

import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Wraps gallery picking, photo library saving, and native OS share sheet.
class MediaService {
  MediaService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<({Uint8List bytes, String fileName})?> pickFromGallery() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final baseName = p.basenameWithoutExtension(file.name);
    return (
      bytes: bytes,
      fileName: baseName.isEmpty ? 'IMG_IMPORT' : baseName,
    );
  }

  /// Writes rendered bytes to a temporary file for saving or sharing.
  Future<File> writeTempExport({
    required Uint8List bytes,
    required String fileName,
    required String extension,
  }) async {
    final dir = await getTemporaryDirectory();
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final outPath = p.join(dir.path, '${safeName}_$stamp.$extension');
    final file = File(outPath);
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  /// Saves the exported file into the device Photos / Gallery app via `gal`.
  /// Falls back to saving inside the app documents directory on platforms
  /// where gallery access is unavailable.
  Future<String> saveToPhotos({
    required Uint8List bytes,
    required String fileName,
    required String extension,
  }) async {
    final tempFile = await writeTempExport(
      bytes: bytes,
      fileName: fileName,
      extension: extension,
    );

    try {
      final hasPermission = await Gal.hasPermission(toAlbum: true);
      if (!hasPermission) {
        await Gal.requestPermission(toAlbum: true);
      }
      await Gal.putImage(tempFile.path, album: 'DotGrain');
      return 'Photos (DotGrain)';
    } catch (_) {
      final docsDir = await getApplicationDocumentsDirectory();
      final fallbackPath = p.join(
        docsDir.path,
        p.basename(tempFile.path),
      );
      await tempFile.copy(fallbackPath);
      return fallbackPath;
    }
  }

  /// Opens the native share sheet (AirDrop, Messages, Stories, More).
  Future<void> shareImage({
    required Uint8List bytes,
    required String fileName,
    required String extension,
    required String mimeType,
    String? subject,
  }) async {
    final tempFile = await writeTempExport(
      bytes: bytes,
      fileName: fileName,
      extension: extension,
    );
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(tempFile.path, mimeType: mimeType)],
        subject: subject ?? 'DotGrain · $fileName',
      ),
    );
  }
}
