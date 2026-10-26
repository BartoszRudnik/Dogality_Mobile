import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/auth/presentation/pages/login_page.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/family_quiz/presentation/utils/family_quiz_error_localization.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_active_sessions_section.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_past_sessions_section.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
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

              if (context.mounted) {
                joinDialogAutoOpened.value = true;
              }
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
        title: Text(context.l10n.familyQuizTitle),
      ),
      body: DogalityContent(
        child: BlocBuilder<FamilyQuizSessionCubit, FamilyQuizSessionState>(
          builder: (context, state) {
            if (state is FamilyQuizSessionLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return const _EntryBody();
          },
        ),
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
                  context.l10n.familyQuizFindTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  context.l10n.familyQuizFindDescription,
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
              context.l10n.familyQuizSignInRequired,
              style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.familyQuizSignInRequiredDescription,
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
              child: Text(context.l10n.familyQuizSignInCreateAccount),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context) async {
    final cubit = context.read<FamilyQuizSessionCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CreateFamilySessionSheet(cubit: cubit),
    );
  }

  Future<void> showJoinDialog(
    BuildContext context, {
    String? prefilledSessionCode,
  }) async {
    final cubit = context.read<FamilyQuizSessionCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _JoinFamilySessionSheet(
        cubit: cubit,
        prefilledSessionCode: prefilledSessionCode,
      ),
    );
  }
}

class _CreateFamilySessionSheet extends StatefulWidget {
  const _CreateFamilySessionSheet({required this.cubit});

  final FamilyQuizSessionCubit cubit;

  @override
  State<_CreateFamilySessionSheet> createState() =>
      _CreateFamilySessionSheetState();
}

class _CreateFamilySessionSheetState extends State<_CreateFamilySessionSheet> {
  final _nameController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final displayName = _nameController.text.trim();
    if (displayName.isEmpty) {
      setState(() => _errorMessage = context.l10n.familyQuizEnterName);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final created = await widget.cubit.createAndHostSession(
      deviceId: _deviceId(),
      displayName: displayName,
    );
    if (!mounted) return;
    if (created) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _isSubmitting = false;
      _errorMessage = _currentErrorMessage(context, widget.cubit);
    });
  }

  @override
  Widget build(BuildContext context) {
    return _FamilySessionFormLayout(
      title: context.l10n.familyQuizCreateSession,
      description: context.l10n.familyQuizCreateSessionDescription,
      fields: TextField(
        controller: _nameController,
        autofocus: true,
        enabled: !_isSubmitting,
        textCapitalization: TextCapitalization.words,
        onChanged: (_) {
          if (_errorMessage != null) setState(() => _errorMessage = null);
        },
        decoration: InputDecoration(
          labelText: context.l10n.familyQuizYourName,
          hintText: context.l10n.familyQuizExampleAnna,
        ),
      ),
      errorMessage: _errorMessage,
      isSubmitting: _isSubmitting,
      submitLabel: context.l10n.familyQuizCreate,
      onSubmit: _isSubmitting ? null : _submit,
    );
  }
}

class _JoinFamilySessionSheet extends StatefulWidget {
  const _JoinFamilySessionSheet({
    required this.cubit,
    required this.prefilledSessionCode,
  });

  final FamilyQuizSessionCubit cubit;
  final String? prefilledSessionCode;

  @override
  State<_JoinFamilySessionSheet> createState() =>
      _JoinFamilySessionSheetState();
}

class _JoinFamilySessionSheetState extends State<_JoinFamilySessionSheet> {
  late final TextEditingController _codeController;
  final _nameController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(
      text: widget.prefilledSessionCode,
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _codeController.text.trim();
    final name = _nameController.text.trim();
    if (code.length < 4 || name.isEmpty) {
      setState(
        () => _errorMessage = name.isEmpty
            ? context.l10n.familyQuizEnterName
            : context.l10n.familyQuizEnterFullSessionCode,
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final joined = await widget.cubit.joinWithCode(
      sessionCode: code,
      deviceId: _deviceId(),
      displayName: name,
    );
    if (!mounted) return;
    if (joined) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _isSubmitting = false;
      _errorMessage = _currentErrorMessage(context, widget.cubit);
    });
  }

  @override
  Widget build(BuildContext context) {
    return _FamilySessionFormLayout(
      title: context.l10n.familyQuizJoinSession,
      description: widget.prefilledSessionCode == null
          ? context.l10n.familyQuizJoinSessionDescription
          : context.l10n.familyQuizJoinPrefilledDescription,
      fields: Column(
        children: [
          TextField(
            controller: _codeController,
            enabled: !_isSubmitting && widget.prefilledSessionCode == null,
            textCapitalization: TextCapitalization.characters,
            maxLength: 8,
            onChanged: (_) {
              if (_errorMessage != null) setState(() => _errorMessage = null);
            },
            decoration: InputDecoration(
              labelText: context.l10n.familyQuizSessionCode,
              hintText: context.l10n.familyQuizExampleSessionCode,
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            enabled: !_isSubmitting,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) {
              if (_errorMessage != null) setState(() => _errorMessage = null);
            },
            decoration: InputDecoration(
              labelText: context.l10n.familyQuizYourName,
              hintText: context.l10n.familyQuizExampleChris,
            ),
          ),
        ],
      ),
      errorMessage: _errorMessage,
      isSubmitting: _isSubmitting,
      submitLabel: context.l10n.familyQuizJoin,
      onSubmit: _isSubmitting ? null : _submit,
    );
  }
}

class _FamilySessionFormLayout extends StatelessWidget {
  const _FamilySessionFormLayout({
    required this.title,
    required this.description,
    required this.fields,
    required this.errorMessage,
    required this.isSubmitting,
    required this.submitLabel,
    required this.onSubmit,
  });

  final String title;
  final String description;
  final Widget fields;
  final String? errorMessage;
  final bool isSubmitting;
  final String submitLabel;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),
            fields,
            if (errorMessage != null) ...[
              const SizedBox(height: 12),
              _FormErrorMessage(message: errorMessage!),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onSubmit,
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
                  : Text(submitLabel),
            ),
          ],
        ),
      ),
    );
  }
}

String _currentErrorMessage(
  BuildContext context,
  FamilyQuizSessionCubit cubit,
) {
  final currentState = cubit.state;
  if (currentState is FamilyQuizSessionError) {
    return localizedFamilyQuizError(context, currentState.message);
  }
  return context.l10n.familyQuizCouldNotSave;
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
              child: Text(
                context.l10n.familyQuizCreate,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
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
              child: Text(
                context.l10n.familyQuizJoinWithCode,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
