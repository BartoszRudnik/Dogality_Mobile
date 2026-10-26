import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_filter.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_filter_cubit.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_list_cubit.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_empty_state.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_error_view.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_filter_bar.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_filter_sheet.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_offer_card.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdoptionListScreen extends StatelessWidget {
  const AdoptionListScreen({this.initialFilter, super.key});

  final AdoptionFilter? initialFilter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.adoptionTitle),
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
                  await context.read<AdoptionListCubit>().load(
                    const AdoptionFilter.empty(),
                  );
                },
                onFilterChanged: (updatedFilter) async {
                  context.read<AdoptionFilterCubit>().updateFilter(
                    updatedFilter,
                  );
                  await context.read<AdoptionListCubit>().load(updatedFilter);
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
                  return AdoptionErrorView(message: state.message);
                }
                if (state is AdoptionListLoaded) {
                  if (state.offers.isEmpty) {
                    return AdoptionEmptyState(
                      onResetFilter: () async {
                        context.read<AdoptionFilterCubit>().resetFilter();
                        await context.read<AdoptionListCubit>().load(
                          const AdoptionFilter.empty(),
                        );
                      },
                    );
                  }

                  return NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.pixels >=
                          notification.metrics.maxScrollExtent - 200) {
                        context.read<AdoptionListCubit>().loadMore().ignore();
                      }
                      return false;
                    },
                    child: RefreshIndicator(
                      onRefresh: () =>
                          context.read<AdoptionListCubit>().refresh(),
                      child: AdaptiveCardList(
                        key: const PageStorageKey('adoption-offers'),
                        itemCount:
                            state.offers.length + (state.isLoadingMore ? 1 : 0),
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

  Future<void> _showFilterSheet(BuildContext context) async {
    final filterCubit = context.read<AdoptionFilterCubit>();
    final listCubit = context.read<AdoptionListCubit>();
    final initial = filterCubit.state.filter;

    final result = await showModalBottomSheet<AdoptionFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AdoptionFilterSheet(initialFilter: initial),
    );

    if (!context.mounted || result == null) return;

    filterCubit.updateFilter(result);
    await listCubit.load(result);
  }
}
