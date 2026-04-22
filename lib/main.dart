import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'providers/app_provider.dart';
import 'screens/home_page.dart';
import 'screens/auth_page.dart';
import 'screens/admin_page.dart';
import 'screens/waiter_page.dart';
import 'screens/visitor_page.dart';
import 'screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://oawtartmkecoboyjcmqb.supabase.co',
    anonKey: 'sb_publishable_9ZoVxCDiuhss7rEAo92BXg_ytz161sb',
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Watch The Party',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        primaryColor: Colors.purpleAccent,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      home: const AppInitializer(),
    );
  }
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAppData();
  }

  Future<void> _loadAppData() async {
    final provider = context.read<AppProvider>();
    await provider.loadInitialData();
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.purpleAccent,
          ),
        ),
      );
    }

    final provider = context.watch<AppProvider>();

    // 1. If not authenticated, show Auth Page
    if (!provider.isAuthenticated) {
      return const AuthPage();
    }

    // 2. If authenticated but profile not loaded yet
    if (provider.currentUserProfile == null) {
      return const Scaffold(
        body: Center(child: Text("Загрузка профиля...", style: TextStyle(color: Colors.white))),
      );
    }

    // 3. Role-based routing
    final role = provider.currentUserProfile!.role;
    print("DEBUG: Current role is $role");

    Widget home;
    switch (role) {
      case 'admin':
        home = const AdminPage();
        break;
      case 'waiter':
        home = const WaiterPage();
        break;
      case 'visitor':
      default:
        home = const VisitorPage();
    }
    return MainShell(home: home);
  }
}
