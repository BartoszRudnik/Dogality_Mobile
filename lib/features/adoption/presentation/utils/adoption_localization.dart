import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/widgets.dart';

extension DogSizeLocalization on DogSize {
  String localizedLabel(BuildContext context) => switch (this) {
    DogSize.small => context.l10n.adoptionSizeSmall,
    DogSize.medium => context.l10n.adoptionSizeMedium,
    DogSize.large => context.l10n.adoptionSizeLarge,
    DogSize.giant => context.l10n.adoptionSizeGiant,
  };
}

extension DogSexLocalization on DogSex {
  String localizedLabel(BuildContext context) => switch (this) {
    DogSex.male => context.l10n.adoptionSexMale,
    DogSex.female => context.l10n.adoptionSexFemale,
    DogSex.unknown => context.l10n.adoptionSexUnknown,
  };
}

extension AdoptionStatusLocalization on AdoptionStatus {
  String localizedLabel(BuildContext context) => switch (this) {
    AdoptionStatus.active => context.l10n.adoptionStatusAvailable,
    AdoptionStatus.reserved => context.l10n.adoptionStatusReserved,
    AdoptionStatus.adopted => context.l10n.adoptionStatusAdopted,
    AdoptionStatus.hidden => context.l10n.adoptionStatusHidden,
  };
}

String localizedTemperamentTag(BuildContext context, String tag) =>
    switch (tag) {
      'Friendly' => context.l10n.adoptionTemperamentFriendly,
      'Calm' => context.l10n.adoptionTemperamentCalm,
      'Playful' => context.l10n.adoptionTemperamentPlayful,
      'Independent' => context.l10n.adoptionTemperamentIndependent,
      'Protective' => context.l10n.adoptionTemperamentProtective,
      'Energetic' => context.l10n.adoptionTemperamentEnergetic,
      _ => tag,
    };
