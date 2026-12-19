import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../constants/app_constants.dart';
import '../helpers/di.dart';
import '../helpers/toast.dart';

/// The signed-in person's profile photo, shown by every avatar in the app.
///
/// The API has no photo endpoint yet, so a picked photo is copied into the
/// app's documents folder and its path kept per account (role and user id):
/// it shows on this device only. When the API gains an upload, [pickPhoto]
/// is the one place to send it.
class ProfilePhotoProvider extends ChangeNotifier {
  static const String _folder = 'profile_photos';

  /// Picking or copying a photo.
  bool isBusy = false;

  /// Storage key of the signed-in account's photo path.
  String get _key {
    final role = appData.read(kKeyIsSupplier) == true ? 'supplier' : 'partner';
    final id = appData.read(KkID)?.toString() ?? appData.read(KkUserEmail)?.toString() ?? 'me';
    return '$KkUserPhoto:$role:$id';
  }

  /// The signed-in account's photo file, or null when there is none.
  String? get photoPath {
    final path = readPath(_key);
    return path != null && fileExists(path) ? path : null;
  }

  bool get hasPhoto => photoPath != null;

  /// Picks a photo from [source] (camera or gallery) and keeps it. True
  /// when the photo changed; false when cancelled or it failed (with a
  /// toast).
  Future<bool> pickPhoto(ImageSource source) async {
    if (isBusy) return false;
    isBusy = true;
    notifyListeners();
    try {
      final picked = await pickImage(source);
      if (picked == null) return false;

      final dir = Directory('${(await documentsDirectory()).path}/$_folder');
      await dir.create(recursive: true);
      final name = picked.split(Platform.pathSeparator).last;
      final ext = name.contains('.') ? name.split('.').last.toLowerCase() : 'jpg';
      // A new file name each time, so no cached image of the old photo shows.
      final safeKey = _key.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final target = '${dir.path}/${safeKey}_${DateTime.now().millisecondsSinceEpoch}.$ext';
      await File(picked).copy(target);

      await _deleteCurrentFile();
      await writePath(_key, target);
      return true;
    } catch (e) {
      debugPrint('ProfilePhotoProvider.pickPhoto failed: $e');
      ToastUtil.showErrorMessage('Could not use that photo. Please try another one.');
      return false;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  /// Removes the photo; avatars go back to the initials.
  Future<void> removePhoto() async {
    await _deleteCurrentFile();
    await removePath(_key);
    notifyListeners();
  }

  Future<void> _deleteCurrentFile() async {
    final current = photoPath;
    if (current == null) return;
    try {
      await File(current).delete();
    } catch (e) {
      debugPrint('ProfilePhotoProvider: could not delete $current: $e');
    }
  }

  /// The picked image's path, or null when cancelled. Square-ish and
  /// compressed: an avatar needs no more.
  @protected
  Future<String?> pickImage(ImageSource source) async {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.front,
    );
    return file?.path;
  }

  @protected
  Future<Directory> documentsDirectory() => getApplicationDocumentsDirectory();

  @protected
  String? readPath(String key) => appData.read(key)?.toString();

  @protected
  Future<void> writePath(String key, String path) => appData.write(key, path);

  @protected
  Future<void> removePath(String key) => appData.remove(key);

  @protected
  bool fileExists(String path) => File(path).existsSync();
}
