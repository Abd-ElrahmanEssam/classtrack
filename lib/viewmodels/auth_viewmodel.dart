import 'package:flutter/foundation.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repo;
  AuthViewModel(this._repo);

  bool isLoading = false;
  String? error;
  String? role;

  Future<void> signIn(String email, String password) =>
      _run(() => _repo.signIn(email, password));

  Future<void> signUp(String name, String studentId, String email,
      String password, String r) =>
      _run(() => _repo.signUp(name, studentId, email, password, r));

  Future<void> _run(Future<String> Function() action) async {
    isLoading = true;
    error = null;
    role = null;
    notifyListeners();
    try {
      role = await action();
    } catch (e) {
      error = 'Failed. Check your details and internet connection.';
    }
    isLoading = false;
    notifyListeners();
  }

  Map<String, String>? profile;

  Future<void> loadProfile() async {
    try {
      profile = await _repo.profile();
    } catch (_) {
      profile = null;
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    await _repo.signOut();
    role = null;
    profile = null;
    notifyListeners();
  }
}