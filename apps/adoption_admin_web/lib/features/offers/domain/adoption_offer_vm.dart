import 'package:equatable/equatable.dart';

class AdoptionOfferVm extends Equatable {
  const AdoptionOfferVm({
    required this.id,
    required this.dogName,
    required this.city,
    required this.region,
    required this.status,
    required this.createdAt,
    required this.createdAtLabel,
    required this.photoCount,
    required this.photoUrl,
  });

  final String id;
  final String dogName;
  final String city;
  final String region;
  final String status;
  final DateTime? createdAt;
  final String createdAtLabel;
  final int photoCount;
  final String? photoUrl;

  @override
  List<Object?> get props => [
        id,
        dogName,
        city,
        region,
        status,
        createdAt,
        createdAtLabel,
        photoCount,
        photoUrl,
      ];
}
