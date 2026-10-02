import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Product state only; animations and image filenames stay inside the renderer.
class DogiCubit extends Cubit<DogiMood> {
  DogiCubit() : super(DogiMood.idle);

  void show(DogiMood mood) => emit(mood);

  void showMatch(int matchPercentage) =>
      emit(DogiMood.forMatch(matchPercentage));
}
