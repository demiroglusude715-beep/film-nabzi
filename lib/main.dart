// Film Nabzı – İngilizce + Türkçe film yorumu duygu analizi (cihaz üstü, internetsiz)
// Derin Öğrenme Final Projesi · Sude Demiroğlu

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'screens/home_shell.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final state = AppState();
  state.init();
  runApp(FilmNabziApp(state: state));
}

class FilmNabziApp extends StatelessWidget {
  const FilmNabziApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'Film Nabzı',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: state.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 600),
            child: state.ready
                ? const HomeShell(key: ValueKey('ana'))
                : SplashScreen(key: const ValueKey('acilis'), error: state.loadError),
          ),
        ),
      ),
    );
  }
}
