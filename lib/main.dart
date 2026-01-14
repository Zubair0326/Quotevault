import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:quotevault/app/modules/auth/controllers/auth_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/bindings/initial_binding.dart';
import 'app/core/theme/app_theme.dart';
import 'app/services/notification_service.dart';
import 'app/services/storage_service.dart';
import 'app/services/theme_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Timezone (Sync/Fast)
  tz.initializeTimeZones();

  // 2. Storage (Fast local IO)
  await Get.putAsync(() => StorageService().init());

  // 3. Supabase (CRITICAL: Must be before AuthController)
  try {
    await Supabase.initialize(
      url: 'https://jpnjcgvurqecwsjnsxrx.supabase.co',
      anonKey: 'sb_publishable_rqvVSIWrC6KY7QvU6O7z8A_GXSJJSLD',
    ).timeout(const Duration(seconds: 10));
  } catch (e) {
    print("Supabase Init Error: $e");
  }

  // 4. Notifications (Now safe because we removed the permission await)
  await Get.putAsync(() => NotificationService().init());

  // 5. Auth and Theme
  Get.put(ThemeService());
  Get.put<AuthController>(AuthController(), permanent: true);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'QuoteVault',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: Get.find<ThemeService>().themeMode,
      initialBinding: InitialBinding(),
      initialRoute: AppRoutes.SIGNUP,
      getPages: AppPages.pages,
    );
  }
}