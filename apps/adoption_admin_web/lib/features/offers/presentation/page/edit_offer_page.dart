import 'package:adoption_admin_web/core/di/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/adoption_offer_detail_vm.dart';
import '../cubit/edit_offer_cubit.dart';
import '../cubit/offer_detail_cubit.dart';

class EditOfferPage extends StatelessWidget {
  const EditOfferPage({
    super.key,
    required this.offerId,
  });

  final String offerId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OfferDetailCubit>(
      create: (_) => sl()..load(offerId),
      child: BlocBuilder<OfferDetailCubit, OfferDetailState>(
        builder: (context, detailState) {
          if (detailState.status == OfferDetailStatus.loading || detailState.status == OfferDetailStatus.initial) {
            return const Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (detailState.status == OfferDetailStatus.failure || detailState.offer == null) {
            return Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(
                child: Text(detailState.errorMessage ?? 'Failed to load offer'),
              ),
            );
          }

          return BlocProvider<EditOfferCubit>(
            create: (_) => sl(),
            child: _EditOfferForm(offer: detailState.offer!),
          );
        },
      ),
    );
  }
}

class _EditOfferForm extends StatefulWidget {
  const _EditOfferForm({required this.offer});

  final AdoptionOfferDetailVm offer;

  @override
  State<_EditOfferForm> createState() => _EditOfferFormState();
}

class _EditOfferFormState extends State<_EditOfferForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _dogNameController;
  late final TextEditingController _breedTagsController;
  late final TextEditingController _ageYearsController;
  late final TextEditingController _ageMonthsController;
  late final TextEditingController _cityController;
  late final TextEditingController _regionController;
  late final TextEditingController _temperamentTagsController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _healthNotesController;

  late String _size;
  late String _sex;
  late String _status;

  @override
  void initState() {
    super.initState();
    final offer = widget.offer;
    _dogNameController = TextEditingController(text: offer.dogName);
    _breedTagsController = TextEditingController(text: offer.breedTags.join(', '));
    _ageYearsController = TextEditingController(text: offer.ageYears.toString());
    _ageMonthsController = TextEditingController(text: offer.ageMonths.toString());
    _cityController = TextEditingController(text: offer.city);
    _regionController = TextEditingController(text: offer.region);
    _temperamentTagsController = TextEditingController(text: offer.temperamentTags.join(', '));
    _descriptionController = TextEditingController(text: offer.description ?? '');
    _healthNotesController = TextEditingController(text: offer.healthNotes ?? '');
    _size = offer.size;
    _sex = offer.sex;
    _status = offer.status;
  }

  @override
  void dispose() {
    _dogNameController.dispose();
    _breedTagsController.dispose();
    _ageYearsController.dispose();
    _ageMonthsController.dispose();
    _cityController.dispose();
    _regionController.dispose();
    _temperamentTagsController.dispose();
    _descriptionController.dispose();
    _healthNotesController.dispose();
    super.dispose();
  }

  List<String> _splitTags(String raw) {
    return raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocListener<EditOfferCubit, EditOfferState>(
      listener: (context, state) {
        if (state.status == EditOfferStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Offer updated successfully')),
          );
          context.go('/offers/${widget.offer.id}');
        }

        if (state.status == EditOfferStatus.failure && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => context.go('/offers/${widget.offer.id}'),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Edit offer',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: colorScheme.outline),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _dogNameController,
                                decoration: const InputDecoration(
                                  labelText: 'Dog name',
                                ),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty ? 'Dog name is required' : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: _breedTagsController,
                                decoration: const InputDecoration(
                                  labelText: 'Breed tags',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _ageYearsController,
                                decoration: const InputDecoration(
                                  labelText: 'Age years',
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: _ageMonthsController,
                                decoration: const InputDecoration(
                                  labelText: 'Age months',
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _sex,
                                decoration: const InputDecoration(
                                  labelText: 'Sex',
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'male', child: Text('Male')),
                                  DropdownMenuItem(value: 'female', child: Text('Female')),
                                  DropdownMenuItem(value: 'unknown', child: Text('Unknown')),
                                ],
                                onChanged: (value) {
                                  if (value != null) setState(() => _sex = value);
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _size,
                                decoration: const InputDecoration(
                                  labelText: 'Size',
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'small', child: Text('Small')),
                                  DropdownMenuItem(value: 'medium', child: Text('Medium')),
                                  DropdownMenuItem(value: 'large', child: Text('Large')),
                                  DropdownMenuItem(value: 'giant', child: Text('Giant')),
                                ],
                                onChanged: (value) {
                                  if (value != null) setState(() => _size = value);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _cityController,
                                decoration: const InputDecoration(
                                  labelText: 'City',
                                ),
                                validator: (value) => value == null || value.trim().isEmpty ? 'City is required' : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: _regionController,
                                decoration: const InputDecoration(
                                  labelText: 'Region',
                                ),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty ? 'Region is required' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _status,
                          decoration: const InputDecoration(
                            labelText: 'Status',
                          ),
                          items: const [
                            DropdownMenuItem(value: 'active', child: Text('Active')),
                            DropdownMenuItem(value: 'reserved', child: Text('Reserved')),
                            DropdownMenuItem(value: 'adopted', child: Text('Adopted')),
                            DropdownMenuItem(value: 'hidden', child: Text('Hidden')),
                          ],
                          onChanged: (value) {
                            if (value != null) setState(() => _status = value);
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _temperamentTagsController,
                          decoration: const InputDecoration(
                            labelText: 'Temperament tags',
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _healthNotesController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Health notes',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: BlocBuilder<EditOfferCubit, EditOfferState>(
                            builder: (context, state) {
                              final isSubmitting = state.status == EditOfferStatus.submitting;

                              return FilledButton(
                                onPressed: isSubmitting
                                    ? null
                                    : () {
                                        if (!_formKey.currentState!.validate()) {
                                          return;
                                        }

                                        context.read<EditOfferCubit>().submit(
                                              offerId: widget.offer.id,
                                              dogName: _dogNameController.text.trim(),
                                              breedTags: _splitTags(
                                                _breedTagsController.text,
                                              ),
                                              ageYears: int.tryParse(
                                                    _ageYearsController.text.trim(),
                                                  ) ??
                                                  0,
                                              ageMonths: int.tryParse(
                                                    _ageMonthsController.text.trim(),
                                                  ) ??
                                                  0,
                                              size: _size,
                                              sex: _sex,
                                              city: _cityController.text.trim(),
                                              region: _regionController.text.trim(),
                                              temperamentTags: _splitTags(
                                                _temperamentTagsController.text,
                                              ),
                                              status: _status,
                                              description: _descriptionController.text,
                                              healthNotes: _healthNotesController.text,
                                            );
                                      },
                                child: Text(
                                  isSubmitting ? 'Saving...' : 'Save changes',
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
