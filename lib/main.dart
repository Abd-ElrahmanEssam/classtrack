import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'repositories/auth_repository.dart';
import 'repositories/class_repository.dart';
import 'repositories/location_repository.dart';
import 'repositories/session_repository.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/class_viewmodel.dart';
import 'viewmodels/session_viewmodel.dart';
import 'views/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        Provider<SessionRepository>(create: (_) => FirebaseSessionRepository()),
        Provider<LocationRepository>(
            create: (_) => GeolocatorLocationRepository()),
        ChangeNotifierProvider(
            create: (_) => AuthViewModel(FirebaseAuthRepository())),
        ChangeNotifierProvider(
            create: (_) => ClassViewModel(FirebaseClassRepository())),
        ChangeNotifierProvider(
            create: (ctx) => TeacherSessionViewModel(
                ctx.read<SessionRepository>(), ctx.read<LocationRepository>())),
      ],
      child: const MaterialApp(home: LoginScreen()),
    ),
  );
}