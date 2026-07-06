import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../shelters/presentation/cubit/shelter_session_cubit.dart';
import '../../domain/adoption_offer_vm.dart';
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
      body: BlocBuilder<OffersCubit, OffersState>(
        builder: (context, state) {
          final stats = _DashboardStats.fromItems(state.items);

          return Column(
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
              _StatsGrid(stats: stats),
              const SizedBox(height: 24),
              Expanded(
                child: Builder(
                  builder: (_) {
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
                                child: item.photoUrl != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.network(
                                          item.photoUrl!,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : const Icon(Icons.pets),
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
                                    const SizedBox(height: 6),
                                    Text('Photos: ${item.photoCount}'),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  OutlinedButton(
                                    onPressed: () => context.go('/offers/${item.id}'),
                                    child: const Text('Open'),
                                  ),
                                  const SizedBox(height: 8),
                                  OutlinedButton(
                                    onPressed: () => context.go('/offers/${item.id}/edit'),
                                    child: const Text('Edit'),
                                  ),
                                  const SizedBox(height: 8),
                                  OutlinedButton(
                                    onPressed: () => context.go(
                                      '/offers/${item.id}/photos?shelterId=$shelterId',
                                    ),
                                    child: const Text('Photos'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DashboardStats {
  const _DashboardStats({
    required this.total,
    required this.active,
    required this.reserved,
    required this.adopted,
    required this.hidden,
    required this.missingPhotos,
  });

  final int total;
  final int active;
  final int reserved;
  final int adopted;
  final int hidden;
  final int missingPhotos;

  factory _DashboardStats.fromItems(List<AdoptionOfferVm> items) {
    int countStatus(String status) => items.where((item) => item.status == status).length;

    return _DashboardStats(
      total: items.length,
      active: countStatus('active'),
      reserved: countStatus('reserved'),
      adopted: countStatus('adopted'),
      hidden: countStatus('hidden'),
      missingPhotos: items.where((item) => item.photoCount == 0).length,
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats});

  final _DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _StatCardData(
        label: 'Total offers',
        value: stats.total.toString(),
        icon: Icons.dashboard_outlined,
      ),
      _StatCardData(
        label: 'Active',
        value: stats.active.toString(),
        icon: Icons.pets_outlined,
      ),
      _StatCardData(
        label: 'Reserved',
        value: stats.reserved.toString(),
        icon: Icons.schedule_outlined,
      ),
      _StatCardData(
        label: 'Adopted',
        value: stats.adopted.toString(),
        icon: Icons.favorite_outline,
      ),
      _StatCardData(
        label: 'Hidden',
        value: stats.hidden.toString(),
        icon: Icons.visibility_off_outlined,
      ),
      _StatCardData(
        label: 'Missing photos',
        value: stats.missingPhotos.toString(),
        icon: Icons.image_not_supported_outlined,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 1200
            ? 6
            : width >= 900
                ? 3
                : width >= 600
                    ? 2
                    : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 120,
          ),
          itemBuilder: (context, index) {
            final card = cards[index];

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(card.icon, color: const Color(0xFF6B7280)),
                  const Spacer(),
                  Text(
                    card.value,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    card.label,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _StatCardData {
  const _StatCardData({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  Color get _backgroundColor {
    switch (status) {
      case 'active':
        return const Color(0xFFE8F7EE);
      case 'reserved':
        return const Color(0xFFFFF4E5);
      case 'adopted':
        return const Color(0xFFEDE9FE);
      case 'hidden':
      default:
        return const Color(0xFFF3F4F6);
    }
  }

  Color get _textColor {
    switch (status) {
      case 'active':
        return const Color(0xFF166534);
      case 'reserved':
        return const Color(0xFF92400E);
      case 'adopted':
        return const Color(0xFF6D28D9);
      case 'hidden':
      default:
        return const Color(0xFF4B5563);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: _textColor,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
