import 'package:bodytech/core/constants/api_constants.dart';
import 'package:bodytech/core/error/exceptions.dart';
import 'package:bodytech/data/models/pokemon_detail_model.dart';
import 'package:bodytech/data/models/pokemon_list_item_model.dart';
import 'package:dio/dio.dart';

abstract class PokemonRemoteDataSource {
  Future<List<PokemonListItemModel>> fetchPokemonList();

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
      return results
          .map(
            (item) => PokemonListItemModel.fromApiJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList();
    } on DioException catch (e) {
      throw ServerException(_mapDioError(e));
    }
  }

  @override
  Future<PokemonDetailModel> fetchPokemonDetail(int id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '${ApiConstants.pokemonList}/$id',
      );
      return PokemonDetailModel.fromApiJson(response.data!);
    } on DioException catch (e) {
      throw ServerException(_mapDioError(e));
    }
  }

  String _mapDioError(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return 'No se pudo conectar con el servidor';
    }
    return e.message ?? 'Error al consultar la API';
  }
}
