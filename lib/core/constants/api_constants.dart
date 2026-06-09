class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://pokeapi.co/api/v2';
  static const String pokemonList = '/pokemon';
  static const int defaultLimit = 20;
  static const int homeInitialBatch = 10;
  static const int homeLoadMoreBatch = 10;
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
