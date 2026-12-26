/// Fallback Web (tanpa `dart:io`) agar kompilasi Flutter Web berjalan bersih.
Future<String?> readCachedAudioFilePath({
  required String folderName,
  required String fileName,
  int minBytes = 1024,
}) async => null;

Future<void> writeCachedAudioBytes({
  required String folderName,
  required String fileName,
  required List<int> bytes,
}) async {}

Future<String> prepareTempRecordingPath(String fileName) async => '';

bool localFileExistsSync(String path) => false;
