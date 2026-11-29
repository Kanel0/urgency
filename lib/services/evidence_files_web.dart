Future<String> buildEvidencePath(String extension) async {
  final stamp = DateTime.now().millisecondsSinceEpoch;
  return 'SIGNAL_$stamp.$extension';
}

Future<int> evidenceFileSize(String path) async => 0;

Future<void> deleteEvidenceFile(String? path) async {}
