import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class AffiliateCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageUrl;
  final String buttonText;
  final String affiliateUrl;

  const AffiliateCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.buttonText,
    required this.affiliateUrl,
  });

  Future<void> _launchUrl() async {
    final Uri url = Uri.parse(affiliateUrl);

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      // Error handling cichy lub snackbar
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _launchUrl,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Image.network(imageUrl, width: 48, height: 48),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "$buttonText \u2197",
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFF2EC4B6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
