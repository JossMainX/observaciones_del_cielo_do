import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'storage_service.dart';
import 'package:path/path.dart';

class MediaService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> takePhoto() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (picked == null) return null;
    // mover a app dir
    final newPath = await StorageService.uniqueFilePath('photo', picked.path.split('.').last);
    final file = await File(picked.path).copy(newPath);
    return file.path;
  }

  Future<String?> pickGallery() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return null;
    final newPath = await StorageService.uniqueFilePath('photo', picked.path.split('.').last);
    final file = await File(picked.path).copy(newPath);
    return file.path;
  }
}
