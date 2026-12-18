import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

Future<({XFile file, Future<void> Function() cleanup})> writeTemporarySharePng(
  Uint8List bytes,
  String fileName,
) async => (
  file: XFile.fromData(bytes, mimeType: 'image/png', name: fileName),
  cleanup: () async {},
);
