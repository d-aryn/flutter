import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The profile photo: a copy in Documents and its FILE NAME in
/// shared_preferences. Never the absolute path (the iOS container moves
/// between installs) and never Temporary (the OS may empty it).
class ProfileModel extends ChangeNotifier {
  ProfileModel(this._prefs, this._documents, {this._avatar});

  static const avatarKey = 'avatarFile';
  static const _avatarName = 'avatar.jpg';

  final SharedPreferencesAsync _prefs;
  final Directory _documents;
  File? _avatar;

  File? get avatar => _avatar;

  /// Read in main() before runApp.
  static Future<File?> readAvatar(
    SharedPreferencesAsync prefs,
    Directory documents,
  ) async {
    final name = await prefs.getString(avatarKey);
    if (name == null) return null;
    final file = File('${documents.path}${Platform.pathSeparator}$name');
    return await file.exists() ? file : null;
  }

  /// Copies the picked image (image_picker leaves it in a cache dir).
  Future<void> setAvatar(String pickedPath) async {
    final target = File(
      '${_documents.path}${Platform.pathSeparator}$_avatarName',
    );
    await File(pickedPath).copy(target.path);
    await FileImage(target).evict(); // same path, new bytes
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
