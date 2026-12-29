import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:gestfin_frontend/providers/index.dart';
import 'package:gestfin_frontend/router/index.dart';
import 'package:gestfin_frontend/services/session.dart';
import 'package:gestfin_frontend/utils/app_colors.dart';
import 'package:provider/provider.dart';

const SystemUiOverlayStyle gestFinOverlayStyle = SystemUiOverlayStyle(
  statusBarColor: AppColors.primary,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: AppColors.primary,
  systemNavigationBarIconBrightness: Brightness.light,
  systemNavigationBarDividerColor: Colors.transparent,
  systemNavigationBarContrastEnforced: false,
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(gestFinOverlayStyle);
  usePathUrlStrategy();
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppState(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isLoggedIn = false;
  String? username = '';
  late AppState appState;

  @override
  void initState() {
    appState = Provider.of<AppState>(context, listen: false);
    loadSession();
    super.initState();
  }

  Future<void> loadSession() async {
    isLoggedIn = await Session.isLoggedIn();
    username = await Session.getUsername();
    appState.setUsername(username ?? '');
    appState.setIsLoggedIn(isLoggedIn);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'GestFin',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.yellowGold,
          primary: AppColors.primary,
        ),
        scaffoldBackgroundColor: AppColors.whiteSmoke,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.whiteSmoke,
          systemOverlayStyle: gestFinOverlayStyle,
        ),
        useMaterial3: true,
      ),
      builder: (context, child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: gestFinOverlayStyle,
          child: child ?? const SizedBox.shrink(),
        );
      },
      routerConfig: router,
    );
  }
}
