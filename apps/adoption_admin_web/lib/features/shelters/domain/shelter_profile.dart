import 'package:equatable/equatable.dart';

class ShelterProfile extends Equatable {
  const ShelterProfile({
    required this.id,
    required this.name,
    required this.city,
    required this.region,
    required this.country,
    required this.verified,
    required this.ownerId,
    required this.adminIds,
    this.address,
    this.contactEmail,
    this.contactPhone,
    this.websiteUrl,
  });

  final String id;
  final String name;
  final String city;
  final String region;
  final String country;
  final bool verified;
  final String ownerId;
  final List<String> adminIds;
  final String? address;
  final String? contactEmail;
  final String? contactPhone;
  final String? websiteUrl;

  @override
  List<Object?> get props => [
        id,
        name,
        city,
        region,
        country,
        verified,
        ownerId,
        adminIds,
        address,
        contactEmail,
        contactPhone,
        websiteUrl,
      ];
}
