import 'package:dogality/features/adoption/domain/entities/shelter.dart';
import 'package:flutter/material.dart';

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
