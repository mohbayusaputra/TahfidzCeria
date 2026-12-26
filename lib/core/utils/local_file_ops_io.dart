import 'dart:io';
import 'package:path_provider/path_provider.dart';

final Map<String, Directory> _supportDirs = <String, Directory>{};

Future<Directory?> _resolveSupportSubDir(String folderName) async {
  final cached = _supportDirs[folderName];
  if (cached != null) return cached;
  try {
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}${Platform.pathSeparator}$folderName');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _supportDirs[folderName] = dir;
    return dir;
  } catch (_) {
    return null;
  }
}

Future<String?> readCachedAudioFilePath({
  required String folderName,
  required String fileName,
  int minBytes = 1024,
}) async {
  final dir = await _resolveSupportSubDir(folderName);
  if (dir == null) return null;
  final file = File('${dir.path}${Platform.pathSeparator}$fileName');
  try {
    if (await file.exists() && await file.length() > minBytes) {
      return file.path;
    }
  } catch (_) {}
  return null;
}

Future<void> writeCachedAudioBytes({
  required String folderName,
  required String fileName,
  required List<int> bytes,
}) async {
  final dir = await _resolveSupportSubDir(folderName);
  if (dir == null) return;
  final target = File('${dir.path}${Platform.pathSeparator}$fileName');
  if (await target.exists()) return;
  final tmp = File('${target.path}.part');
  await tmp.writeAsBytes(bytes, flush: true);
  await tmp.rename(target.path);
}

Future<String> prepareTempRecordingPath(String fileName) async {
  final tempDir = await getTemporaryDirectory();
  final targetFile = File(
    '${tempDir.path}${Platform.pathSeparator}$fileName',
  );
  if (await targetFile.exists()) {
    await targetFile.delete();
  }
  return targetFile.path;
}

bool localFileExistsSync(String path) {
  if (path.isEmpty) return false;
  try {
    return File(path).existsSync();
  } catch (_) {
    return false;
  }
}
