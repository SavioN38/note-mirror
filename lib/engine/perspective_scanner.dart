import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:exif/exif.dart';

class Point {
  final double x;
  final double y;

  const Point({required this.x, required this.y});

  Point copyWith({double? x, double? y}) =>
      Point(x: x ?? this.x, y: y ?? this.y);
}

class Enhance {
  final double contrast;
  final double brightness;
  final double shadow;

  const Enhance({
    required this.contrast,
    required this.brightness,
    required this.shadow,
  });

  static const Enhance defaults = Enhance(
    contrast: 1.18,
    brightness: 1.04,
    shadow: 26,
  );

  Enhance copyWith({double? contrast, double? brightness, double? shadow}) =>
      Enhance(
        contrast: contrast ?? this.contrast,
        brightness: brightness ?? this.brightness,
        shadow: shadow ?? this.shadow,
      );
}

class _WarpParams {
  final String inputPath;
  final List<Point> corners;
  final Enhance enhance;
  final String outputPath;

  _WarpParams({
    required this.inputPath,
    required this.corners,
    required this.enhance,
    required this.outputPath,
  });
}

class _WarpResult {
  final String outputPath;
  final String? error;

  _WarpResult({required this.outputPath, this.error});
}

class PerspectiveScanner {
  static const int maxEdge = 2048;
  static const int outputWidth = 720;
  static const int outputHeight = 960;

  // Default corners: 8% inset from edges
  static const List<Point> defaultCorners = [
    Point(x: 0.08, y: 0.08),
    Point(x: 0.92, y: 0.08),
    Point(x: 0.92, y: 0.92),
    Point(x: 0.08, y: 0.92),
  ];

  // Target corners for output (normalized 0-100)
  static final List<Point> targetCorners = [
    Point(x: 0, y: 0),
    Point(x: outputWidth.toDouble(), y: 0),
    Point(x: outputWidth.toDouble(), y: outputHeight.toDouble()),
    Point(x: 0, y: outputHeight.toDouble()),
  ];

  /// Solves the homography matrix using Direct Linear Transform
  static List<double>? _solveHomography(List<Point> src, List<Point> dst) {
    // Build 8x8 matrix A and 8x1 vector b
    final A = List.generate(8, (_) => List<double>.filled(8, 0));
    final b = List<double>.filled(8, 0);

    for (int i = 0; i < 4; i++) {
      final sx = src[i].x;
      final sy = src[i].y;
      final dx = dst[i].x;
      final dy = dst[i].y;

      // Equation for x coordinate
      A[2 * i][0] = dx;
      A[2 * i][1] = dy;
      A[2 * i][2] = 1;
      A[2 * i][6] = -sx * dx;
      A[2 * i][7] = -sx * dy;
      b[2 * i] = sx;

      // Equation for y coordinate
      A[2 * i + 1][3] = dx;
      A[2 * i + 1][4] = dy;
      A[2 * i + 1][5] = 1;
      A[2 * i + 1][6] = -sy * dx;
      A[2 * i + 1][7] = -sy * dy;
      b[2 * i + 1] = sy;
    }

    // Gaussian elimination
    for (int col = 0; col < 8; col++) {
      // Find pivot
      int pivot = col;
      for (int r = col + 1; r < 8; r++) {
        if (A[r][col].abs() > A[pivot][col].abs()) {
          pivot = r;
        }
      }

      if (A[pivot][col].abs() < 1e-10) {
        return null; // Singular matrix
      }

      // Swap rows
      if (pivot != col) {
        final tempRow = A[col];
        A[col] = A[pivot];
        A[pivot] = tempRow;
        final tempB = b[col];
        b[col] = b[pivot];
        b[pivot] = tempB;
      }

      // Normalize pivot row
      final div = A[col][col];
      for (int c = col; c < 8; c++) {
        A[col][c] /= div;
      }
      b[col] /= div;

      // Eliminate other rows
      for (int r = 0; r < 8; r++) {
        if (r == col) continue;
        final f = A[r][col];
        if (f.abs() < 1e-10) continue;
        for (int c = col; c < 8; c++) {
          A[r][c] -= f * A[col][c];
        }
        b[r] -= f * b[col];
      }
    }

    return b;
  }

  /// Maps destination coordinates to source coordinates using homography
  static Point? _mapPoint(List<double> h, double x, double y) {
    final den = h[6] * x + h[7] * y + 1;
    if (den.abs() < 1e-10) return null;
    return Point(
      x: (h[0] * x + h[1] * y + h[2]) / den,
      y: (h[3] * x + h[4] * y + h[5]) / den,
    );
  }

