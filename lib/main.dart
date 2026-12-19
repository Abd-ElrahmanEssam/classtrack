import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'repositories/auth_repository.dart';
import 'repositories/class_repository.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/class_viewmodel.dart';
import 'views/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => AuthViewModel(FirebaseAuthRepository())),
        ChangeNotifierProvider(
            create: (_) => ClassViewModel(FirebaseClassRepository())),
      ],
      child: const MaterialApp(home: LoginScreen()),
    ),
  );
}