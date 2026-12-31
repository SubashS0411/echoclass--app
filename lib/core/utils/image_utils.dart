import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../errors/app_exception.dart';

/// Compresses captured or picked photos before sending them to Gemini.
abstract interface class ImageCompressor {
  Future<Uint8List> compressFile(String sourcePath);
}

class FlutterImageCompressor implements ImageCompressor {
  const FlutterImageCompressor({
    this.maxDimension = 1280,
    this.quality = 80,
    this.maxBytes = 4 * 1024 * 1024,
  });

  final int maxDimension;
  final int quality;
  final int maxBytes;

  @override
  Future<Uint8List> compressFile(String sourcePath) async {
    final file = File(sourcePath);
    if (!await file.exists()) {
      throw const AppException(
        kind: AppFailureKind.galleryFailed,
        title: 'Photo unavailable',
        message: 'The selected photo could not be opened. Please try again.',
      );
    }

    final firstPass = await FlutterImageCompress.compressWithFile(
      sourcePath,
      minWidth: maxDimension,
      minHeight: maxDimension,
      quality: quality,
      format: CompressFormat.jpeg,
      keepExif: false,
    );

    if (firstPass == null || firstPass.isEmpty) {
      throw const AppException(
        kind: AppFailureKind.unknown,
        title: 'Could not prepare photo',
        message: 'Failed to compress the photo before scanning. Please try again.',
      );
    }

    if (firstPass.length <= maxBytes) {
      return firstPass;
    }

    final secondPass = await FlutterImageCompress.compressWithList(
      firstPass,
      minWidth: 960,
      minHeight: 960,
      quality: 65,
      format: CompressFormat.jpeg,
      keepExif: false,
    );

    if (secondPass.isEmpty) {
      return firstPass;
    }
    return secondPass;
  }
}
