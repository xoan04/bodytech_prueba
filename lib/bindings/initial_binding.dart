import 'package:bodytech/data/datasources/local/auth_local_datasource.dart';
import 'package:bodytech/data/datasources/local/pokemon_local_datasource.dart';
import 'package:bodytech/data/datasources/remote/pokemon_remote_datasource.dart';
import 'package:bodytech/data/repositories/auth_repository_impl.dart';
import 'package:bodytech/data/repositories/pokemon_repository_impl.dart';
import 'package:bodytech/domain/repositories/auth_repository.dart';
import 'package:bodytech/domain/repositories/pokemon_repository.dart';
import 'package:bodytech/core/network/network_info.dart';
import 'package:bodytech/services/auth_service.dart';
import 'package:bodytech/services/dio_client.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<Connectivity>(Connectivity(), permanent: true);
    Get.put<NetworkInfo>(
      NetworkInfoImpl(Get.find<Connectivity>()),
      permanent: true,
    );
    Get.put<Dio>(createDioClient(), permanent: true);
    Get.put<AuthService>(
      AuthService(FirebaseAuth.instance),
      permanent: true,
    );
    Get.put<AuthLocalDataSource>(
      AuthLocalDataSourceImpl(),
      permanent: true,
    );
    Get.put<PokemonLocalDataSource>(
      PokemonLocalDataSourceImpl(),
      permanent: true,
    );
    Get.put<PokemonRemoteDataSource>(
      PokemonRemoteDataSourceImpl(Get.find<Dio>()),
      permanent: true,
    );
    Get.put<AuthRepository>(
      AuthRepositoryImpl(
        authService: Get.find<AuthService>(),
        localDataSource: Get.find<AuthLocalDataSource>(),
      ),
      permanent: true,
    );
    Get.put<PokemonRepository>(
      PokemonRepositoryImpl(
        remoteDataSource: Get.find<PokemonRemoteDataSource>(),
        localDataSource: Get.find<PokemonLocalDataSource>(),
        networkInfo: Get.find<NetworkInfo>(),
      ),
      permanent: true,
    );
  }
}
