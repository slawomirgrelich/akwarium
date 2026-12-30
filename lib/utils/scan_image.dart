import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Picker limits for photos sent to the AI. Full-size camera photos (50 MP and
/// more) cause OOM crashes and exceed the callable payload limit on Android.
const scanImageMaxDimension = 1280.0;
const scanImageQuality = 80;

/// Upload limit, safely below the function's 6 MB cap.
const maxScanImageBytes = 4 * 1024 * 1024;

/// Fallback for files the picker returns unscaled (e.g. GIF, or a failed
/// native resize). Returns a JPEG, or null when the image cannot be decoded.
Uint8List? downscaleScanImage(Uint8List bytes) {
  final img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } on Object {
    return null;
  }
  if (decoded == null) return null;
  final upright = img.bakeOrientation(decoded);
  final max = scanImageMaxDimension.toInt();
  final resized = upright.width <= max && upright.height <= max
      ? upright
      : upright.width >= upright.height
      ? img.copyResize(upright, width: max)
      : img.copyResize(upright, height: max);
  return img.encodeJpg(resized, quality: scanImageQuality);
}
