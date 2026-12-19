import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract class AuthRepository {
  Future<String> signUp(String name, String studentId, String email,
      String password, String role);
  Future<String> signIn(String email, String password); // returns the role
  Future<void> signOut();
  Future<Map<String, String>> profile();
}

class FirebaseAuthRepository implements AuthRepository {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  @override
  Future<String> signUp(String name, String studentId, String email,
      String password, String role) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'studentId': studentId,
      'email': email,
      'role': role,
    });
    return role;
  }

  @override
  Future<String> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    final doc = await _db.collection('users').doc(cred.user!.uid).get();
    return (doc.data()?['role'] as String?) ?? 'student';
  }

  @override
  Future<Map<String, String>> profile() async {
    final user = _auth.currentUser!;
    final d = (await _db.collection('users').doc(user.uid).get()).data() ?? {};
    return {
      'name': (d['name'] ?? '').toString(),
      'studentId': (d['studentId'] ?? '').toString(),
      'email': user.email ?? '',
      'role': (d['role'] ?? '').toString(),
    };
  }

  @override
  Future<void> signOut() => _auth.signOut();
}