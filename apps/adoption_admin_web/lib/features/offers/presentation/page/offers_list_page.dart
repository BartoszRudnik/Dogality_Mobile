import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../shelters/presentation/cubit/shelter_session_cubit.dart';
import '../cubit/offers_cubit.dart';

class OffersListPage extends StatelessWidget {
  const OffersListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShelterSessionCubit, ShelterSessionState>(
      builder: (context, shelterState) {
        if (shelterState.status == ShelterSessionStatus.loading ||
            shelterState.status == ShelterSessionStatus.initial) {
          return const Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (shelterState.status == ShelterSessionStatus.noAccess) {
          return const Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(
              child: Text('You do not have access to any shelter.'),
            ),
          );
        }

        if (shelterState.shelter == null) {
          return const Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(
              child: Text('Shelter session not found.'),
            ),
          );
        }

        final shelterId = shelterState.shelter!.id;

        return BlocProvider(
          create: (_) => OffersCubit(context.read())..loadOffers(shelterId),
          child: _OffersListView(shelterId: shelterId),
        );
      },
    );
  }
}

class _OffersListView extends StatelessWidget {
  const _OffersListView({required this.shelterId});

  final String shelterId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My adoption offers',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Manage active, reserved, adopted and hidden dogs.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Expanded(
            child: BlocBuilder<OffersCubit, OffersState>(
              builder: (context, state) {
                if (state.status == OffersStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.status == OffersStatus.failure) {
                  return Center(
                    child: Text(state.errorMessage ?? 'Failed to load offers'),
                  );
                }

                if (state.items.isEmpty) {
                  return const Center(child: Text('No offers yet.'));
                }

                return ListView.separated(
                  itemCount: state.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = state.items[index];

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.pets),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.dogName,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text('${item.city}, ${item.region}'),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    _StatusChip(status: item.status),
                                    const SizedBox(width: 8),
                                    Flexible(child: Text(item.createdAtLabel)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            onPressed: () {
                              final uri = Uri(
                                path: '/offers/${item.id}/photos',
                                queryParameters: {'shelterId': shelterId},
                              );
                              context.go(uri.toString());
                            },
                            child: const Text('Photos'),
                          ),
                          const SizedBox(width: 8),
                          PopupMenuButton<String>(
                            onSelected: (value) {
                              context.read<OffersCubit>().changeStatus(
                                    shelterId: shelterId,
                                    offerId: item.id,
                                    status: value,
                                  );
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'active', child: Text('Mark active')),
                              PopupMenuItem(value: 'reserved', child: Text('Mark reserved')),
                              PopupMenuItem(value: 'adopted', child: Text('Mark adopted')),
                              PopupMenuItem(value: 'hidden', child: Text('Hide')),
                            ],
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () => context.go('/offers/${item.id}'),
                            child: const Text('Details'),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'active' => Colors.green,
      'reserved' => Colors.orange,
      'adopted' => Colors.blue,
      'hidden' => Colors.grey,
      _ => Colors.grey,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color.shade700,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
