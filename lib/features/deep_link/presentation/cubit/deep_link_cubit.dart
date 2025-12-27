import 'dart:async';

import 'package:dogality/features/deep_link/domain/repository/deep_link_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'deep_link_state.dart';

class DeepLinkCubit extends Cubit<DeepLinkState> {
  DeepLinkCubit({required DeepLinkRepository repository})
    : _repository = repository,
      super(DeepLinkInitial()) {
    _initDeepLinks().ignore();
  }
  final DeepLinkRepository _repository;
  StreamSubscription<Uri>? _sub;

  Future<void> _initDeepLinks() async {
    final initialUri = await _repository.getInitialLink();

    if (initialUri != null) {
      _handleUri(initialUri);
    }

    _sub = _repository.linkStream.listen(_handleUri);
  }

  void _handleUri(Uri uri) {
    if (uri.pathSegments.length == 2 && uri.pathSegments[0] == 'breed') {
      final breedId = uri.pathSegments[1];
      emit(DeepLinkBreedDetected(breedId));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel().ignore();

    return super.close();
  }
}
