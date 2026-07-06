part of 'photo_upload_cubit.dart';

enum PhotoUploadStatus {
  initial,
  picking,
  ready,
  uploading,
  success,
  failure,
}

class PhotoUploadState extends Equatable {
  const PhotoUploadState({
    this.status = PhotoUploadStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  final PhotoUploadStatus status;
  final List<PhotoUploadItem> items;
  final String? errorMessage;

  PhotoUploadState copyWith({
    PhotoUploadStatus? status,
    List<PhotoUploadItem>? items,
    String? errorMessage,
  }) {
    return PhotoUploadState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, items, errorMessage];
}
