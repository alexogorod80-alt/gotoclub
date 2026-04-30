import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'providers/app_provider.dart';
import 'theme/app_theme.dart';
import 'theme/app_colors.dart';
import 'screens/home_page.dart';
import 'screens/auth_page.dart';
import 'screens/admin_page.dart';
import 'screens/waiter_page.dart';
import 'screens/visitor_page.dart';
import 'screens/main_shell.dart';
import 'screens/qr_menu_page.dart';

const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (_supabaseUrl.isEmpty || _supabaseAnonKey.isEmpty) {
    throw StateError(
      'SUPABASE_URL and SUPABASE_ANON_KEY must be provided via --dart-define '
      'or --dart-define-from-file=.env. See .env.example.',
    );
  }

  await Supabase.initialize(
    url: _supabaseUrl,
    anonKey: _supabaseAnonKey,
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
      theme: AppTheme.darkTheme,
      onGenerateRoute: (settings) {
        if (settings.name != null && settings.name!.startsWith('/menu/')) {
          final clubId = settings.name!.replaceFirst('/menu/', '');
          return MaterialPageRoute(builder: (_) => QrMenuPage(clubId: clubId));
        }
        return null;
      },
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
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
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
        backgroundColor: AppColors.background,
        body: Center(
            child: Text("Загрузка профиля...",
                style: TextStyle(color: Colors.white))),
      );
    }

    // 3. Role-based routing
    final role = provider.currentUserProfile!.role;
    debugPrint("DEBUG: Current role is $role");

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
