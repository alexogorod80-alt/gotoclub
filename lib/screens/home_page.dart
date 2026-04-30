import 'package:flutter/material.dart';
import 'visitor_page.dart';
import 'admin_page.dart';
import 'waiter_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Watch The Party'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Добро пожаловать!",
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              const SizedBox(height: 8),
              const Text(
                "Выберите режим для продолжения",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 48),
              _buildRoleCard(
                context,
                title: "🕺 Посетитель",
                description: "Просмотр меню, бронирование и заказ",
                colors: [Colors.purpleAccent, Colors.deepPurple],
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const VisitorPage())),
              ),
              const SizedBox(height: 20),
              _buildRoleCard(
                context,
                title: "📈 Администратор",
                description: "Управление клубом и аналитика",
                colors: [Colors.orangeAccent, Colors.deepOrange],
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AdminPage())),
              ),
              const SizedBox(height: 20),
              _buildRoleCard(
                context,
                title: "🍾 Официант",
                description: "Прием заказов и обслуживание столов",
                colors: [Colors.tealAccent, Colors.teal],
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const WaiterPage())),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(
    BuildContext context, {
    required String title,
    required String description,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: colors.first.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(description,
                      style: TextStyle(
                          fontSize: 14, color: Colors.white.withOpacity(0.8))),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
