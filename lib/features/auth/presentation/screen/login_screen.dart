import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/auth/presentation/cubit/login_cubit.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginScreen extends HookWidget {
  const LoginScreen({this.analyticsSource, super.key});

  final String? analyticsSource;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final headlineColor = isDark
        ? AppColors.textDarkPrimary
        : AppColors.textLightPrimary;
    final subheadColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final linkTextColor = isDark ? Colors.white : Colors.black;

    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();
    final isLoginMode = useState(false);
    final formKey = useMemoized(GlobalKey<FormState>.new);

    final submit = useCallback(() {
      if (formKey.currentState?.validate() ?? false) {
        final email = emailController.text.trim();
        final password = passwordController.text.trim();

        if (isLoginMode.value) {
          context
              .read<LoginCubit>()
              .logInWithCredentials(email: email, password: password)
              .ignore();
        } else {
          context
              .read<LoginCubit>()
              .signUpWithCredentials(email: email, password: password)
              .ignore();
        }
      }
    }, [isLoginMode.value, emailController, passwordController]);

    return BlocListener<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state.status == LoginStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  _localizedAuthError(context, state.errorMessage),
                ),
                backgroundColor: AppColors.error,
              ),
            );
          context.read<LoginCubit>().clearError();
        }

        if (state.status == LoginStatus.success) {
          final source = analyticsSource;
          if (source != null) {
            sl<AnalyticsService>().logAccountCompleted(source: source).ignore();
          }
          Navigator.of(context).pop();
        }
      },
      child: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Text(
                isLoginMode.value
                    ? context.l10n.authWelcomeBack
                    : context.l10n.authSaveDecisionPlan,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: headlineColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isLoginMode.value
                    ? context.l10n.authRecoverPurchases
                    : context.l10n.authKeepPlanAvailable,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: subheadColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                style: theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  labelText: context.l10n.authEmailAddress,
                  labelStyle: TextStyle(color: subheadColor),
                  prefixIcon: Icon(
                    Icons.email_outlined,
                    color: subheadColor,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(12),
                    ),
                    borderSide: BorderSide(
                      color: isDark ? Colors.grey[700]! : Colors.grey,
                    ),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    borderSide: BorderSide(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                validator: (value) {
                  if (value == null || !value.contains('@')) {
                    return context.l10n.authEmailInvalid;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: passwordController,
                obscureText: true,
                style: theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  labelText: context.l10n.authPassword,
                  labelStyle: TextStyle(color: subheadColor),
                  prefixIcon: Icon(Icons.lock_outline, color: subheadColor),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(12),
                    ),
                    borderSide: BorderSide(
                      color: isDark ? Colors.grey[700]! : Colors.grey,
                    ),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    borderSide: BorderSide(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.length < 6) {
                    return context.l10n.authPasswordInvalid;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              BlocBuilder<LoginCubit, LoginState>(
                builder: (context, state) {
                  if (state.status == LoginStatus.submitting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return FilledButton(
                    onPressed: submit,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      isLoginMode.value
                          ? context.l10n.authSignIn
                          : context.l10n.authSignUp,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      context.l10n.authOr,
                      style: TextStyle(color: subheadColor, fontSize: 12),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 24),
              SignInWithAppleButton(
                onPressed: () => context.read<LoginCubit>().logInWithApple(),
                height: 50,
                borderRadius: const BorderRadius.all(Radius.circular(12)),
                text: isLoginMode.value
                    ? context.l10n.authAppleSignIn
                    : context.l10n.authAppleSignUp,
                style: isDark
                    ? SignInWithAppleButtonStyle.white
                    : SignInWithAppleButtonStyle.black,
              ),
              const SizedBox(height: 32),
              TextButton(
                onPressed: () {
                  isLoginMode.value = !isLoginMode.value;
                },
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(color: linkTextColor),
                    children: [
                      TextSpan(
                        text: isLoginMode.value
                            ? context.l10n.authNoAccount
                            : context.l10n.authHasAccount,
                      ),
                      TextSpan(
                        text: isLoginMode.value
                            ? context.l10n.authSignUp
                            : context.l10n.authSignIn,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!isLoginMode.value)
                Column(
                  children: [
                    const SizedBox(height: 24),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: subheadColor,
                        ),
                        children: [
                          TextSpan(text: context.l10n.authRegistrationPrefix),
                          TextSpan(
                            text: context.l10n.termsOfService,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () async {
                                await _launchUrl(
                                  'https://bartoszrudnik.github.io/dogality/terms_of_service',
                                  context,
                                );
                              },
                          ),
                          TextSpan(text: context.l10n.authAnd),
                          TextSpan(
                            text: context.l10n.authPrivacyPolicySentenceEnd,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () async {
                                await _launchUrl(
                                  'https://bartoszrudnik.github.io/dogality/privacy_policy',
                                  context,
                                );
                              },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchUrl(String url, BuildContext context) async {
    final uri = Uri.parse(url);
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch $url');
      }
    } on Exception catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.couldNotLaunchUrl,
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.fixed,
            action: SnackBarAction(
              label: context.l10n.commonOk,
              textColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
      }
    }
  }
}

String _localizedAuthError(BuildContext context, String? errorCode) =>
    switch (errorCode) {
      'userNotFound' => context.l10n.authUserNotFound,
      'wrongPassword' => context.l10n.authWrongPassword,
      'emailInUse' => context.l10n.authEmailInUse,
      'invalidEmail' => context.l10n.authInvalidEmail,
      'signInCancelled' => context.l10n.authSignInCancelled,
      _ => context.l10n.authError,
    };
