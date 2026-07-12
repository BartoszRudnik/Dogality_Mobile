import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/adoption/domain/entities/shelter.dart';

class ShelterModel extends Shelter {
  const ShelterModel({
    required super.id,
    required super.name,
    required super.city,
    required super.region,
    required super.country,
    required super.verified,
    required super.createdAt,
    required super.updatedAt,
    required super.ownerId,
    required super.adminIds,
    super.address,
    super.contactEmail,
    super.contactPhone,
    super.websiteUrl,
  });

  factory ShelterModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data()! as Map<String, dynamic>;

    return ShelterModel(
      id: doc.id,
      name: d['name'] as String,
      city: d['city'] as String,
      region: d['region'] as String,
      country: d['country'] as String,
      verified: (d['verified'] as bool?) ?? false,
      createdAt: (d['createdAt'] as Timestamp).toDate(),
      updatedAt: (d['updatedAt'] as Timestamp).toDate(),
      address: d['address'] as String?,
      contactEmail: d['contactEmail'] as String?,
      contactPhone: d['contactPhone'] as String?,
      websiteUrl: d['websiteUrl'] as String?,
      ownerId: d['ownerId'] as String,
      adminIds: List<String>.from(d['adminIds'] as List? ?? const []),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'city': city,
    'region': region,
    'country': country,
    'verified': verified,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
    'ownerId': ownerId,
    'adminIds': adminIds,

    if (address != null) 'address': address,
    if (contactEmail != null) 'contactEmail': contactEmail,
    if (contactPhone != null) 'contactPhone': contactPhone,
    if (websiteUrl != null) 'websiteUrl': websiteUrl,
  };
}
