import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/auth/presentation/pages/login_page.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_active_sessions_section.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_past_sessions_section.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class FamilyQuizEntryScreen extends HookWidget {
  const FamilyQuizEntryScreen({
    super.key,
    this.prefilledSessionCode,
    this.autoOpenJoinDialog = false,
  });

  final String? prefilledSessionCode;
  final bool autoOpenJoinDialog;

  @override
  Widget build(BuildContext context) {
    final joinDialogAutoOpened = useState(false);

    useEffect(
      () {
        sl<AnalyticsService>().logFamilyQuizViewed().ignore();
        return null;
      },
      const [],
    );

    useEffect(
      () {
        if (!joinDialogAutoOpened.value &&
            autoOpenJoinDialog &&
            prefilledSessionCode != null &&
            prefilledSessionCode!.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (context.mounted) {
              await const _EntryBody().showJoinDialog(
                context,
                prefilledSessionCode: prefilledSessionCode,
              );

              joinDialogAutoOpened.value = true;
            }
          });
        }

        return null;
      },
      [autoOpenJoinDialog, prefilledSessionCode],
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Family Quiz'),
      ),
      body: BlocBuilder<FamilyQuizSessionCubit, FamilyQuizSessionState>(
        builder: (context, state) {
          if (state is FamilyQuizSessionLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return const _EntryBody();
        },
      ),
      bottomNavigationBar: const _EntryActionsBar(),
    );
  }
}

class _EntryBody extends StatelessWidget {
  const _EntryBody();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user = FirebaseAuth.instance.currentUser;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                const SizedBox(height: 16),
                const Icon(
                  Icons.people_rounded,
                  size: 72,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  'Find Your Family\nSoulMutt',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Everyone answers the quiz on their own device.\nWe find the breed that fits your whole family.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            if (user != null) ...[
              const SizedBox(height: 24),
              FamilyQuizActiveSessionsSection(userId: user.uid),
              const SizedBox(height: 20),
              FamilyQuizPastSessionsSection(userId: user.uid),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> _showLoginGate(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              size: 40,
              color: AppColors.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Sign in required',
              style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Family Quiz requires an account so your session is saved and you can resume it later.',
              style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () async {
                Navigator.of(sheetContext).pop();
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LoginPage(),
                    settings: const RouteSettings(name: 'LoginPage'),
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Sign in / Create account'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context) async {
    final nameController = TextEditingController();
    final cubit = context.read<FamilyQuizSessionCubit>();
    var isSubmitting = false;
    String? errorMessage;

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (sheetContext) => StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 24,
                  right: 24,
                  top: 24,
                  bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 32,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Create Family Session',
                      style: Theme.of(sheetContext).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Start the shared session, invite your household, then answer on your own devices.',
                      style: Theme.of(
                        sheetContext,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      enabled: !isSubmitting,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) {
                        if (errorMessage != null) {
                          setSheetState(() => errorMessage = null);
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Your name',
                        hintText: 'e.g. Anna',
                      ),
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 12),
                      _FormErrorMessage(message: errorMessage!),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final displayName = nameController.text.trim();
                              if (displayName.isEmpty) {
                                setSheetState(
                                  () => errorMessage =
                                      'Enter your name to continue.',
                                );
                                return;
                              }

                              setSheetState(() {
                                isSubmitting = true;
                                errorMessage = null;
                              });
                              final created = await cubit.createAndHostSession(
                                deviceId: _deviceId(),
                                displayName: displayName,
                              );
                              if (!sheetContext.mounted) return;
                              if (created) {
                                Navigator.of(sheetContext).pop();
                                return;
                              }
                              setSheetState(() {
                                isSubmitting = false;
                                errorMessage = _currentErrorMessage(cubit);
                              });
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Create session'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    } finally {
      nameController.dispose();
    }
  }

  Future<void> showJoinDialog(
    BuildContext context, {
    String? prefilledSessionCode,
  }) async {
    final codeController = TextEditingController(text: prefilledSessionCode);
    final nameController = TextEditingController();
    final cubit = context.read<FamilyQuizSessionCubit>();
    var isSubmitting = false;
    String? errorMessage;

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (sheetContext) => StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 24,
                  right: 24,
                  top: 24,
                  bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 32,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Join Family Session',
                      style: Theme.of(sheetContext).textTheme.titleLarge
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      prefilledSessionCode == null
                          ? 'Enter the session code and your name to join.'
                          : 'You were invited to this session. Add your name to join it.',
                      style: Theme.of(sheetContext).textTheme.bodyMedium
                          ?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      enabled: prefilledSessionCode == null,
                      controller: codeController,
                      textCapitalization: TextCapitalization.characters,
                      maxLength: 8,
                      onChanged: (_) {
                        if (errorMessage != null) {
                          setSheetState(() => errorMessage = null);
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Session code',
                        hintText: 'e.g. AB12CD',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameController,
                      enabled: !isSubmitting,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) {
                        if (errorMessage != null) {
                          setSheetState(() => errorMessage = null);
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Your name',
                        hintText: 'e.g. Chris',
                      ),
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 12),
                      _FormErrorMessage(message: errorMessage!),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final code = codeController.text.trim();
                              final name = nameController.text.trim();

                              if (code.length < 4 || name.isEmpty) {
                                setSheetState(
                                  () => errorMessage = name.isEmpty
                                      ? 'Enter your name to continue.'
                                      : 'Enter the full session code.',
                                );
                                return;
                              }
                              setSheetState(() {
                                isSubmitting = true;
                                errorMessage = null;
                              });
                              final joined = await cubit.joinWithCode(
                                sessionCode: code,
                                deviceId: _deviceId(),
                                displayName: name,
                              );
                              if (!sheetContext.mounted) return;
                              if (joined) {
                                Navigator.of(sheetContext).pop();
                                return;
                              }
                              setSheetState(() {
                                isSubmitting = false;
                                errorMessage = _currentErrorMessage(cubit);
                              });
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Join session'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    } finally {
      codeController.dispose();
      nameController.dispose();
    }
  }
}

String _currentErrorMessage(FamilyQuizSessionCubit cubit) {
  final currentState = cubit.state;
  if (currentState is FamilyQuizSessionError) {
    return currentState.message;
  }
  return 'Could not save your session. Check your connection and try again.';
}

class _FormErrorMessage extends StatelessWidget {
  const _FormErrorMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.errorContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      message,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onErrorContainer,
      ),
    ),
  );
}

String _deviceId() {
  final user = FirebaseAuth.instance.currentUser;
  return user!.uid;
}

class _EntryActionsBar extends StatelessWidget {
  const _EntryActionsBar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          border: Border(
            top: BorderSide(
              color: isDark ? Colors.white12 : Colors.black12,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: () async {
                if (FirebaseAuth.instance.currentUser == null) {
                  await const _EntryBody()._showLoginGate(context);
                  return;
                }

                await const _EntryBody()._showCreateDialog(context);
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Create Session',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () async {
                if (FirebaseAuth.instance.currentUser == null) {
                  await const _EntryBody()._showLoginGate(context);
                  return;
                }

                await const _EntryBody().showJoinDialog(context);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Join with Code',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
