import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kiotpro_pos/presentation/pos/pos_screen.dart';
import 'package:kiotpro_pos/presentation/auth/auth_provider.dart';
import 'package:kiotpro_pos/presentation/auth/login_screen.dart';
import 'package:kiotpro_pos/presentation/profile/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await Supabase.initialize(
    url: 'https://yajidclwujxjckzedwlf.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InlhamlkY2x3dWp4amNremVkd2xmIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3OTM0MjAxMiwiZXhwIjoyMDk0OTE4MDEyfQ.F1k_GNdY-mly9WIPZGlHngNf50ZQ3TIA1IYlv1FDauw',
  );
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(
    const ProviderScope(
      child: KiotProPOSApp(),
    ),
  );
}

class KiotProPOSApp extends ConsumerWidget {
  const KiotProPOSApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);

    if (authState.isLoading) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      title: 'KiotPro POS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0070D2),
          brightness: Brightness.light,
        ),
        fontFamily: 'Inter',
      ),
      builder: (context, child) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child!,
        );
      },
      home: _getHomeScreen(authState, ref),
    );
  }

  Widget _getHomeScreen(dynamic authState, WidgetRef ref) {
    if (!authState.isAuthenticated) {
      return const LoginScreen();
    }

    if (authState.isNewUser) {
      return const ProfileScreen();
    }

    return const POSScreen();
  }
}
