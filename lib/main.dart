import 'dart:async';

import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/app_session_sync_service.dart';
import 'package:dogality/core/services/storage_service.dart';
import 'package:dogality/core/services/update_service.dart';
import 'package:dogality/dogality_app.dart';
import 'package:dogality/firebase_options.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  final bindings = WidgetsFlutterBinding.ensureInitialized();

  FlutterNativeSplash.preserve(widgetsBinding: bindings);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Released iOS builds configure App Attest before Flutter plugins start.
  if (kDebugMode || kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
    await FirebaseAppCheck.instance.activate(
      providerApple: kDebugMode
          ? const AppleDebugProvider(
              debugToken: '90b27ffd-0dfa-4030-9c2a-26dcbe1e4938',
            )
          : const AppleAppAttestProvider(),
    );
  }

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance
        .recordError(error, stack, fatal: true)
        .ignore();
    return true;
  };

  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: kIsWeb
        ? HydratedStorageDirectory.web
        : HydratedStorageDirectory((await getTemporaryDirectory()).path),
  );

  await initInjectionContainer();

  await sl<StorageService>().init();
  await sl<UpdateService>().init();

  FlutterNativeSplash.remove();

  runApp(const DogalityApp());
  unawaited(sl<AppSessionSyncService>().sync());
}
