import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mivo/core/app/app_keys.dart';
import 'package:mivo/core/app/app_theme.dart';
import 'package:mivo/core/design/mivo_theme.dart';
import 'package:mivo/feature/provider/ai_provider.dart';
import 'package:mivo/feature/provider/app_provider.dart';
import 'package:mivo/feature/screen/init_screen.dart';
import 'package:mivo/feature/supabase_data/s_config.dart';
import 'package:mivo/website/website_screen.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MivoAiProvider()),
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      // Web = the public website. Mobile = the admin app, behind sign-in.
      child: kIsWeb ? const _Website() : const _AdminApp(),
    );
  }
}

/// Opens straight away; its data loads in the background.
class _Website extends StatelessWidget {
  const _Website();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Mahmoud Reda · Flutter developer',
      theme: MivoTheme.dark,
      home: const WebsiteScreen(),
    );
  }
}

class _AdminApp extends StatelessWidget {
  const _AdminApp();

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(414, 896),
      builder: (context, child) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          title: 'Mivo admin',
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          home: const InitScreen(),
        );
      },
    );
  }
}
