import 'package:bodytech/core/error/exceptions.dart';
import 'package:bodytech/core/error/failures.dart';
import 'package:bodytech/core/network/network_info.dart';
import 'package:bodytech/data/datasources/local/pokemon_local_datasource.dart';
import 'package:bodytech/data/datasources/remote/pokemon_remote_datasource.dart';
import 'package:bodytech/data/models/pokemon_detail_model.dart';
import 'package:bodytech/data/repositories/pokemon_repository_impl.dart';
import 'package:bodytech/data/models/pokemon_list_item_model.dart';
import 'helpers/fixtures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPokemonRemoteDataSource extends Mock
    implements PokemonRemoteDataSource {}

class MockPokemonLocalDataSource extends Mock
    implements PokemonLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late MockPokemonRemoteDataSource remote;
  late MockPokemonLocalDataSource local;
  late MockNetworkInfo networkInfo;
  late PokemonRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(testPokemonDetail);
  });

  setUp(() {
    remote = MockPokemonRemoteDataSource();
    local = MockPokemonLocalDataSource();
    networkInfo = MockNetworkInfo();
    repository = PokemonRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
      networkInfo: networkInfo,
    );
  });

  group('getPokemonList', () {
    test('online sin cache guarda listado y retorna datos remotos', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remote.fetchPokemonList()).thenAnswer((_) async => testPokemonList);
      when(() => local.hasListCache()).thenAnswer((_) async => false);
      when(() => local.cacheList(testPokemonList)).thenAnswer((_) async {});

      final result = await repository.getPokemonList();

      expect(result, testPokemonList);
      verify(() => local.cacheList(testPokemonList)).called(1);
    });

    test('online con cache no vuelve a guardar', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remote.fetchPokemonList()).thenAnswer((_) async => testPokemonList);
      when(() => local.hasListCache()).thenAnswer((_) async => true);
      when(() => local.getCachedList()).thenAnswer((_) async => testPokemonList);

      await repository.getPokemonList();

      verifyNever(() => local.cacheList(any()));
    });

    test('online migra cache antigua sin tipos', () async {
      const legacyList = [
        PokemonListItemModel(
          id: 1,
          name: 'bulbasaur',
          imageUrl: 'https://example.com/1.png',
        ),
      ];

      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remote.fetchPokemonList()).thenAnswer((_) async => testPokemonList);
      when(() => local.hasListCache()).thenAnswer((_) async => true);
      when(() => local.getCachedList()).thenAnswer((_) async => legacyList);
      when(() => local.cacheList(testPokemonList)).thenAnswer((_) async {});

      final result = await repository.getPokemonList();

      expect(result, testPokemonList);
      verify(() => local.cacheList(testPokemonList)).called(1);
    });

    test('offline retorna datos cacheados', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);
      when(() => local.getCachedList()).thenAnswer((_) async => testPokemonList);

      final result = await repository.getPokemonList();

      expect(result, testPokemonList);
      verifyNever(() => remote.fetchPokemonList());
    });

    test('offline sin cache lanza NetworkFailure', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);
      when(() => local.getCachedList()).thenThrow(CacheException('vacío'));

      expect(
        () => repository.getPokemonList(),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('online con error de servidor usa cache como fallback', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remote.fetchPokemonList()).thenThrow(ServerException('error'));
      when(() => local.getCachedList()).thenAnswer((_) async => testPokemonList);

      final result = await repository.getPokemonList();

      expect(result, testPokemonList);
    });
  });

  group('enrichListItemsWithTypes', () {
    test('online enriquece items con tipos', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remote.enrichListItemsWithTypes(any()))
          .thenAnswer((_) async => testPokemonList);

      final result = await repository.enrichListItemsWithTypes(
        const [
          PokemonListItemModel(
            id: 1,
            name: 'bulbasaur',
            imageUrl: 'https://example.com/1.png',
          ),
        ],
      );

      expect(result, testPokemonList);
    });

    test('offline retorna items sin modificar', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);

      const basic = [
        PokemonListItemModel(
          id: 1,
          name: 'bulbasaur',
          imageUrl: 'https://example.com/1.png',
        ),
      ];

      final result = await repository.enrichListItemsWithTypes(basic);

      expect(result, basic);
      verifyNever(() => remote.enrichListItemsWithTypes(any()));
    });
  });

  group('getPokemonDetail', () {
    test('online sin cache guarda detalle y lo retorna', () async {
      when(() => local.getCachedDetail(25)).thenAnswer((_) async => null);
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remote.fetchPokemonDetail(25))
          .thenAnswer((_) async => testPokemonDetail);
      when(() => local.cacheDetail(testPokemonDetail)).thenAnswer((_) async {});

      final result = await repository.getPokemonDetail(25);

      expect(result, testPokemonDetail);
      verify(() => local.cacheDetail(testPokemonDetail)).called(1);
    });

    test('online con cache no vuelve a hacer fetch', () async {
      when(() => local.getCachedDetail(25))
          .thenAnswer((_) async => testPokemonDetail);

      final result = await repository.getPokemonDetail(25);

      expect(result, testPokemonDetail);
      verifyNever(() => networkInfo.isConnected);
      verifyNever(() => remote.fetchPokemonDetail(any()));
      verifyNever(() => local.cacheDetail(testPokemonDetail));
    });

    test('offline retorna detalle cacheado', () async {
      when(() => local.getCachedDetail(25))
          .thenAnswer((_) async => testPokemonDetail);

      final result = await repository.getPokemonDetail(25);

      expect(result, testPokemonDetail);
      verifyNever(() => networkInfo.isConnected);
      verifyNever(() => remote.fetchPokemonDetail(any()));
    });

    test('offline sin detalle cacheado lanza NetworkFailure', () async {
      when(() => local.getCachedDetail(25)).thenAnswer((_) async => null);
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);

      expect(
        () => repository.getPokemonDetail(25),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('online sin cache con error de servidor lanza ServerFailure', () async {
      when(() => local.getCachedDetail(25)).thenAnswer((_) async => null);
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remote.fetchPokemonDetail(25))
          .thenThrow(ServerException('error'));

      expect(
        () => repository.getPokemonDetail(25),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
