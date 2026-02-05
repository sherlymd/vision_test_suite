import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class TorchImageCaptureService {
  static final TorchImageCaptureService _instance = TorchImageCaptureService._internal();
  factory TorchImageCaptureService() => _instance;
  TorchImageCaptureService._internal();

  Future<String> saveCapturedImage(String tempPath, String type) async {
    final directory = await getApplicationDocumentsDirectory();
    final torchDir = Directory(p.join(directory.path, 'torch_exams'));
    if (!await torchDir.exists()) {
      await torchDir.create(recursive: true);
    }

    final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final String fileName = 'torch_${type}_$timestamp.jpg';
    final String permanentPath = p.join(torchDir.path, fileName);

    final File tempFile = File(tempPath);
    await tempFile.copy(permanentPath);
    
    return permanentPath;
  }

  Future<List<File>> getCapturedImages() async {
    final directory = await getApplicationDocumentsDirectory();
    final torchDir = Directory(p.join(directory.path, 'torch_exams'));
    if (!await torchDir.exists()) {
      return [];
    }

    return torchDir
        .listSync()
        .whereType<File>()
        .where((file) => p.basename(file.path).startsWith('torch_'))
        .toList()
      ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
  }
}
