part of '../../camera.dart';

class CameraRepository {
  Future<File?> generateFileFromBytes(String bytes) async {
    LoggerService.logTrace('CameraRepository -> generateFileFromBytes()');
    try {
      final decodedBytes = base64Decode(bytes);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/reconstructed-${bytes.split('').fold(0, (prev, current) => prev + current.codeUnitAt(0))}-${DateTime.now().millisecondsSinceEpoch}.jpg');
      return await file.writeAsBytes(decodedBytes);
    } on Exception catch (e) {
      LoggerService.logError('Exception while converting bytes', exception: e);
    }

    return null;
  }

  Future<XFile> compressXFileToMaxSize(
    XFile xFile,
    double maxSizeMB,
    int maxLongestPx,
    int maxShortestPx,
  ) async {
    LoggerService.logTrace(
      'CameraRepository -> compressXFileToMaxSize('
      'maxSize: ${maxSizeMB.toStringAsFixed(2)} MB, '
      'maxPixels: ${maxLongestPx}x$maxShortestPx px)',
    );

    return _compressXFileWithNative(
      xFile: xFile,
      maxSizeMB: maxSizeMB,
      maxLongestPx: maxLongestPx,
      maxShortestPx: maxShortestPx,
      caller: 'compressXFileToMaxSize',
    );
  }

  Future<XFile> _compressXFileWithNative({
    required XFile xFile,
    required double maxSizeMB,
    required int maxLongestPx,
    required int maxShortestPx,
    required String caller,
  }) async {
    final totalSw = Stopwatch()..start();
    final sourceFile = await _ensureLocalFile(xFile);
    final originalBytesLength = await sourceFile.length();
    final maxBytes = (maxSizeMB * 1024 * 1024).round();

    /// Header-only read for WxH / EXIF orientation — avoids full bitmap decode.
    final headerBytes = await _readFilePrefix(sourceFile, maxBytes: 128 * 1024);
    final size = _readImageSizeCheap(headerBytes);
    final bounds = size != null
        ? _targetBoundsForOrientation(
            width: size.width,
            height: size.height,
            maxLongestPx: maxLongestPx,
            maxShortestPx: maxShortestPx,
          )
        : (maxWidth: maxShortestPx, maxHeight: maxLongestPx);

    PhotoTraceLogger.log(
      '$caller.start',
      bytes: originalBytesLength,
      details: 'maxSizeMB=$maxSizeMB maxPixels=${maxLongestPx}x$maxShortestPx '
          'source=${size != null ? '${size.width}x${size.height}' : 'unknown'} '
          'target=${bounds.maxWidth}x${bounds.maxHeight} engine=FlutterImageCompress',
    );

    LoggerService.logInfo(
      'CameraRepository -> $caller() before compressing -> '
      'size: ${(originalBytesLength / 1024 / 1024).toStringAsFixed(2)} MB'
      '${size != null ? ', ${size.width}x${size.height}' : ''}'
      ', targetBounds=${bounds.maxWidth}x${bounds.maxHeight}, quality: 80',
    );

    final tempDir = sourceFile.parent;

    /// Early-skip: already within maxSizeMB — keep original pixels (no resize).
    // if (originalBytesLength <= maxBytes) {
    //   final skippedPath = _uniqueTempJpgPath(tempDir);
    //   await sourceFile.copy(skippedPath);
    //   PhotoTraceLogger.log(
    //     '$caller.done',
    //     bytes: originalBytesLength,
    //     elapsedMs: totalSw.elapsedMilliseconds,
    //     details: 'skipped=size_within_limit quality=100 engine=FlutterImageCompress '
    //         'target=${bounds.maxWidth}x${bounds.maxHeight}',
    //   );
    //   LoggerService.logInfo(
    //     'CameraRepository -> $caller() after compressing -> '
    //     'size: ${(originalBytesLength / 1024 / 1024).toStringAsFixed(2)} MB, '
    //     'quality: 100 (skipped, within maxSizeMB)',
    //   );
    //   return XFile(skippedPath);
    // }

    var quality = 80;
    var compressedFile = sourceFile;

    final firstOut = _uniqueTempJpgPath(tempDir);
    final firstResult = await FlutterImageCompress.compressAndGetFile(
      sourceFile.path,
      firstOut,
      minWidth: bounds.maxWidth,
      minHeight: bounds.maxHeight,
      quality: quality,
      format: CompressFormat.jpeg,
      autoCorrectionAngle: true,
    );
    if (firstResult != null) {
      compressedFile = File(firstResult.path);
    }

    while (compressedFile.lengthSync() > maxBytes && quality > 5) {
      quality -= 20;
      final nextOut = _uniqueTempJpgPath(tempDir);
      final result = await FlutterImageCompress.compressAndGetFile(
        compressedFile.path,
        nextOut,
        minWidth: bounds.maxWidth,
        minHeight: bounds.maxHeight,
        quality: quality,
        format: CompressFormat.jpeg,
        autoCorrectionAngle: true,
      );
      if (result == null) {
        break;
      }
      compressedFile = File(result.path);
    }

    final compressedBytesLength = compressedFile.lengthSync();
    PhotoTraceLogger.log(
      '$caller.done',
      bytes: compressedBytesLength,
      elapsedMs: totalSw.elapsedMilliseconds,
      details: 'quality=$quality engine=FlutterImageCompress '
          'target=${bounds.maxWidth}x${bounds.maxHeight}',
    );

    LoggerService.logInfo(
      'CameraRepository -> $caller() after compressing -> '
      'size: ${(compressedBytesLength / 1024 / 1024).toStringAsFixed(2)} MB, '
      'quality: $quality (FlutterImageCompress)',
    );

    return XFile(compressedFile.path);
  }

