<<<<<<< HEAD
import 'package:material_ui/material_ui.dart';
import 'app_theme.dart'; // Import tema yang baru dibuat
import 'splash_screen.dart'; // Splash screen
=======
import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'splash_screen.dart';
>>>>>>> front-end_calvin

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.instance.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSettingsScope(
      notifier: AppSettings.instance,
      child: AnimatedBuilder(
        animation: AppSettings.instance,
        builder: (context, _) {
          final palette = AppSettings.instance.palette;
          return MaterialApp(
            title: 'TaleMark',
            theme: AppTheme.themeData(palette),
            home: const SplashScreen(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
