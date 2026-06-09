import 'package:bodytech/core/error/exceptions.dart';
import 'package:bodytech/core/error/failures.dart';
import 'package:bodytech/data/datasources/local/auth_local_datasource.dart';
import 'package:bodytech/domain/entities/user_session.dart';
import 'package:bodytech/domain/repositories/auth_repository.dart';
import 'package:bodytech/services/auth_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthService authService,
    required AuthLocalDataSource localDataSource,
  })  : _authService = authService,
        _localDataSource = localDataSource;

  final AuthService _authService;
  final AuthLocalDataSource _localDataSource;

  @override
  Future<UserSession> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final session = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      await _localDataSource.saveSession(session);
      return session;
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Future<UserSession> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final session = await _authService.signUpWithEmail(
        email: email,
        password: password,
      );
      await _localDataSource.saveSession(session);
      return session;
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    }
  }

  @override
  Future<void> signOut() async {
    await _authService.signOut();
    await _localDataSource.clearSession();
  }

  @override
  Future<bool> hasActiveSession() async {
    final cached = await _localDataSource.getSession();
    final firebaseUser = _authService.currentUser;
    return cached != null && firebaseUser != null;
  }

  @override
  Future<UserSession?> getCachedSession() {
    return _localDataSource.getSession();
  }
}
