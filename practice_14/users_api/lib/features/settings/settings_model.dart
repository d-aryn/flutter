import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings live in shared_preferences. The initial values are read in
/// main() before runApp and handed in here — so the first frame is right.
class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    this._city,
    this._email,
    this._devHost,
  });

  static const darkKey = 'darkMode';
  static const cityKey = 'cityFilter';
  static const emailKey = 'lastEmail';
  static const devHostKey = 'devApiHost';

  final SharedPreferencesAsync _prefs;

  bool _dark;
  String? _city;
  String? _email;
  String? _devHost;

  bool get dark => _dark;
  String? get city => _city;

  /// The last email that signed in — pre-fills the login form, gives the
  /// avatar its initial. An email is not a secret; the token is.
  String? get email => _email;

  /// Debug builds only: a host picked at runtime by a tester, read once in
  /// main() when the ApiClient is built — so it applies after a restart.
  /// null = the host baked in at build time (Env.host).
  String? get devHost => _devHost;

  /// The screen first, the disk second: it must not wait for the write.
  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners();
    await _prefs.setBool(darkKey, v);
  }

  /// null = all cities: the key is removed, not stored as "".
  Future<void> setCity(String? c) async {
    _city = c;
    notifyListeners();
    if (c == null) {
      await _prefs.remove(cityKey);
    } else {
      await _prefs.setString(cityKey, c);
    }
  }

  Future<void> setEmail(String e) async {
    _email = e;
    notifyListeners();
    await _prefs.setString(emailKey, e);
  }

  Future<void> setDevHost(String? host) async {
    _devHost = host;
    notifyListeners();
    if (host == null) {
      await _prefs.remove(devHostKey);
    } else {
      await _prefs.setString(devHostKey, host);
    }
  }
}
