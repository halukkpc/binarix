import 'package:shared_preferences/shared_preferences.dart';

class TutorialManager {
  static const _kFirstLaunchShown = 'tutorial_first_launch_shown';

  final SharedPreferences _prefs;
  TutorialManager(this._prefs);

  bool get isFirstLaunchShown => _prefs.getBool(_kFirstLaunchShown) ?? false;
  Future<void> markFirstLaunchShown() => _prefs.setBool(_kFirstLaunchShown, true);
}
