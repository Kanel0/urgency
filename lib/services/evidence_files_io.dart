import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<String> buildEvidencePath(String extension) async {
  final base = await getApplicationDocumentsDirectory();
  final directory = Directory(p.join(base.path, 'evidence'));
  if (!directory.existsSync()) {
    await directory.create(recursive: true);
  }
  final stamp = DateTime.now()
      .toIso8601String()
      .replaceAll(RegExp(r'[:.]'), '-');
  return p.join(directory.path, 'SIGNAL_$stamp.$extension');
}

Future<int> evidenceFileSize(String path) async {
  try {
    final file = File(path);
    if (await file.exists()) return await file.length();
  } catch (_) {}
  return 0;
}

Future<void> deleteEvidenceFile(String? path) async {
  if (path == null || path.isEmpty) return;
  try {
    final file = File(path);
    if (await file.exists()) await file.delete();
  } catch (_) {}
}
