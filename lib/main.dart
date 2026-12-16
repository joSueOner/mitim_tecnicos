import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/storage/session_storage.dart';
import 'features/auth/services/google_auth_service.dart';
import 'features/auth/services/logout_hooks.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    logoutExtraHook = () => GoogleAuthService().signOut();
  } catch (e) {
    debugPrint('Firebase init warning: $e');
  }

  await SessionStorage.instance.init();
  runApp(const MitimTecnicosApp());
}
