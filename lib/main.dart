import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'firebase_options.dart';
import 'services/app_data.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (c) => AppData(c.read<AuthService>())),
      ],
      child: const DeskFitApp(),
    ),
  );
}

class DeskFitApp extends StatefulWidget {
  const DeskFitApp({super.key});
  @override
  State<DeskFitApp> createState() => _DeskFitAppState();
}

class _DeskFitAppState extends State<DeskFitApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = buildRouter(context.read<AuthService>());
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppData>().settings;
    return MaterialApp.router(
      title: 'DeskFit',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(highContrast: s.highContrast),
      darkTheme: buildTheme(
        brightness: Brightness.dark,
        highContrast: s.highContrast,
      ),
      themeMode: s.themeMode,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            disableAnimations: s.reduceMotion || mq.disableAnimations,
            textScaler: s.followTextSize ? mq.textScaler : TextScaler.noScaling,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      routerConfig: _router,
    );
  }
}
