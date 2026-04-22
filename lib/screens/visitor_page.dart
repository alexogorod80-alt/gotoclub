import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'club_detail_page.dart';

class VisitorPage extends StatelessWidget {
  const VisitorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Выбор клуба"),
      ),
      body: app.clubs.isEmpty 
        ? const Center(child: Text("Клубы не найдены в базе данных", style: TextStyle(color: Colors.grey)))
        : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: app.clubs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final club = app.clubs[index];
          final rating = app.getAverageRating(club.id);

          return Card(
            color: const Color(0xFF1E293B),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ClubDetailPage(club: club)),
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(club.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: Icon(
                                app.currentUserProfile?.favoriteClubs.contains(club.id) ?? false
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.redAccent,
                              ),
                              onPressed: () => app.toggleFavoriteClub(club.id),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(rating.toStringAsFixed(1), style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                            const SizedBox(width: 4),
                            const Icon(Icons.star, color: Colors.orange, size: 20),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(club.address ?? "Адрес не указан", style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.purpleAccent.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text("Загрузка: ${club.loadPercent}%", style: const TextStyle(fontSize: 12, color: Colors.purpleAccent)),
                        ),
                        const SizedBox(width: 10),
                        if (club.dressCode != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.withOpacity(0.5)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(club.dressCode!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
