import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class FileTooLargeException implements Exception {}

/// The only places where data leaves the app, always started by the user.
abstract interface class PlatformFiles {
  Future<void> shareText(String text);
  Future<void> sharePdf(Uint8List bytes, String fileName, String title);

  /// Opens the system "save as" picker. Returns false when cancelled.
  Future<bool> saveJson(Uint8List bytes, String fileName);

  /// Opens the system file picker. Returns null when cancelled.
  Future<Uint8List?> pickFile({required int maxBytes});

  /// Removes statements and picked files left in the private cache.
  Future<void> clear();
}

class DevicePlatformFiles implements PlatformFiles {
  const DevicePlatformFiles();

  static Future<Directory> _exportDir() async =>
      Directory(p.join((await getTemporaryDirectory()).path, 'exports'));

  @override
  Future<void> clear() async {
    final cache = await getTemporaryDirectory();
    for (final name in ['exports', 'share_plus']) {
      final dir = Directory(p.join(cache.path, name));
      if (dir.existsSync()) await dir.delete(recursive: true);
    }
    await FilePicker.clearTemporaryFiles();
  }

  @override
  Future<void> shareText(String text) =>
      SharePlus.instance.share(ShareParams(text: text));

  @override
  Future<void> sharePdf(Uint8List bytes, String fileName, String title) async {
    final dir = await _exportDir();
    if (dir.existsSync()) await dir.delete(recursive: true);
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        title: title,
      ),
    );
  }

  @override
  Future<bool> saveJson(Uint8List bytes, String fileName) async =>
      await FilePicker.saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/json',
      ) !=
      null;

  @override
  Future<Uint8List?> pickFile({required int maxBytes}) async {
    // Any type: many file managers do not label .json files as JSON. The
    // contents are validated instead.
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    try {
      final length = await file.length();
      if (length != null && length > maxBytes) throw FileTooLargeException();
      return await file.readAsBytes();
    } finally {
      await FilePicker.clearTemporaryFiles();
    }
  }
}
