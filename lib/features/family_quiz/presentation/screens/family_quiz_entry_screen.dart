import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/auth/presentation/pages/login_page.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session_lookup.dart';
import 'package:dogality/features/family_quiz/domain/usecases/watch_active_family_quiz_sessions.dart';
import 'package:dogality/features/family_quiz/domain/usecases/watch_past_family_quiz_sessions.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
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
    useEffect(
      () {
        if (autoOpenJoinDialog && prefilledSessionCode != null && prefilledSessionCode!.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (context.mounted) {
              await _EntryBody(prefilledSessionCode: prefilledSessionCode).showJoinDialog(context);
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
          return _EntryBody(prefilledSessionCode: prefilledSessionCode);
        },
      ),
      bottomNavigationBar: const _EntryActionsBar(),
    );
  }
}

class _EntryBody extends StatelessWidget {
  const _EntryBody({this.prefilledSessionCode});

  final String? prefilledSessionCode;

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
              _ActiveSessionsSection(userId: user.uid),
              const SizedBox(height: 20),
              _PastSessionsSection(userId: user.uid),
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
            const Icon(Icons.lock_outline_rounded, size: 40, color: AppColors.primary),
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

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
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
              style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter your name so others know who created the session.',
              style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Your name',
                hintText: 'e.g. Anna',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () async {
                final displayName = nameController.text.trim();
                if (displayName.isEmpty) return;

                Navigator.of(sheetContext).pop();

                await cubit.createAndHostSession(
                  deviceId: _deviceId(),
                  displayName: displayName,
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> showJoinDialog(BuildContext context) async {
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    final cubit = context.read<FamilyQuizSessionCubit>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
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
              style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter the session code and your name to join.',
              style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: codeController,
              textCapitalization: TextCapitalization.characters,
              maxLength: 8,
              decoration: const InputDecoration(
                labelText: 'Session code',
                hintText: 'e.g. AB12CD',
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Your name',
                hintText: 'e.g. Chris',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () async {
                final code = codeController.text.trim();
                final name = nameController.text.trim();

                if (code.isEmpty || name.isEmpty) return;

                Navigator.of(sheetContext).pop();

                await cubit.joinWithCode(
                  sessionCode: code,
                  deviceId: _deviceId(),
                  displayName: name,
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Join'),
            ),
          ],
        ),
      ),
    );
  }
}

String _deviceId() {
  final user = FirebaseAuth.instance.currentUser;
  return user!.uid;
}

class _ActiveSessionsSection extends StatelessWidget {
  const _ActiveSessionsSection({
    required this.userId,
  });

  final String userId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return StreamBuilder<List<FamilyQuizSessionLookup>>(
      stream: sl<WatchActiveFamilyQuizSessions>().call(userId: userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.white12 : Colors.black12,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline_rounded, color: Colors.red[400], size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Could not load active sessions.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final sessions = snapshot.data ?? const <FamilyQuizSessionLookup>[];
        if (sessions.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.white12 : Colors.black12,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your active sessions',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your active family sessions will appear here once you create or join one while signed in.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your active sessions',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ...sessions.map((session) => _ActiveSessionCard(session: session)),
          ],
        );
      },
    );
  }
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

class _PastSessionsSection extends StatelessWidget {
  const _PastSessionsSection({
    required this.userId,
  });

  final String userId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return StreamBuilder<List<FamilyQuizSessionLookup>>(
      stream: sl<WatchPastFamilyQuizSessions>().call(userId: userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.white12 : Colors.black12,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline_rounded, color: Colors.red[400], size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Could not load past family quizzes.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final sessions = snapshot.data ?? const <FamilyQuizSessionLookup>[];
        if (sessions.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.white12 : Colors.black12,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Past family quizzes',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your completed family quizzes will appear here once your first session is finished.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Past family quizzes',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ...sessions.map((session) => _PastSessionCard(session: session)),
          ],
        );
      },
    );
  }
}

class _PastSessionCard extends StatelessWidget {
  const _PastSessionCard({
    required this.session,
  });

  final FamilyQuizSessionLookup session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black12,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Code ${session.code}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _StatusChip(status: session.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${session.participantCount} participants · Finished ${_formatPastSessionDate(session.updatedAt)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () async {},
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
              ),
              child: const Text('View results'),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatPastSessionDate(DateTime dateTime) {
  final date = dateTime.toLocal();
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final year = date.year;
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');

  return '$day.$month.$year, $hour:$minute';
}

class _ActiveSessionCard extends StatelessWidget {
  const _ActiveSessionCard({
    required this.session,
  });

  final FamilyQuizSessionLookup session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cubit = context.read<FamilyQuizSessionCubit>();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black12,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Code ${session.code}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _StatusChip(status: session.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${session.participantCount} participant${session.participantCount == 1 ? '' : 's'} • ${session.role}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Expires ${_formatDateTime(session.expiresAt)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark ? Colors.grey[500] : Colors.grey[700],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () async {
                final user = FirebaseAuth.instance.currentUser;
                final deviceId = user?.uid;
                if (deviceId == null || deviceId.isEmpty) return;

                await cubit.resumeSession(
                  sessionId: session.sessionId,
                  deviceId: deviceId,
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Resume session'),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDateTime(DateTime value) {
    final date = value.toLocal();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${date.day}.${date.month}.${date.year} $hour:$minute';
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.status,
  });

  final FamilyQuizSessionStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      FamilyQuizSessionStatus.waiting => Colors.orange,
      FamilyQuizSessionStatus.inProgress => AppColors.primary,
      FamilyQuizSessionStatus.analyzing => Colors.purple,
      FamilyQuizSessionStatus.completed => Colors.green,
      FamilyQuizSessionStatus.expired => Colors.red,
    };

    final label = switch (status) {
      FamilyQuizSessionStatus.waiting => 'Lobby',
      FamilyQuizSessionStatus.inProgress => 'In progress',
      FamilyQuizSessionStatus.analyzing => 'Analyzing',
      FamilyQuizSessionStatus.completed => 'Completed',
      FamilyQuizSessionStatus.expired => 'Expired',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
