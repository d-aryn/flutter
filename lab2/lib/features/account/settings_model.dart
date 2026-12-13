import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../catalogue/book_subject.dart';

/// Dark mode and the default subject, in shared_preferences. Read in main()
/// before runApp ([SettingsModel.load]) — the first frame has the right theme.
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs, {required this._dark, required this._subject});

  static const darkKey = 'darkMode';
  static const subjectKey = 'defaultSubject';

  final SharedPreferencesAsync _prefs;
  bool _dark;
  BookSubject _subject;

  bool get dark => _dark;
  BookSubject get subject => _subject;

  static Future<SettingsModel> load(SharedPreferencesAsync prefs) async =>
      SettingsModel(
        prefs,
        dark: await prefs.getBool(darkKey) ?? false,
        subject: BookSubject.fromName(await prefs.getString(subjectKey)),
      );

  /// The screen first, the disk second.
  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners();
    await _prefs.setBool(darkKey, v);
  }

  Future<void> setSubject(BookSubject s) async {
    _subject = s;
    notifyListeners();
    await _prefs.setString(subjectKey, s.name);
  }
}
