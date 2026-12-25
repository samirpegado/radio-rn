import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

class OpenedPdf {
  const OpenedPdf({
    required this.id,
    required this.path,
    required this.name,
  });

  final String id;
  final String path;
  final String name;
}

class PdfFileService {
  Future<OpenedPdf?> pickPdf() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return importBytes(bytes, file.name);
  }

  Future<OpenedPdf> importBytes(List<int> bytes, String name) async {
    final dir = await _libraryDir();
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final safeName = name.toLowerCase().endsWith('.pdf') ? name : '$name.pdf';
    final path = '${dir.path}/$id.pdf';
    await File(path).writeAsBytes(bytes, flush: true);
    return OpenedPdf(id: id, path: path, name: safeName);
  }

  Future<OpenedPdf> importPath(String sourcePath, {String? name}) async {
    final bytes = await File(sourcePath).readAsBytes();
    final fileName = name ?? sourcePath.split(Platform.pathSeparator).last;
    return importBytes(bytes, fileName);
  }

  Future<void> writeBytes(String path, List<int> bytes) {
    return File(path).writeAsBytes(bytes, flush: true);
  }

  Future<Directory> _libraryDir() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory('${root.path}/pdfs');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
}
