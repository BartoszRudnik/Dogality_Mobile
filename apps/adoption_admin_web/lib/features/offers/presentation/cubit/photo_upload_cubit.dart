import 'package:adoption_admin_web/features/offers/data/photo_upload_repository.dart';
import 'package:adoption_admin_web/features/offers/domain/photo_upload_item.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'photo_upload_state.dart';

class PhotoUploadCubit extends Cubit<PhotoUploadState> {
  PhotoUploadCubit(this._repository) : super(const PhotoUploadState());

  final PhotoUploadRepository _repository;

  Future<void> pickPhotos() async {
    try {
      emit(state.copyWith(status: PhotoUploadStatus.picking));

      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.image,
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        emit(state.copyWith(status: PhotoUploadStatus.ready));
        return;
      }

      final items = result.files
          .where((file) => file.bytes != null)
          .map(
            (file) => PhotoUploadItem(
              name: file.name,
              bytes: file.bytes!,
              mimeType: 'image/jpeg',
            ),
          )
          .toList();

      emit(
        state.copyWith(
          status: PhotoUploadStatus.ready,
          items: [...state.items, ...items],
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: PhotoUploadStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void removeAt(int index) {
    final updated = [...state.items]..removeAt(index);
    emit(
      state.copyWith(
        status: PhotoUploadStatus.ready,
        items: updated,
      ),
    );
  }

  Future<List<String>> uploadAll({
    required String shelterId,
    required String offerId,
  }) async {
    try {
      emit(state.copyWith(status: PhotoUploadStatus.uploading));

      final files = state.items
          .map(
            (item) => (
              bytes: Uint8List.fromList(item.bytes),
              fileName: item.name,
              mimeType: item.mimeType,
            ),
          )
          .toList();

      final urls = await _repository.uploadPhotos(
        shelterId: shelterId,
        offerId: offerId,
        files: files,
      );

      await _repository.appendPhotosToOffer(
        offerId: offerId,
        photoUrls: urls,
      );

      emit(state.copyWith(status: PhotoUploadStatus.success));
      return urls;
    } catch (e) {
      emit(
        state.copyWith(
          status: PhotoUploadStatus.failure,
          errorMessage: e.toString(),
        ),
      );
      rethrow;
    }
  }

  void reset() {
    emit(const PhotoUploadState());
  }
}
