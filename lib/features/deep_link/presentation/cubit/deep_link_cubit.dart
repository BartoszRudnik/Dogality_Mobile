import 'dart:async';

import 'package:dogality/features/deep_link/domain/repository/deep_link_repository.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'deep_link_state.dart';

class DeepLinkCubit extends Cubit<DeepLinkState> {
  DeepLinkCubit({
    required DeepLinkRepository deepLinkRepository,
    required BreedsRepository breedRepository,
  }) : _deepLinkRepository = deepLinkRepository,
       _breedRepository = breedRepository,
       super(DeepLinkInitial()) {
    _initDeepLinks().ignore();
  }

  final BreedsRepository _breedRepository;
  final DeepLinkRepository _deepLinkRepository;
  StreamSubscription<Uri>? _sub;

  Future<void> _initDeepLinks() async {
    final initialUri = await _deepLinkRepository.getInitialLink();
    if (initialUri != null) {
      await _handleUri(initialUri);
    }

    _sub = _deepLinkRepository.linkStream.listen(_handleUri);
  }

  Future<void> _handleUri(Uri uri) async {
    if (uri.pathSegments.length == 2 && uri.pathSegments[0] == 'breed') {
      final breedId = uri.pathSegments[1];

      try {
        final breed = await _breedRepository.getBreedById(breedId);

        if (breed != null) {
          emit(DeepLinkBreedDetected(breed));
        } else {
          emit(DeepLinkError('Could not find breed: $breedId'));
        }
      } on Exception catch (e) {
        emit(DeepLinkError('Error fetching breed: $e'));
      }
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel().ignore();
    return super.close();
  }
}
