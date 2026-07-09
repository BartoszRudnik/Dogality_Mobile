import 'package:adoption_admin_web/core/di/injection_container.dart';
import 'package:cached_network_image/cached_network_image.dart';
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

        return BlocProvider<OffersCubit>(
          create: (_) => sl()..loadOffers(shelterId),
          child: _OffersListView(shelterId: shelterId),
        );
      },
    );
  }
}

enum _OfferSortMode {
  newestFirst,
  missingPhotosFirst,
}

class _OffersListView extends StatefulWidget {
  const _OffersListView({required this.shelterId});

  final String shelterId;

  @override
  State<_OffersListView> createState() => _OffersListViewState();
}

class _OffersListViewState extends State<_OffersListView> {
  String? _statusFilter;
  bool _attentionFilter = false;
  _OfferSortMode _sortMode = _OfferSortMode.newestFirst;
  int _attentionHiddenDays = 14;

  bool _isHiddenOlderThanXDays(AdoptionOfferVm item) {
    if (item.status != 'hidden' || item.createdAt == null) return false;
    final cutoff = DateTime.now().subtract(Duration(days: _attentionHiddenDays));
    return item.createdAt!.isBefore(cutoff);
  }

  List<AdoptionOfferVm> _attentionCandidates(List<AdoptionOfferVm> items) {
    return items.where((item) {
      if (item.photoCount == 0) return true;
      if (_isHiddenOlderThanXDays(item)) return true;
      return false;
    }).toList();
  }

