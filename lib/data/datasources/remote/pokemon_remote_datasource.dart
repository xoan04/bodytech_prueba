import 'package:bodytech/core/constants/api_constants.dart';
import 'package:bodytech/core/error/exceptions.dart';
import 'package:bodytech/data/models/pokemon_detail_model.dart';
import 'package:bodytech/data/models/pokemon_list_item_model.dart';
import 'package:dio/dio.dart';

abstract class PokemonRemoteDataSource {
  Future<List<PokemonListItemModel>> fetchPokemonList();

  Future<List<PokemonListItemModel>> enrichListItemsWithTypes(
    List<PokemonListItemModel> items,
  );

  Future<PokemonDetailModel> fetchPokemonDetail(int id);
}

class PokemonRemoteDataSourceImpl implements PokemonRemoteDataSource {
  PokemonRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<PokemonListItemModel>> fetchPokemonList() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.pokemonList,
        queryParameters: {'limit': ApiConstants.defaultLimit},
      );
      final results = response.data?['results'] as List<dynamic>? ?? [];
      final list = results
          .map(
            (item) => PokemonListItemModel.fromApiJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList();

      return list;
    } on DioException catch (e) {
      throw ServerException(_mapDioError(e));
    }
  }

  @override
  Future<List<PokemonListItemModel>> enrichListItemsWithTypes(
    List<PokemonListItemModel> items,
  ) async {
    if (items.isEmpty) return const [];

    try {
      return Future.wait(items.map(_enrichWithTypes));
    } on DioException catch (e) {
      throw ServerException(_mapDioError(e));
    }
  }

  Future<PokemonListItemModel> _enrichWithTypes(
    PokemonListItemModel item,
  ) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '${ApiConstants.pokemonList}/${item.id}',
      );
      final typesRaw = response.data?['types'] as List<dynamic>? ?? [];
      final types = typesRaw
          .map((entry) => (entry as Map<String, dynamic>)['type']
              as Map<String, dynamic>)
          .map((type) => type['name'] as String)
          .toList(growable: false);

      return item.copyWithTypes(types);
    } on DioException {
      return item;
    }
  }

  @override
  Future<PokemonDetailModel> fetchPokemonDetail(int id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '${ApiConstants.pokemonList}/$id',
      );
      final detail = PokemonDetailModel.fromApiJson(response.data!);
      final enrichedMoves = await _enrichMovesWithDetails(
        detail.moves.cast<PokemonMoveModel>(),
      );
      return detail.copyWithMoves(enrichedMoves);
    } on DioException catch (e) {
      throw ServerException(_mapDioError(e));
    }
  }

  Future<List<PokemonMoveModel>> _enrichMovesWithDetails(
    List<PokemonMoveModel> moves,
  ) async {
    return Future.wait(
      moves.map((move) async {
        if (move.moveApiUrl == null) return move;
        try {
          final moveId = move.moveApiUrl!
              .split('/')
              .where((segment) => segment.isNotEmpty)
              .last;
          final response =
              await _dio.get<Map<String, dynamic>>('/move/$moveId');
          return PokemonMoveModel.fromMoveApiJson(response.data!, base: move);
        } on DioException {
          return move;
        }
      }),
    );
  }

  String _mapDioError(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return 'No se pudo conectar con el servidor';
    }
    return e.message ?? 'Error al consultar la API';
  }
}
