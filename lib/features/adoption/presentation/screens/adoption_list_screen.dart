import 'package:dogality/features/adoption/domain/entities/adoption_filter.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_filter_cubit.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_list_cubit.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_empty_state.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_filter_bar.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_offer_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdoptionListScreen extends StatelessWidget {
  const AdoptionListScreen({this.initialFilter, super.key});

  final AdoptionFilter? initialFilter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adopt a Dog'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () => _showFilterSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          BlocBuilder<AdoptionFilterCubit, AdoptionFilterState>(
            builder: (context, filterState) {
              if (filterState.filter.isEmpty) return const SizedBox.shrink();
              return AdoptionFilterBar(
                filter: filterState.filter,
                onClear: () async {
                  context.read<AdoptionFilterCubit>().resetFilter();
                  await context.read<AdoptionListCubit>().load(const AdoptionFilter.empty());
                },
              );
            },
          ),
          Expanded(
            child: BlocBuilder<AdoptionListCubit, AdoptionListState>(
              builder: (context, state) {
                if (state is AdoptionListLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is AdoptionListError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.message,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => context.read<AdoptionListCubit>().refresh(),
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                if (state is AdoptionListLoaded) {
                  if (state.offers.isEmpty) {
                    return AdoptionEmptyState(
                      onResetFilter: () async {
                        context.read<AdoptionFilterCubit>().resetFilter();
                        await context.read<AdoptionListCubit>().load(const AdoptionFilter.empty());
                      },
                    );
                  }
                  return NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.pixels >= notification.metrics.maxScrollExtent - 200) {
                        context.read<AdoptionListCubit>().loadMore().ignore();
                      }
                      return false;
                    },
                    child: RefreshIndicator(
                      onRefresh: () => context.read<AdoptionListCubit>().refresh(),
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.offers.length + (state.isLoadingMore ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          if (index == state.offers.length) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          return AdoptionOfferCard(offer: state.offers[index]);
                        },
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    // TODO: implement AdoptionFilterSheet (post-MVP)
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Filters – coming soon')),
    );
  }
}
