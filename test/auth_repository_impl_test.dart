import 'package:bodytech/core/error/exceptions.dart';
import 'package:bodytech/core/error/failures.dart';
import 'package:bodytech/data/datasources/local/auth_local_datasource.dart';
import 'package:bodytech/data/models/user_session_model.dart';
import 'package:bodytech/data/repositories/auth_repository_impl.dart';
import 'package:bodytech/services/auth_service.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/fixtures.dart';

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

class ThrowingAuthService extends AuthService {
  ThrowingAuthService({required this.error})
      : super(MockFirebaseAuth(signedIn: false));

  final AuthException error;

  @override
  Future<UserSessionModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    throw error;
  }
}

void main() {
  late MockAuthLocalDataSource localDataSource;
  late AuthRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(testSession);
  });

  setUp(() {
    localDataSource = MockAuthLocalDataSource();
  });

  group('signIn', () {
    test('guarda sesión en Hive cuando Firebase autentica', () async {
      final mockAuth = MockFirebaseAuth(
        mockUser: MockUser(
          uid: testSession.uid,
          email: testSession.email,
        ),
        signedIn: false,
      );
      repository = AuthRepositoryImpl(
        authService: AuthService(mockAuth),
        localDataSource: localDataSource,
      );

      when(
        () => localDataSource.saveSession(any()),
      ).thenAnswer((_) async {});

      final result = await repository.signIn(
        email: testSession.email,
        password: '123456',
      );

      expect(result.uid, testSession.uid);
      expect(result.email, testSession.email);
      verify(() => localDataSource.saveSession(any())).called(1);
    });

    test('lanza AuthFailure cuando Firebase rechaza credenciales', () async {
      repository = AuthRepositoryImpl(
        authService: ThrowingAuthService(
          error: AuthException('Contraseña incorrecta'),
        ),
        localDataSource: localDataSource,
      );

      expect(
        () => repository.signIn(
          email: 'wrong@pokemon.com',
          password: 'badpass',
        ),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.message,
            'message',
            'Contraseña incorrecta',
          ),
        ),
      );
      verifyNever(() => localDataSource.saveSession(any()));
    });
  });

  group('signUp', () {
    test('registra usuario y persiste sesión local', () async {
      final mockAuth = MockFirebaseAuth(signedIn: false);
      repository = AuthRepositoryImpl(
        authService: AuthService(mockAuth),
        localDataSource: localDataSource,
      );

      when(() => localDataSource.saveSession(any())).thenAnswer((_) async {});

      final result = await repository.signUp(
        email: 'misty@pokemon.com',
        password: '123456',
      );

      expect(result.email, 'misty@pokemon.com');
      verify(() => localDataSource.saveSession(any())).called(1);
    });
  });

  group('signOut', () {
    test('cierra sesión en Firebase y limpia Hive', () async {
      final mockAuth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: testSession.uid, email: testSession.email),
      );
      repository = AuthRepositoryImpl(
        authService: AuthService(mockAuth),
        localDataSource: localDataSource,
      );

      when(() => localDataSource.clearSession()).thenAnswer((_) async {});

      await repository.signOut();

      expect(mockAuth.currentUser, isNull);
      verify(() => localDataSource.clearSession()).called(1);
    });
  });

  group('hasActiveSession', () {
    test('retorna true cuando hay sesión en Hive y Firebase', () async {
      final mockAuth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: testSession.uid, email: testSession.email),
      );
      repository = AuthRepositoryImpl(
        authService: AuthService(mockAuth),
        localDataSource: localDataSource,
      );

      when(() => localDataSource.getSession())
          .thenAnswer((_) async => testSession);

      final result = await repository.hasActiveSession();

      expect(result, isTrue);
    });

    test('retorna false cuando no hay sesión en Hive', () async {
      final mockAuth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: testSession.uid, email: testSession.email),
      );
      repository = AuthRepositoryImpl(
        authService: AuthService(mockAuth),
        localDataSource: localDataSource,
      );

      when(() => localDataSource.getSession()).thenAnswer((_) async => null);

      final result = await repository.hasActiveSession();

      expect(result, isFalse);
    });

    test('retorna false cuando Firebase no tiene usuario activo', () async {
      final mockAuth = MockFirebaseAuth(signedIn: false);
      repository = AuthRepositoryImpl(
        authService: AuthService(mockAuth),
        localDataSource: localDataSource,
      );

      when(() => localDataSource.getSession())
          .thenAnswer((_) async => testSession);

      final result = await repository.hasActiveSession();

      expect(result, isFalse);
    });
  });

  group('getCachedSession', () {
    test('delega lectura al datasource local', () async {
      final mockAuth = MockFirebaseAuth(signedIn: false);
      repository = AuthRepositoryImpl(
        authService: AuthService(mockAuth),
        localDataSource: localDataSource,
      );

      when(() => localDataSource.getSession())
          .thenAnswer((_) async => testSession);

      final result = await repository.getCachedSession();

      expect(result, testSession);
    });
  });
}
