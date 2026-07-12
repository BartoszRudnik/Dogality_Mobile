import 'package:adoption_admin_web/features/shelters/domain/shelter_profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'shelter_session_state.dart';

class ShelterSessionCubit extends Cubit<ShelterSessionState> {
  ShelterSessionCubit(this._firestore) : super(const ShelterSessionState());

  final FirebaseFirestore _firestore;

  Future<void> resolveForUser(String userId) async {
    try {
      emit(state.copyWith(status: ShelterSessionStatus.loading));

      final ownerSnapshot = await _firestore.collection('shelters').where('ownerId', isEqualTo: userId).limit(1).get();

      QueryDocumentSnapshot<Map<String, dynamic>>? doc;

      if (ownerSnapshot.docs.isNotEmpty) {
        doc = ownerSnapshot.docs.first;
      } else {
        final adminSnapshot =
            await _firestore.collection('shelters').where('adminIds', arrayContains: userId).limit(1).get();

        if (adminSnapshot.docs.isNotEmpty) {
          doc = adminSnapshot.docs.first;
        }
      }

      if (doc == null) {
        emit(state.copyWith(status: ShelterSessionStatus.noAccess));
        return;
      }

      final d = doc.data();

      emit(
        state.copyWith(
          status: ShelterSessionStatus.ready,
          shelter: ShelterProfile(
            id: doc.id,
            name: d['name'] as String,
            city: d['city'] as String,
            region: d['region'] as String,
            country: d['country'] as String,
            verified: (d['verified'] as bool?) ?? false,
            ownerId: d['ownerId'] as String,
            adminIds: List<String>.from(d['adminIds'] as List? ?? const []),
            address: d['address'] as String?,
            contactEmail: d['contactEmail'] as String?,
            contactPhone: d['contactPhone'] as String?,
            websiteUrl: d['websiteUrl'] as String?,
          ),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ShelterSessionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void clear() {
    emit(const ShelterSessionState(status: ShelterSessionStatus.initial));
  }
}