  /// Bilinear sampling from source image
  static List<int> _sampleBilinear(img.Image source, double x, double y) {
    final w = source.width;
    final h = source.height;

    if (x < 0 || y < 0 || x >= w - 1 || y >= h - 1) {
      return [236, 224, 200]; // Default paper color
    }

    final x0 = x.floor();
    final y0 = y.floor();
    final dx = x - x0;
    final dy = y - y0;

    final p00 = source.getPixel(x0, y0);
    final p10 = source.getPixel(x0 + 1, y0);
    final p01 = source.getPixel(x0, y0 + 1);
    final p11 = source.getPixel(x0 + 1, y0 + 1);

    return [
      (p00.r * (1 - dx) * (1 - dy) +
              p10.r * dx * (1 - dy) +
              p01.r * (1 - dx) * dy +
              p11.r * dx * dy)
          .round(),
      (p00.g * (1 - dx) * (1 - dy) +
              p10.g * dx * (1 - dy) +
              p01.g * (1 - dx) * dy +
              p11.g * dx * dy)
          .round(),
      (p00.b * (1 - dx) * (1 - dy) +
              p10.b * dx * (1 - dy) +
              p01.b * (1 - dx) * dy +
              p11.b * dx * dy)
          .round(),
    ];
  }

  /// Applies contrast, brightness, and shadow adjustments
  static int _adjustPixel(int v, Enhance enhance) {
    double val = v.toDouble();
    // Shadow lift
    val += enhance.shadow * (1 - val / 255);
    // Contrast around 128
    val = (val - 128) * enhance.contrast + 128 + (enhance.brightness - 1) * 80;
    return val.clamp(0, 255).round();
  }

  /// Background isolate entry point for warp and enhance
  static _WarpResult _warpAndEnhanceIsolate(_WarpParams params) {
    try {
      // Load and resize source image
      final sourceBytes = File(params.inputPath).readAsBytesSync();
      img.Image? source = img.decodeImage(sourceBytes);
      if (source == null) {
        return _WarpResult(outputPath: '', error: 'Could not decode image');
      }

      // Resize if needed
      if (source.width > maxEdge || source.height > maxEdge) {
        final scale =
            maxEdge / math.max(source.width, source.height).toDouble();
        source = img.copyResize(
          source,
          width: (source.width * scale).round(),
          height: (source.height * scale).round(),
        );
      }

      final sw = source.width.toDouble();
      final sh = source.height.toDouble();

      // Scale corners to source image coordinates
      final scaledCorners =
          params.corners.map((p) => Point(x: p.x * sw, y: p.y * sh)).toList();

      // Compute homography
      final h = _solveHomography(scaledCorners, targetCorners);
      if (h == null) {
        return _WarpResult(
            outputPath: '', error: 'Could not compute perspective transform');
      }

      // Create output image
      final output = img.Image(width: outputWidth, height: outputHeight);

      // Warp and enhance
      for (int y = 0; y < outputHeight; y++) {
        for (int x = 0; x < outputWidth; x++) {
          final mapped = _mapPoint(h, x.toDouble(), y.toDouble());
          if (mapped == null) {
            output.setPixel(x, y, img.ColorRgb8(236, 224, 200));
            continue;
          }

          final rgb = _sampleBilinear(source, mapped.x, mapped.y);
          final r = _adjustPixel(rgb[0], params.enhance);
          final g = _adjustPixel(rgb[1], params.enhance);
          final b = _adjustPixel(rgb[2], params.enhance);

          output.setPixel(x, y, img.ColorRgb8(r, g, b));
        }
      }

      // Encode as JPEG
      final jpgBytes = img.encodeJpg(output, quality: 82);
      File(params.outputPath).writeAsBytesSync(jpgBytes);
      return _WarpResult(outputPath: params.outputPath);
    } catch (e) {
      return _WarpResult(outputPath: '', error: e.toString());
    }
  }

  /// Main entry point: warp and enhance an image (runs in background isolate)
  static Future<String> warpAndEnhance({
    required String inputPath,
    required List<Point> corners,
    required Enhance enhance,
    required String outputPath,
  }) async {
    final params = _WarpParams(
      inputPath: inputPath,
      corners: corners,
      enhance: enhance,
      outputPath: outputPath,
    );

    final result = await Isolate.run(() => _warpAndEnhanceIsolate(params));

    if (result.error != null) {
      throw Exception(result.error);
    }
    return result.outputPath;
  }

