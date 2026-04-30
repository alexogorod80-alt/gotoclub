import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wttp/main.dart';
import 'package:wttp/providers/app_provider.dart';

class _OfflineAppProvider extends AppProvider {
  @override
  Future<void> loadInitialData() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://example.supabase.co',
      anonKey: 'test-anon-key',
    );
  });

  testWidgets(
      'App starts, shows loading indicator, then routes to AuthPage when signed out',
      (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>(
        create: (_) => _OfflineAppProvider(),
        child: const MyApp(),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('Watch The Party'), findsOneWidget);
    expect(find.text('С возвращением!'), findsOneWidget);
  });
}
