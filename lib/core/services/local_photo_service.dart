import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// Stores compressed scan photos strictly on-device (Spark plan: no Cloud Storage).
abstract interface class LocalPhotoStore {
  Future<String> saveCompressedJpeg(Uint8List bytes);
  Future<Uint8List> readBytes(String path);
  Future<bool> exists(String path);
  Future<void> deleteQuietly(String path);
}

class LocalPhotoService implements LocalPhotoStore {
  const LocalPhotoService();

  static const String _scansFolder = 'scans';

  @override
  Future<String> saveCompressedJpeg(Uint8List bytes) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final scansDir = Directory('${docsDir.path}${Platform.pathSeparator}$_scansFolder');
    if (!await scansDir.exists()) {
      await scansDir.create(recursive: true);
    }
    final filename = 'scan_${DateTime.now().microsecondsSinceEpoch}.jpg';
    final file = File('${scansDir.path}${Platform.pathSeparator}$filename');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  @override
  Future<Uint8List> readBytes(String path) => File(path).readAsBytes();

  @override
  Future<bool> exists(String path) => File(path).exists();

  @override
  Future<void> deleteQuietly(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup only.
    }
  }
}
