import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:dogality/features/adoption/presentation/utils/adoption_localization.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_details_info_row.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_details_shelter_section.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AdoptionDetailsLoadedView extends StatelessWidget {
  const AdoptionDetailsLoadedView({
    required this.offer,
    super.key,
    this.heroTag,
  });

  final AdoptionOffer offer;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: heroTag != null && offer.primaryPhoto != null
                  ? Hero(
                      tag: heroTag!,
                      child: Image.network(
                        offer.primaryPhoto!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : offer.primaryPhoto != null
                  ? Image.network(offer.primaryPhoto!, fit: BoxFit.cover)
                  : const ColoredBox(color: Color(0xFFE0E0E0)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(offer.dogName, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  '${offer.city}, ${offer.region}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                AdoptionDetailsInfoRow(
                  context.l10n.adoptionAge,
                  context.l10n.adoptionAgeValue(
                    offer.ageYears,
                    offer.ageMonths,
                  ),
                ),
                AdoptionDetailsInfoRow(
                  context.l10n.adoptionGender,
                  offer.sex.localizedLabel(context),
                ),
                AdoptionDetailsInfoRow(
                  context.l10n.adoptionSize,
                  offer.size.localizedLabel(context),
                ),
                if (offer.breedTags.isNotEmpty)
                  AdoptionDetailsInfoRow(
                    context.l10n.adoptionBreed,
                    offer.breedTags.join(', '),
                  ),
                if (offer.temperamentTags.isNotEmpty)
                  AdoptionDetailsInfoRow(
                    context.l10n.adoptionTemperament,
                    offer.temperamentTags
                        .map((tag) => localizedTemperamentTag(context, tag))
                        .join(', '),
                  ),
                if (offer.description != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.adoptionDescription,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(offer.description!),
                ],
                if (offer.healthNotes != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.adoptionHealth,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(offer.healthNotes!),
                ],
                const SizedBox(height: 32),
                if (offer.shelter != null)
                  AdoptionDetailsShelterSection(shelter: offer.shelter),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar:
          offer.shelter?.contactEmail != null ||
              offer.shelter?.contactPhone != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: FilledButton.icon(
                  onPressed: () => _contact(context, offer),
                  icon: const Icon(Icons.pets),
                  label: Text(context.l10n.adoptionContactShelter),
                ),
              ),
            )
          : null,
    );
  }

  Future<void> _contact(BuildContext context, AdoptionOffer offer) async {
    final email = offer.shelter?.contactEmail;
    final phone = offer.shelter?.contactPhone;
    if (email != null) {
      final uri = Uri(
        scheme: 'mailto',
        path: email,
        queryParameters: {
          'subject': context.l10n.adoptionContactSubject(offer.dogName),
        },
      );
      if (await canLaunchUrl(uri)) await launchUrl(uri);
    } else if (phone != null) {
      final uri = Uri.parse('tel:$phone');
      if (await canLaunchUrl(uri)) await launchUrl(uri);
    }
  }
}
