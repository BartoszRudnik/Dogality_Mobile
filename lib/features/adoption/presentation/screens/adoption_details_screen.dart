import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:dogality/features/adoption/domain/entities/shelter.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_details_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class AdoptionDetailsScreen extends StatelessWidget {
  const AdoptionDetailsScreen({
    required this.offerId,
    this.heroTag,
    super.key,
  });

  final String offerId;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdoptionDetailsCubit, AdoptionDetailsState>(
      builder: (context, state) {
        if (state is AdoptionDetailsLoading || state is AdoptionDetailsInitial) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (state is AdoptionDetailsError) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(state.message),
            ),
          );
        }
        if (state is AdoptionDetailsLoaded) {
          return AdoptionDetailsLoadedView(
            offer: state.offer,
            heroTag: heroTag,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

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
                  style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                AdoptionDetailsInfoRow('Age', '${offer.ageYears} years. ${offer.ageMonths} months.'),
                const AdoptionDetailsInfoRow('Gender', 'Male'),
                const AdoptionDetailsInfoRow('Size', 'Medium'),
                if (offer.breedTags.isNotEmpty) const AdoptionDetailsInfoRow('Breed', 'Golden Retriever'),
                if (offer.temperamentTags.isNotEmpty) const AdoptionDetailsInfoRow('Temperament', 'Friendly'),
                if (offer.description != null) ...[
                  const SizedBox(height: 16),
                  Text('Description', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(offer.description!),
                ],
                if (offer.healthNotes != null) ...[
                  const SizedBox(height: 16),
                  Text('Health', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(offer.healthNotes!),
                ],
                const SizedBox(height: 32),
                if (offer.shelter != null) AdoptionDetailsShelterSection(shelter: offer.shelter),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: offer.shelter?.contactEmail != null || offer.shelter?.contactPhone != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: FilledButton.icon(
                  onPressed: () => _contact(offer),
                  icon: const Icon(Icons.pets),
                  label: const Text('Contact the shelter'),
                ),
              ),
            )
          : null,
    );
  }

  Future<void> _contact(AdoptionOffer offer) async {
    final email = offer.shelter?.contactEmail;
    final phone = offer.shelter?.contactPhone;
    if (email != null) {
      final uri = Uri.parse('mailto:$email?subject=Adopcja: ${offer.dogName}');
      if (await canLaunchUrl(uri)) await launchUrl(uri);
    } else if (phone != null) {
      final uri = Uri.parse('tel:$phone');
      if (await canLaunchUrl(uri)) await launchUrl(uri);
    }
  }
}

class AdoptionDetailsInfoRow extends StatelessWidget {
  const AdoptionDetailsInfoRow(this.label, this.value, {super.key});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class AdoptionDetailsShelterSection extends StatelessWidget {
  const AdoptionDetailsShelterSection({required this.shelter, super.key});
  final Shelter? shelter;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Shelter', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text('${shelter?.name}'),
        Text('${shelter?.city}, ${shelter?.region}'),
      ],
    );
  }
}
