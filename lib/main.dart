import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/database/app_database.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_router.dart';
import 'core/l10n/app_localizations.dart';
import 'controllers/auth_controller.dart';
import 'controllers/customer_controller.dart';
import 'controllers/transaction_controller.dart';
import 'controllers/report_controller.dart';
import 'controllers/reminder_controller.dart';
import 'controllers/settings_controller.dart';
import 'controllers/connectivity_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Run orientation lock and status bar config in parallel with prefs/db init
  // so they don't block the first frame.
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  final results = await Future.wait([
    SharedPreferences.getInstance(),
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
  ]);

  final prefs = results[0] as SharedPreferences;
  final db = AppDatabase();

  runApp(
    MultiProvider(
      providers: [
        Provider<AppDatabase>(create: (_) => db),
        ChangeNotifierProvider(create: (_) => SettingsController(prefs)),
        ChangeNotifierProvider(create: (_) => ConnectivityController()),
        ChangeNotifierProvider(create: (ctx) => AuthController(prefs, ctx.read<AppDatabase>())),
        ChangeNotifierProvider(
            create: (ctx) => CustomerController(ctx.read<AppDatabase>())),
        ChangeNotifierProvider(
            create: (ctx) => TransactionController(ctx.read<AppDatabase>())),
        ChangeNotifierProvider(
            create: (ctx) => ReportController(ctx.read<AppDatabase>())),
        ChangeNotifierProvider(
            create: (ctx) => ReminderController(ctx.read<AppDatabase>())),
      ],
      child: const KhattaApp(),
    ),
  );
}

class KhattaApp extends StatelessWidget {
  const KhattaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    return MaterialApp(
      title: 'Khatta',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: const [
        Locale('en'),
        Locale('ur'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: AppRouter.splash,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
