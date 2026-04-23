import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../theme/app_colors.dart';

class QrGeneratorDialog extends StatelessWidget {
  final String clubId;
  final String clubName;
  final String tailscaleIp;

  const QrGeneratorDialog({
    super.key,
    required this.clubId,
    required this.clubName,
    required this.tailscaleIp,
  });

  @override
  Widget build(BuildContext context) {
    // Point to FastAPI service instead of Flutter Web
    final String menuUrl = "http://$tailscaleIp:8000/menu/$clubId";

    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "QR-меню: $clubName",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: QrImageView(
                data: menuUrl,
                version: QrVersions.auto,
                size: 200.0,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Отсканируйте, чтобы открыть меню",
              style: TextStyle(color: AppColors.mutedForeground, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            SelectableText(
              menuUrl,
              style: const TextStyle(color: AppColors.primary, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Закрыть"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
