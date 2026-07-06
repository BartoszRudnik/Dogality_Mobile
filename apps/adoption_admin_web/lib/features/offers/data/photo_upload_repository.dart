import 'dart:typed_data';

import 'photo_upload_remote_data_source.dart';

class PhotoUploadRepository {
  PhotoUploadRepository(this._remoteDataSource);

  final PhotoUploadRemoteDataSource _remoteDataSource;

  Future<List<String>> uploadPhotos({
    required String shelterId,
    required String offerId,
    required List<({Uint8List bytes, String fileName, String mimeType})> files,
  }) async {
    final urls = <String>[];

    for (final file in files) {
      final url = await _remoteDataSource.uploadPhoto(
        shelterId: shelterId,
        offerId: offerId,
        bytes: file.bytes,
        fileName: file.fileName,
        mimeType: file.mimeType,
      );
      urls.add(url);
    }

    return urls;
  }

  Future<void> appendPhotosToOffer({
    required String offerId,
    required List<String> photoUrls,
  }) {
    return _remoteDataSource.appendPhotosToOffer(
      offerId: offerId,
      photoUrls: photoUrls,
    );
  }

  Future<void> replacePhotos({
    required String offerId,
    required List<String> photoUrls,
  }) {
    return _remoteDataSource.replacePhotos(
      offerId: offerId,
      photoUrls: photoUrls,
    );
  }

  Future<void> removePhotoPermanently({
    required String offerId,
    required List<String> currentPhotos,
    required int index,
  }) async {
    if (index < 0 || index >= currentPhotos.length) return;

    final updated = [...currentPhotos];
    final removedUrl = updated.removeAt(index);

    await _remoteDataSource.replacePhotos(
      offerId: offerId,
      photoUrls: updated,
    );

    await _remoteDataSource.deletePhotoByUrl(removedUrl);
  }
}
