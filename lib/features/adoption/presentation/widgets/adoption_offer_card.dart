import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:dogality/features/adoption/presentation/pages/adoption_details_page.dart';
import 'package:dogality/features/adoption/presentation/utils/adoption_localization.dart';
import 'package:flutter/material.dart';

class AdoptionOfferCard extends StatelessWidget {
  const AdoptionOfferCard({
    required this.offer,
    super.key,
  });

  final AdoptionOffer offer;

  @override
  Widget build(BuildContext context) {
    final heroTag = 'adoption_photo_${offer.id}';

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AdoptionDetailsPage(
            offerId: offer.id,
            heroTag: heroTag,
          ),
        ),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            SizedBox(
              width: 110,
              height: 110,
              child: offer.primaryPhoto != null
                  ? Hero(
                      tag: heroTag,
                      child: Image.network(
                        offer.primaryPhoto!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : const ColoredBox(
                      color: Color(0xFFEEEEEE),
                      child: Icon(Icons.pets, size: 48, color: Colors.grey),
                    ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer.dogName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${offer.city} · ${offer.size.localizedLabel(context)}',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    if (offer.breedTags.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        offer.breedTags.take(2).join(', '),
                        style: const TextStyle(fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    _StatusChip(offer.status),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);
  final AdoptionStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      AdoptionStatus.active => (status.localizedLabel(context), Colors.green),
      AdoptionStatus.reserved => (
        status.localizedLabel(context),
        Colors.orange,
      ),
      AdoptionStatus.adopted => (status.localizedLabel(context), Colors.grey),
      AdoptionStatus.hidden => (status.localizedLabel(context), Colors.red),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
