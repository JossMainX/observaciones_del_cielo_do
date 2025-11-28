import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

class StorageService {
  static Future<String> getAppDirPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }

  static Future<File> saveFileFromBytes(List<int> bytes, String filename) async {
    final path = await getAppDirPath();
    final file = File(join(path, filename));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  static Future<String> uniqueFilePath(String prefix, String ext) async {
    final p = await getAppDirPath();
    final fname = '${prefix}_${DateTime.now().millisecondsSinceEpoch}.$ext';
    return join(p, fname);
  }

  static Future<void> deleteFileIfExists(String? path) async {
    if (path == null) return;
    final f = File(path);
    if (await f.exists()) await f.delete();
  }
}
