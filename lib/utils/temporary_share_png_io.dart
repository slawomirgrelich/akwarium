import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

Future<({XFile file, Future<void> Function() cleanup})>
writeTemporarySharePng(Uint8List bytes, String fileName) async {
  final directory = await getTemporaryDirectory();
  final safeName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');
  final path = '${directory.path}${Platform.pathSeparator}$safeName';
  final file = File(path);
  await file.writeAsBytes(bytes, flush: true);
  return (
    file: XFile(path, mimeType: 'image/png', name: safeName),
    cleanup: () async {
      if (await file.exists()) {
        await file.delete();
      }
    },
  );
}
