import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../shelters/presentation/cubit/shelter_session_cubit.dart';
import '../cubit/create_offer_cubit.dart';

class CreateOfferPage extends StatefulWidget {
  const CreateOfferPage({super.key});

  @override
  State<CreateOfferPage> createState() => _CreateOfferPageState();
}

class _CreateOfferPageState extends State<CreateOfferPage> {
  final _formKey = GlobalKey<FormState>();
  final _dogNameController = TextEditingController();
  final _breedTagsController = TextEditingController();
  final _ageYearsController = TextEditingController(text: '0');
  final _ageMonthsController = TextEditingController(text: '0');
  final _cityController = TextEditingController();
  final _regionController = TextEditingController();
  final _temperamentTagsController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _healthNotesController = TextEditingController();

  String _sex = 'male';
  String _size = 'medium';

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
    return BlocBuilder<ShelterSessionCubit, ShelterSessionState>(
      builder: (context, shelterState) {
        final shelter = shelterState.shelter;

        if (shelter == null) {
          return const Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(child: Text('Shelter context is missing.')),
          );
        }

        return BlocProvider(
          create: (_) => CreateOfferCubit(context.read()),
          child: BlocListener<CreateOfferCubit, CreateOfferState>(
            listener: (context, state) {
              if (state.status == CreateOfferStatus.success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Offer created successfully')),
                );
                context.go('/offers');
              }

              if (state.status == CreateOfferStatus.failure && state.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.errorMessage!)),
                );
              }
            },
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Create adoption offer',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add a new dog for ${shelter.name}.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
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
                                        hintText: 'e.g. beagle,mix',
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
                                        DropdownMenuItem(
                                          value: 'male',
                                          child: Text('Male'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'female',
                                          child: Text('Female'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'unknown',
                                          child: Text('Unknown'),
                                        ),
                                      ],
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() => _sex = value);
                                        }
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
                                        DropdownMenuItem(
                                          value: 'small',
                                          child: Text('Small'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'medium',
                                          child: Text('Medium'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'large',
                                          child: Text('Large'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'giant',
                                          child: Text('Giant'),
                                        ),
                                      ],
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() => _size = value);
                                        }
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
                                      validator: (value) =>
                                          value == null || value.trim().isEmpty ? 'City is required' : null,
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
                              TextFormField(
                                controller: _temperamentTagsController,
                                decoration: const InputDecoration(
                                  labelText: 'Temperament tags',
                                  hintText: 'e.g. friendly,calm,good with kids',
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
                                child: BlocBuilder<CreateOfferCubit, CreateOfferState>(
                                  builder: (context, state) {
                                    final isSubmitting = state.status == CreateOfferStatus.submitting;

                                    return FilledButton(
                                      onPressed: isSubmitting
                                          ? null
                                          : () {
                                              if (!_formKey.currentState!.validate()) {
                                                return;
                                              }

                                              context.read<CreateOfferCubit>().submit(
                                                    shelterId: shelter.id,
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
                                                    description: _descriptionController.text,
                                                    healthNotes: _healthNotesController.text,
                                                  );
                                            },
                                      child: Text(
                                        isSubmitting ? 'Saving...' : 'Save offer',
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
          ),
        );
      },
    );
  }
}
