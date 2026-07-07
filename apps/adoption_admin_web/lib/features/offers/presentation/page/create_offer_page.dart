import 'package:adoption_admin_web/core/di/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';

import '../../../shelters/presentation/cubit/shelter_session_cubit.dart';
import '../cubit/create_offer_cubit.dart';

class CreateOfferPage extends HookWidget {
  const CreateOfferPage({super.key});

  List<String> _splitTags(String raw) {
    return raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  @override
  Widget build(BuildContext context) {
    final formKey = useMemoized(GlobalKey<FormState>.new);

    final dogNameController = useTextEditingController();
    final breedTagsController = useTextEditingController();
    final ageYearsController = useTextEditingController(text: '0');
    final ageMonthsController = useTextEditingController(text: '0');
    final cityController = useTextEditingController();
    final regionController = useTextEditingController();
    final temperamentTagsController = useTextEditingController();
    final descriptionController = useTextEditingController();
    final healthNotesController = useTextEditingController();

    final sex = useState('male');
    final size = useState('medium');

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocBuilder<ShelterSessionCubit, ShelterSessionState>(
      builder: (context, shelterState) {
        final shelter = shelterState.shelter;

        if (shelter == null) {
          return const Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(child: Text('Shelter context is missing.')),
          );
        }

        return BlocProvider<CreateOfferCubit>(
          create: (_) => sl(),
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
                          color: colorScheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: colorScheme.outline),
                        ),
                        child: Form(
                          key: formKey,
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: dogNameController,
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
                                      controller: breedTagsController,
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
                                      controller: ageYearsController,
                                      decoration: const InputDecoration(
                                        labelText: 'Age years',
                                      ),
                                      keyboardType: TextInputType.number,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: TextFormField(
                                      controller: ageMonthsController,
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
                                      initialValue: sex.value,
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
                                          sex.value = value;
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      initialValue: size.value,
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
                                          size.value = value;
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
                                      controller: cityController,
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
                                      controller: regionController,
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
                                controller: temperamentTagsController,
                                decoration: const InputDecoration(
                                  labelText: 'Temperament tags',
                                  hintText: 'e.g. friendly,calm,good with kids',
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: descriptionController,
                                maxLines: 4,
                                decoration: const InputDecoration(
                                  labelText: 'Description',
                                  alignLabelWithHint: true,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: healthNotesController,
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
                                              if (!formKey.currentState!.validate()) {
                                                return;
                                              }

                                              context.read<CreateOfferCubit>().submit(
                                                    shelterId: shelter.id,
                                                    dogName: dogNameController.text.trim(),
                                                    breedTags: _splitTags(
                                                      breedTagsController.text,
                                                    ),
                                                    ageYears: int.tryParse(
                                                          ageYearsController.text.trim(),
                                                        ) ??
                                                        0,
                                                    ageMonths: int.tryParse(
                                                          ageMonthsController.text.trim(),
                                                        ) ??
                                                        0,
                                                    size: size.value,
                                                    sex: sex.value,
                                                    city: cityController.text.trim(),
                                                    region: regionController.text.trim(),
                                                    temperamentTags: _splitTags(
                                                      temperamentTagsController.text,
                                                    ),
                                                    description: descriptionController.text,
                                                    healthNotes: healthNotesController.text,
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
