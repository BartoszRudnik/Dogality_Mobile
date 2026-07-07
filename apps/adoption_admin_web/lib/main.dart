import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'core/di/injection_container.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/shelters/presentation/cubit/shelter_session_cubit.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await FirebaseAppCheck.instance.activate(
    providerWeb: ReCaptchaV3Provider('6LdxvUgtAAAAAKPxaeZQHomiQCyHFKovDSh_2rrc'),
  );

  await initInjectionContainer();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) => sl<AuthCubit>()..checkAuth(),
        ),
        BlocProvider<ShelterSessionCubit>(
          create: (_) => sl<ShelterSessionCubit>(),
        ),
      ],
      child: const _AuthToShelterBridge(
        child: AdoptionAdminWebApp(),
      ),
    ),
  );
}

class _AuthToShelterBridge extends StatelessWidget {
  const _AuthToShelterBridge({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) => previous.status != current.status || previous.userId != current.userId,
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated && state.userId != null) {
          context.read<ShelterSessionCubit>().resolveForUser(state.userId!);
        }

        if (state.status == AuthStatus.unauthenticated) {
          context.read<ShelterSessionCubit>().clear();
        }
      },
      child: child,
    );
  }
}