  List<AdoptionOfferVm> _applyFilterAndSort(List<AdoptionOfferVm> items) {
    Iterable<AdoptionOfferVm> filtered = items;

    if (_attentionFilter) {
      filtered = _attentionCandidates(filtered.toList());
    }

    if (_statusFilter != null) {
      filtered = filtered.where((item) => item.status == _statusFilter);
    }

    final result = filtered.toList();

    result.sort((a, b) {
      if (_sortMode == _OfferSortMode.missingPhotosFirst) {
        final aMissing = a.photoCount == 0 ? 0 : 1;
        final bMissing = b.photoCount == 0 ? 0 : 1;
        if (aMissing != bMissing) {
          return aMissing.compareTo(bMissing);
        }
      }

      final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BlocBuilder<OffersCubit, OffersState>(
        builder: (context, state) {
          final stats = _DashboardStats.fromItems(state.items);
          final visibleItems = _applyFilterAndSort(state.items);
          final attentionItems = _attentionCandidates(state.items);

          return SingleChildScrollView(
            child: Column(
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
                _StatsGrid(
                  stats: stats,
                  onFilterSelected: (status) {
                    setState(() {
                      _statusFilter = _statusFilter == status ? null : status;
                      _attentionFilter = false;
                    });
                  },
                  selectedStatus: _statusFilter,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _SortButton(
                      label: 'Newest first',
                      selected: _sortMode == _OfferSortMode.newestFirst,
                      onTap: () {
                        setState(() {
                          _sortMode = _OfferSortMode.newestFirst;
                        });
                      },
                    ),
                    const SizedBox(width: 12),
                    _SortButton(
                      label: 'Missing photos first',
                      selected: _sortMode == _OfferSortMode.missingPhotosFirst,
                      onTap: () {
                        setState(() {
                          _sortMode = _OfferSortMode.missingPhotosFirst;
                        });
                      },
                    ),
                    const Spacer(),
                    DropdownButton<int>(
                      value: _attentionHiddenDays,
                      items: const [
                        DropdownMenuItem(value: 7, child: Text('Hidden > 7 days')),
                        DropdownMenuItem(value: 14, child: Text('Hidden > 14 days')),
                        DropdownMenuItem(value: 30, child: Text('Hidden > 30 days')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _attentionHiddenDays = value);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _AttentionSection(
                  items: attentionItems,
                  hiddenDays: _attentionHiddenDays,
                  active: _attentionFilter,
                  onTap: () {
                    setState(() {
                      _attentionFilter = !_attentionFilter;
                      if (_attentionFilter) {
                        _statusFilter = null;
                      }
                    });
                  },
                ),
                const SizedBox(height: 24),
                if (state.status == OffersStatus.loading)
                  const Center(child: CircularProgressIndicator())
                else if (state.status == OffersStatus.failure)
                  Center(
                    child: SelectableText(state.errorMessage ?? 'Failed to load offers'),
                  )
                else if (visibleItems.isEmpty)
                  const Center(child: Text('No offers yet.'))
                else
                  ListView.separated(
                    itemCount: visibleItems.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = visibleItems[index];

                      return InkWell(
                        onTap: () => context.go('/offers/${item.id}'),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            border: Border.all(color: colorScheme.outline),
                            borderRadius: BorderRadius.circular(16),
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
                                        child: CachedNetworkImage(
                                          imageUrl: item.photoUrl!,
                                          fit: BoxFit.contain,
                                          placeholder: (context, url) => Container(
                                            color: colorScheme.surfaceContainerHighest,
                                            child: const Center(
                                              child: SizedBox(
                                                width: 20,
                                                height: 20,
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              ),
                                            ),
                                          ),
                                          errorWidget: (context, url, error) => Container(
                                            color: colorScheme.surfaceContainerHighest,
                                            child: Icon(Icons.pets, color: colorScheme.onSurfaceVariant),
                                          ),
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
                                    onPressed: () async {
                                      final confirmed = await showDialog<bool>(
                                        context: context,
                                        builder: (dialogContext) {
                                          return AlertDialog(
                                            title: const Text('Delete offer'),
                                            content: Text(
                                              'Are you sure you want to delete "${item.dogName}"? This action cannot be undone.',
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.of(dialogContext).pop(false),
                                                child: const Text('Cancel'),
                                              ),
                                              FilledButton(
                                                onPressed: () => Navigator.of(dialogContext).pop(true),
                                                style: FilledButton.styleFrom(
                                                  backgroundColor: const Color(0xFFDC2626),
                                                ),
                                                child: const Text('Delete'),
                                              ),
                                            ],
                                          );
                                        },
                                      );

                                      if (confirmed == true && context.mounted) {
                                        await context.read<OffersCubit>().deleteOffer(
                                              shelterId: widget.shelterId,
                                              offerId: item.id,
                                            );

                                        if (context.mounted) {
                                          final state = context.read<OffersCubit>().state;
                                          final message = state.successMessage ?? state.errorMessage;
                                          if (message != null) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text(message)),
                                            );
                                          }
                                        }
                                      }
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFFDC2626),
                                    ),
                                    child: const Text('Delete'),
                                  ),
                                  const SizedBox(height: 8),
                                  OutlinedButton(
                                    onPressed: () => context.go(
                                      '/offers/${item.id}/photos?shelterId=${widget.shelterId}',
                                    ),
                                    child: const Text('Photos'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AttentionSection extends StatelessWidget {
  const _AttentionSection({
    required this.items,
    required this.hiddenDays,
    required this.active,
    required this.onTap,
  });

  final List<AdoptionOfferVm> items;
  final int hiddenDays;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final backgroundColor = active ? colorScheme.secondaryContainer : colorScheme.surfaceContainerHighest;
    final borderColor = active ? colorScheme.secondary : colorScheme.outline;
    final iconColor = active ? colorScheme.onSecondaryContainer : colorScheme.onSurfaceVariant;
    final textColor = active ? colorScheme.onSecondaryContainer : colorScheme.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Requires attention',
              style: theme.textTheme.titleMedium?.copyWith(
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Text(
                'No urgent items right now.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: active ? textColor : colorScheme.onSurfaceVariant,
                ),
              )
            else
              Column(
                children: items.map((item) {
                  final reason = item.photoCount == 0 ? 'No photos' : 'Hidden for more than $hiddenDays days';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_amber_outlined,
                          color: iconColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${item.dogName} • $reason',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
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
  const _StatsGrid({
    required this.stats,
    required this.onFilterSelected,
    required this.selectedStatus,
  });

  final _DashboardStats stats;
  final ValueChanged<String> onFilterSelected;
  final String? selectedStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final cards = [
      _StatCardData(
        label: 'Total offers',
        value: stats.total.toString(),
        icon: Icons.dashboard_outlined,
        status: null,
      ),
      _StatCardData(
        label: 'Active',
        value: stats.active.toString(),
        icon: Icons.pets_outlined,
        status: 'active',
      ),
      _StatCardData(
        label: 'Reserved',
        value: stats.reserved.toString(),
        icon: Icons.schedule_outlined,
        status: 'reserved',
      ),
      _StatCardData(
        label: 'Adopted',
        value: stats.adopted.toString(),
        icon: Icons.favorite_outline,
        status: 'adopted',
      ),
      _StatCardData(
        label: 'Hidden',
        value: stats.hidden.toString(),
        icon: Icons.visibility_off_outlined,
        status: 'hidden',
      ),
      _StatCardData(
        label: 'Missing photos',
        value: stats.missingPhotos.toString(),
        icon: Icons.image_not_supported_outlined,
        status: null,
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
            final isSelected = card.status != null && card.status == selectedStatus;

            return InkWell(
              onTap: card.status == null ? null : () => onFilterSelected(card.status!),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected ? colorScheme.primaryContainer : colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? colorScheme.primary : colorScheme.outline,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(card.icon, color: colorScheme.onSurfaceVariant),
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
    required this.status,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? status;
}

class _SortButton extends StatelessWidget {
  const _SortButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? colorScheme.primaryContainer : null,
      ),
      child: Text(label),
    );
  }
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
