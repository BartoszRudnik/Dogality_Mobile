import 'package:adoption_admin_web/core/di/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/photo_upload_cubit.dart';

class OfferPhotosPage extends StatelessWidget {
  const OfferPhotosPage({
    super.key,
    required this.offerId,
    required this.shelterId,
  });

  final String offerId;
  final String shelterId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocProvider<PhotoUploadCubit>(
      create: (_) => sl(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: BlocConsumer<PhotoUploadCubit, PhotoUploadState>(
          listener: (context, state) {
            if (state.status == PhotoUploadStatus.success) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Photos uploaded successfully')),
              );
            }

            if (state.status == PhotoUploadStatus.failure && state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
            }
          },
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Offer photos',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Upload images for this adoption offer.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    OutlinedButton.icon(
                      onPressed: state.status == PhotoUploadStatus.uploading
                          ? null
                          : () => context.read<PhotoUploadCubit>().pickPhotos(),
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: const Text('Pick photos'),
                    ),
                    FilledButton.icon(
                      onPressed: state.items.isEmpty || state.status == PhotoUploadStatus.uploading
                          ? null
                          : () {
                              context.read<PhotoUploadCubit>().uploadAll(
                                    shelterId: shelterId,
                                    offerId: offerId,
                                  );
                            },
                      icon: const Icon(Icons.cloud_upload_outlined),
                      label: Text(
                        state.status == PhotoUploadStatus.uploading ? 'Uploading...' : 'Upload selected',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (state.items.isEmpty)
                  const Text('No selected files.')
                else
                  Expanded(
                    child: ListView.separated(
                      itemCount: state.items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = state.items[index];

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: colorScheme.outline),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.image_outlined),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(item.name),
                              ),
                              IconButton(
                                onPressed: state.status == PhotoUploadStatus.uploading
                                    ? null
                                    : () => context.read<PhotoUploadCubit>().removeAt(index),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
