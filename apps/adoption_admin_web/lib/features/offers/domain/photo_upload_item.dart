import 'package:equatable/equatable.dart';

class PhotoUploadItem extends Equatable {
  const PhotoUploadItem({
    required this.name,
    required this.bytes,
    required this.mimeType,
    this.downloadUrl,
    this.isUploading = false,
    this.hasError = false,
  });

  final String name;
  final List<int> bytes;
  final String mimeType;
  final String? downloadUrl;
  final bool isUploading;
  final bool hasError;

  PhotoUploadItem copyWith({
    String? name,
    List<int>? bytes,
    String? mimeType,
    String? downloadUrl,
    bool? isUploading,
    bool? hasError,
  }) {
    return PhotoUploadItem(
      name: name ?? this.name,
      bytes: bytes ?? this.bytes,
      mimeType: mimeType ?? this.mimeType,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      isUploading: isUploading ?? this.isUploading,
      hasError: hasError ?? this.hasError,
    );
  }

  @override
  List<Object?> get props => [
        name,
        bytes,
        mimeType,
        downloadUrl,
        isUploading,
        hasError,
      ];
}
