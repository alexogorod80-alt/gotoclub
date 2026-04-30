import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'history_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final profile = app.currentUserProfile;

    final fullName = [profile?.firstName, profile?.lastName]
        .where((s) => s != null && s.isNotEmpty)
        .join(' ');

    return Scaffold(
      appBar: AppBar(title: const Text("Профиль")),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            const CircleAvatar(
              radius: 48,
              backgroundColor: Colors.purpleAccent,
              child: Icon(Icons.person, size: 48, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                fullName.isEmpty ? "Без имени" : fullName,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              color: const Color(0xFF1E293B),
              child: Column(
                children: [
                  ListTile(
                    leading:
                        const Icon(Icons.email, color: Colors.purpleAccent),
                    title: const Text("Email",
                        style: TextStyle(color: Colors.grey)),
                    subtitle: Text(profile?.email ?? "—",
                        style: const TextStyle(color: Colors.white)),
                  ),
                  ListTile(
                    leading:
                        const Icon(Icons.badge, color: Colors.purpleAccent),
                    title: const Text("Роль",
                        style: TextStyle(color: Colors.grey)),
                    subtitle: Text(profile?.role ?? "—",
                        style: const TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purpleAccent.withOpacity(0.2),
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: Colors.purpleAccent),
              ),
              icon: const Icon(Icons.history, color: Colors.white),
              label: const Text("История бронирований и заказов",
                  style: TextStyle(color: Colors.white, fontSize: 16)),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryPage()),
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              icon: const Icon(Icons.logout, color: Colors.white),
              label: const Text("Выйти",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: const Color(0xFF1E293B),
                    title: const Text("Выход",
                        style: TextStyle(color: Colors.white)),
                    content: const Text("Выйти из аккаунта?",
                        style: TextStyle(color: Colors.grey)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text("Отмена"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text("Выйти",
                            style: TextStyle(color: Colors.redAccent)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await app.signOut();
                }
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
