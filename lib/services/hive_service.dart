import 'package:bodytech/core/constants/hive_constants.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(HiveConstants.sessionBox);
    await Hive.openBox(HiveConstants.pokemonBox);
  }
}
