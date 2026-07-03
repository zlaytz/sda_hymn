import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sda_hymn/screens/splash_screen.dart';
import 'theme_controller.dart';
import 'screens/homepage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final themeController = ThemeController();
  await themeController.loadTheme();

  runApp(MyApp(themeController: themeController));
}

class MyApp extends StatelessWidget {
  final ThemeController themeController;

  const MyApp({super.key, required this.themeController});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: themeController,
      child: Consumer<ThemeController>(
        builder: (context, theme, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,

            theme: ThemeData.light().copyWith(
              scaffoldBackgroundColor: const Color(0xFFF4F6F9),
              cardColor: Colors.white,
              colorScheme: const ColorScheme.light(primary: Color(0xFF1565C0)),
            ),

            darkTheme: ThemeData.dark().copyWith(
              scaffoldBackgroundColor: const Color(0xFF121212),
              cardColor: const Color(0xFF1E1E1E),
              colorScheme: const ColorScheme.dark(primary: Color(0xFF42A5F5)),
            ),

            themeMode: theme.themeMode,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
