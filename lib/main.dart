import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/roster_screen.dart';
import 'services/character_storage.dart';
import 'theme/mah_oc_theme.dart';
import 'widgets/twist_splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // True full-screen immersive sticky mode
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: MahOcTheme.bg,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize offline storage
  await CharacterStorage.init();

  runApp(const MahOCApp());
}

class MahOCApp extends StatelessWidget {
  const MahOCApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mah OC',
      debugShowCheckedModeBanner: false,
      theme: MahOcTheme.buildTheme(),
      home: const Tw1sTSplashScreen(
        logoAssetPath: 'assets/Tw1sT Logo.png',
        nextScreen: RosterScreen(),
      ),
    );
  }
}
