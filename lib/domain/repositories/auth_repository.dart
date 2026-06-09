import 'package:bodytech/domain/entities/user_session.dart';

abstract class AuthRepository {
  Future<UserSession> signIn({
    required String email,
    required String password,
  });

  Future<UserSession> signUp({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<bool> hasActiveSession();

  Future<UserSession?> getCachedSession();
}
