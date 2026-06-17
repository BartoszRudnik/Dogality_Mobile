import 'dart:async';

import 'package:dogality/features/deep_link/domain/repository/deep_link_repository.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:equatable/equatable.dart';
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
  static final RegExp _familyQuizSessionCodePattern = RegExp(r'^[A-Z0-9]{4,8}$');

  final BreedsRepository _breedRepository;
  final DeepLinkRepository _deepLinkRepository;
  StreamSubscription<Uri>? _sub;

  bool _isReady = false;
  DeepLinkState? _pendingState;

  Future<void> _initDeepLinks() async {
    await _deepLinkRepository
        .getInitialLink()
        .then((uri) async {
          if (uri != null) await _handleUri(uri);
        })
        .catchError((Object e) {
          _emitOrPend(DeepLinkError('Deep link init error: $e'));
        });

    _sub = _deepLinkRepository.linkStream.listen(
      _handleUri,
      onError: (Object e) => _emitOrPend(DeepLinkError('Deep link stream error: $e')),
    );
  }

  Future<void> _handleUri(Uri uri) async {
    if (uri.pathSegments.length == 2 && uri.pathSegments[0] == 'breed') {
      final breedId = uri.pathSegments[1];

      try {
        final breed = await _breedRepository.getBreedById(breedId);

        if (breed != null) {
          _emitOrPend(DeepLinkBreedDetected(breed));
        } else {
          _emitOrPend(DeepLinkError('Could not find breed: $breedId'));
        }
      } on Exception catch (e) {
        _emitOrPend(DeepLinkError('Error fetching breed: $e'));
      }
      return;
    }

    if (uri.pathSegments.isNotEmpty && uri.pathSegments[0] == 'family-quiz') {
      final code = uri.queryParameters['code']?.trim().toUpperCase() ?? '';

      if (code.isEmpty) {
        _emitOrPend(DeepLinkError('Invalid family quiz invite link — missing session code.'));
        return;
      }

      if (!_familyQuizSessionCodePattern.hasMatch(code)) {
        _emitOrPend(DeepLinkError('Invalid family quiz invite link — session code format is invalid.'));
        return;
      }

      _emitOrPend(DeepLinkFamilyQuizInviteDetected(code));
    }
  }

  void _emitOrPend(DeepLinkState state) {
    if (_isReady) {
      emit(state);
    } else {
      _pendingState = state;
    }
  }

  void onAppReady() {
    _isReady = true;

    if (_pendingState != null) {
      emit(_pendingState!);
      _pendingState = null;
    }
  }

  void reset() => emit(DeepLinkInitial());

  @override
  Future<void> close() {
    _sub?.cancel().ignore();
    return super.close();
  }
}
