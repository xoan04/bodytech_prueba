import 'package:bodytech/core/constants/hive_constants.dart';
import 'package:bodytech/data/models/user_session_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

abstract class AuthLocalDataSource {
  Future<void> saveSession(UserSessionModel session);

  Future<UserSessionModel?> getSession();

  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  Box<dynamic> get _box => Hive.box(HiveConstants.sessionBox);

  @override
  Future<void> saveSession(UserSessionModel session) async {
    await _box.put(HiveConstants.sessionKey, session.toJson());
  }

  @override
  Future<UserSessionModel?> getSession() async {
    final raw = _box.get(HiveConstants.sessionKey);
    if (raw == null) return null;
    return UserSessionModel.fromJson(Map<String, dynamic>.from(raw as Map));
  }

  @override
  Future<void> clearSession() async {
    await _box.delete(HiveConstants.sessionKey);
  }
}