  Future<Uint8List> _readFilePrefix(File file, {required int maxBytes}) async {
    final raf = await file.open();
    try {
      final length = await raf.length();
      final toRead = length < maxBytes ? length : maxBytes;
      return await raf.read(toRead);
    } finally {
      await raf.close();
    }
  }

  /// Resolves [xFile] to a real on-disk path (XFile.fromData may have an empty path).
  Future<File> _ensureLocalFile(XFile xFile) async {
    if (xFile.path.isNotEmpty) {
      final file = File(xFile.path);
      if (await file.exists()) {
        return file;
      }
    }

    final bytes = await xFile.readAsBytes();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/compress_src_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  String _uniqueTempJpgPath(Directory dir) {
    return '${dir.path}/compressed_${DateTime.now().microsecondsSinceEpoch}.jpg';
  }

  /// Header-only size read (JPEG SOF / decoder.startDecode). Avoids full bitmap decode.
  /// Applies EXIF orientation 5–8 by swapping width/height to match display orientation.
  ({int width, int height})? _readImageSizeCheap(Uint8List bytes) {
    try {
      final decoder = img.findDecoderForData(bytes);
      final info = decoder?.startDecode(bytes);
      if (info == null) {
        return null;
      }

      var width = info.width;
      var height = info.height;
      if (width <= 0 || height <= 0) {
        return null;
      }

      final orientation = _readJpegExifOrientation(bytes);
      if (orientation != null && orientation >= 5 && orientation <= 8) {
        final swapped = width;
        width = height;
        height = swapped;
      }

      return (width: width, height: height);
    } on Exception {
      return null;
    }
  }

  /// Reads EXIF Orientation (1–8) from a JPEG APP1 segment without full decode.
  int? _readJpegExifOrientation(Uint8List bytes) {
    if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) {
      return null;
    }

    var offset = 2;
    while (offset + 4 < bytes.length) {
      if (bytes[offset] != 0xFF) {
        break;
      }

      final marker = bytes[offset + 1];
      final length = (bytes[offset + 2] << 8) | bytes[offset + 3];
      if (length < 2 || offset + 2 + length > bytes.length) {
        break;
      }

      // APP1 — possible EXIF
      if (marker == 0xE1) {
        final start = offset + 4;
        final end = offset + 2 + length;
        if (end - start >= 14 &&
            bytes[start] == 0x45 &&
            bytes[start + 1] == 0x78 &&
            bytes[start + 2] == 0x69 &&
            bytes[start + 3] == 0x66 &&
            bytes[start + 4] == 0x00 &&
            bytes[start + 5] == 0x00) {
          return _parseExifOrientation(bytes, start + 6, end);
        }
      }

      // Soft-stop before SOS
      if (marker == 0xDA) {
        break;
      }

      offset += 2 + length;
    }

    return null;
  }

  int? _parseExifOrientation(Uint8List bytes, int tiffStart, int end) {
    if (tiffStart + 8 > end) {
      return null;
    }

    final littleEndian = bytes[tiffStart] == 0x49 && bytes[tiffStart + 1] == 0x49;
    int read16(int pos) {
      if (littleEndian) {
        return bytes[pos] | (bytes[pos + 1] << 8);
      }
      return (bytes[pos] << 8) | bytes[pos + 1];
    }

    int read32(int pos) {
      if (littleEndian) {
        return bytes[pos] | (bytes[pos + 1] << 8) | (bytes[pos + 2] << 16) | (bytes[pos + 3] << 24);
      }
      return (bytes[pos] << 24) | (bytes[pos + 1] << 16) | (bytes[pos + 2] << 8) | bytes[pos + 3];
    }

    final ifdOffset = read32(tiffStart + 4);
    final ifdPos = tiffStart + ifdOffset;
    if (ifdPos + 2 > end) {
      return null;
    }

    final entryCount = read16(ifdPos);
    for (var i = 0; i < entryCount; i++) {
      final entry = ifdPos + 2 + i * 12;
      if (entry + 12 > end) {
        break;
      }
      final tag = read16(entry);
      if (tag == 0x0112) {
        // Orientation — type SHORT, count 1, value in the next 4 bytes
        return read16(entry + 8);
      }
    }

    return null;
  }

  /// Same sizing rules as the former Dart isolate: longer side → [maxLongestPx],
  /// shorter side → [maxShortestPx], depending on portrait/landscape.
  ({int maxWidth, int maxHeight}) _targetBoundsForOrientation({
    required int width,
    required int height,
    required int maxLongestPx,
    required int maxShortestPx,
  }) {
    final isPortrait = height >= width;
    return (
    maxWidth: isPortrait ? maxShortestPx : maxLongestPx,
    maxHeight: isPortrait ? maxLongestPx : maxShortestPx,
    );
  }
}
