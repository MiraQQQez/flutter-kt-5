import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'user_profile.dart';

abstract interface class UserSessionStorage {
  Future<UserSession> readSession();

  Future<void> saveSession(UserSession session);
}

class SharedPreferencesUserSessionStorage implements UserSessionStorage {
  SharedPreferencesUserSessionStorage(this._preferences);

  static const String _isAuthorizedKey = 'is_authorized';
  static const String _profileKey = 'user_profile';

  final SharedPreferences _preferences;

  @override
  Future<UserSession> readSession() async {
    final bool isAuthorized = _preferences.getBool(_isAuthorizedKey) ?? false;
    final String? profileJson = _preferences.getString(_profileKey);

    if (profileJson == null) {
      return UserSession(isAuthorized: isAuthorized);
    }

    final Map<String, dynamic> data =
        jsonDecode(profileJson) as Map<String, dynamic>;

    return UserSession(
      isAuthorized: isAuthorized,
      profile: UserProfile.fromJson(data),
    );
  }

  @override
  Future<void> saveSession(UserSession session) async {
    await _preferences.setBool(_isAuthorizedKey, session.isAuthorized);

    final UserProfile? profile = session.profile;
    if (profile == null) {
      await _preferences.remove(_profileKey);
      return;
    }

    await _preferences.setString(_profileKey, jsonEncode(profile.toJson()));
  }
}

class InMemoryUserSessionStorage implements UserSessionStorage {
  InMemoryUserSessionStorage({
    UserSession initialSession = const UserSession(isAuthorized: false),
  }) : _session = initialSession;

  UserSession _session;

  @override
  Future<UserSession> readSession() async => _session;

  @override
  Future<void> saveSession(UserSession session) async {
    _session = session;
  }
}
