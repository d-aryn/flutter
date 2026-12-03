import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The profile photo: a copy in Documents (avatar.jpg) and its name in
/// shared_preferences. Only the file NAME is stored — on iOS the absolute
/// path of the app container changes between installs and updates, so the
/// full path is rebuilt from getApplicationDocumentsDirectory() at startup.
class ProfileModel extends ChangeNotifier {
  ProfileModel(this._prefs, this._documents, {this._avatar});

  static const avatarKey = 'avatarFile';
  static const _avatarName = 'avatar.jpg';

  final SharedPreferencesAsync _prefs;
  final Directory _documents;
  File? _avatar;

  File? get avatar => _avatar;

  /// Read in main() before runApp: the saved name → a File, if it is there.
  static Future<File?> readAvatar(
    SharedPreferencesAsync prefs,
    Directory documents,
  ) async {
    final name = await prefs.getString(avatarKey);
    if (name == null) return null;
    final file = File('${documents.path}${Platform.pathSeparator}$name');
    return await file.exists() ? file : null;
  }

  /// Copies the picked image (it lives in a temp/cache dir) into Documents.
  Future<void> setAvatar(String pickedPath) async {
    final target = File(
      '${_documents.path}${Platform.pathSeparator}$_avatarName',
    );
    await File(pickedPath).copy(target.path);
    // same path, new bytes: drop the old picture from the image cache
    await FileImage(target).evict();
    _avatar = target;
    notifyListeners();
    await _prefs.setString(avatarKey, _avatarName);
  }

  Future<void> removeAvatar() async {
    final file = _avatar;
    _avatar = null;
    notifyListeners();
    await _prefs.remove(avatarKey);
    if (file != null && await file.exists()) {
      await FileImage(file).evict();
      await file.delete();
    }
  }
}
