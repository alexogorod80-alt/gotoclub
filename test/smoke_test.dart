import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wttp/main.dart';
import 'package:wttp/providers/app_provider.dart';

class MockAppProvider extends AppProvider {
  @override
  Future<void> loadData() async {
    // Симулируем задержку загрузки
    await Future.delayed(const Duration(milliseconds: 100));
    return;
  }

  @override
  Map<String, dynamic> getClubData(String clubName) {
    return {
      "orders": 0,
      "bookings": 0,
      "income": 0,
      "ordersList": <Map<String, dynamic>>[],
      "bookingsList": <Map<String, dynamic>>[],
      "reviews": <Map<String, dynamic>>[],
      "loadPercent": 0,
    };
  }
}

void main() {
  testWidgets('Smoke test: App starts and shows loading indicator', (WidgetTester tester) async {
    final mockProvider = MockAppProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: mockProvider,
        child: const MyApp(),
      ),
    );

    // Проверяем наличие индикатора загрузки
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Ждем завершения "загрузки"
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    // После загрузки должен отобразиться HomePage
    expect(find.text("Watch The Party"), findsOneWidget);
    expect(find.text("Посетитель"), findsOneWidget);
  });
}