  /// Read and correct EXIF orientation from image file
  /// Returns the corrected image bytes and the EXIF orientation value
  static Future<({Uint8List bytes, int orientation})> readAndCorrectExif(
      String inputPath) async {
    final file = File(inputPath);
    final bytes = await file.readAsBytes();

    int orientation = 1;
    try {
      final exifData = await readExifFromBytes(bytes);
      final orientationTag = exifData['Image Orientation'];
      if (orientationTag != null) {
        int? value;
        try {
          value = int.tryParse(orientationTag.toString());
        } catch (_) {
          value = null;
        }
        ;
        if (value is int) {
          orientation = value;
        }
      }
    } catch (_) {
      // EXIF reading failed, assume default orientation
    }

    // Apply orientation correction if needed
    img.Image? image = img.decodeImage(bytes);
    if (image != null && orientation != 1) {
      image = _applyExifOrientation(image, orientation);
      final correctedBytes = img.encodeJpg(image, quality: 90);
      return (bytes: Uint8List.fromList(correctedBytes), orientation: 1);
    }

    return (bytes: bytes, orientation: orientation);
  }

  /// Apply EXIF orientation transformation to image
  static img.Image _applyExifOrientation(img.Image image, int orientation) {
    switch (orientation) {
      case 2:
        return img.flipHorizontal(image);
      case 3:
        return img.copyRotate(image, angle: 180);
      case 4:
        return img.flipVertical(image);
      case 5:
        return img.copyRotate(img.flipHorizontal(image), angle: 90);
      case 6:
        return img.copyRotate(image, angle: 90);
      case 7:
        return img.copyRotate(img.flipHorizontal(image), angle: 270);
      case 8:
        return img.copyRotate(image, angle: 270);
      default:
        return image;
    }
  }

  /// Generate a sample page image
  static Future<String> generateSamplePage({
    required String title,
    required String outputPath,
  }) async {
    const width = 800;
    const height = 1060;
    final canvas = img.Image(width: width, height: height);

    // Fill with paper color
    img.fill(canvas, color: img.ColorRgb8(244, 239, 228));

    // Draw the same faint ruled paper, margin, title, instructions, and stain
    // as the web scanner's makeSamplePage implementation.
    final linePaint = img.ColorRgba8(90, 70, 50, 46);
    for (int y = 140; y < 1000; y += 36) {
      img.drawLine(canvas, x1: 70, y1: y, x2: 730, y2: y, color: linePaint);
    }

    // Draw vertical margin line
    img.drawLine(canvas,
        x1: 110,
        y1: 80,
        x2: 110,
        y2: 1000,
        color: img.ColorRgba8(160, 70, 60, 115));

    img.drawString(canvas, title,
        font: img.arial48, x: 140, y: 54, color: img.ColorRgb8(42, 36, 28));
    const instructions = [
      'Page captured for the living notebook.',
      'Margins, ink, and the date stay with the book.',
      'Add another sheet whenever the paper one grows.',
    ];
    for (int i = 0; i < instructions.length; i++) {
      img.drawString(canvas, instructions[i],
          font: img.arial24,
          x: 140,
          y: 176 + i * 72,
          color: img.ColorRgb8(58, 50, 40));
    }

    // Draw a lightly blended, rotated oval stain (Canvas ellipse equivalent).
    const cx = 640.0;
    const cy = 860.0;
    const rx = 70.0;
    const ry = 40.0;
    const angle = 0.4;
    final cosAngle = math.cos(angle);
    final sinAngle = math.sin(angle);
    for (int y = (cy - 50).round(); y <= (cy + 50).round(); y++) {
      for (int x = (cx - 85).round(); x <= (cx + 85).round(); x++) {
        final dx = x - cx;
        final dy = y - cy;
        final localX = dx * cosAngle + dy * sinAngle;
        final localY = -dx * sinAngle + dy * cosAngle;
        if ((localX * localX) / (rx * rx) + (localY * localY) / (ry * ry) <=
            1) {
          final old = canvas.getPixel(x, y);
          const alpha = 0.15;
          canvas.setPixel(
            x,
            y,
            img.ColorRgb8(
              (old.r * (1 - alpha) + 90 * alpha).round(),
              (old.g * (1 - alpha) + 64 * alpha).round(),
              (old.b * (1 - alpha) + 48 * alpha).round(),
            ),
          );
        }
      }
    }

    final jpgBytes = img.encodeJpg(canvas, quality: 82);
    await File(outputPath).writeAsBytes(jpgBytes);
    return outputPath;
  }
}
