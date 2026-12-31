import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class PhotoService {
  const PhotoService({this.storage = getApplicationSupportDirectory});
  final Future<Directory> Function() storage;

  Future<File?> pick(ImageSource source) async {
    final image = await ImagePicker().pickImage(
      source: source,
      maxWidth: 2048,
      maxHeight: 2048,
    );
    return image == null ? null : File(image.path);
  }

  Future<Directory> _folder() async =>
      Directory.fromUri((await storage()).uri.resolve('plant_photos/'));

  Future<File> store(File source) async {
    final folder = await (await _folder()).create(recursive: true);
    final slot = await folder.createTemp('plant_');
    final target = File.fromUri(slot.uri.resolve('image'));
    try {
      return await source.copy(target.path);
    } catch (_) {
      await discard(target);
      rethrow;
    }
  }

  // Only remove files created by store; older records can reference other paths.
  Future<void> discard(File photo) async {
    try {
      final slot = photo.parent;
      if (slot.parent.uri != (await _folder()).uri ||
          photo.uri.pathSegments.last != 'image' ||
          !slot.uri.pathSegments
              .where((part) => part.isNotEmpty)
              .last
              .startsWith('plant_')) {
        return;
      }
      if (await photo.exists()) await photo.delete();
      await slot.delete();
    } on Exception {
      // Cleanup must not affect a committed plant or mask a failed save.
    }
  }
}
