import 'package:flutter/material.dart';
import 'package:mivo/feature/provider/app_provider.dart';
import 'package:mivo/feature/screen/admin_login_screen.dart';
import 'package:mivo/feature/screen/mobile_screen.dart';
import 'package:mivo/feature/supabase_data/s_auth.dart';
import 'package:provider/provider.dart';

/// The admin app's first screen: loads the data, then settings or sign-in.
class InitScreen extends StatefulWidget {
  const InitScreen({super.key});

  @override
  State<InitScreen> createState() => _InitScreenState();
}

class _InitScreenState extends State<InitScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Whatever happens during startup, always move on to the next screen
      // instead of leaving the visitor on an endless loading spinner.
      try {
        await context.read<AppProvider>().initializeApp();
      } catch (e) {
        debugPrint('initializeApp failed: $e');
      }

      if (!mounted) return;

      final Widget next = SupabaseAuth.instance.isAdminSignedIn
          ? const QrCreate()
          : const AdminLoginScreen();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => next),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
