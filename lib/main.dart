import 'package:bodytech/bindings/initial_binding.dart';
import 'package:bodytech/core/theme/app_theme.dart';
import 'package:bodytech/firebase_options.dart';
import 'package:bodytech/routes/app_pages.dart';
import 'package:bodytech/services/hive_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await HiveService.init();

  runApp(const BodyTechApp());
}

class BodyTechApp extends StatelessWidget {
  const BodyTechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'BodyTech Pokédex',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: InitialBinding(),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
    );
  }
}
