import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'home_screens.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _name = TextEditingController();
  final _studentId = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _isSignUp = false;
  String _role = 'student';

  @override
  void dispose() {
    _name.dispose();
    _studentId.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final vm = context.read<AuthViewModel>();
    if (_isSignUp) {
      await vm.signUp(_name.text.trim(), _studentId.text.trim(),
          _email.text.trim(), _pass.text, _role);
    } else {
      await vm.signIn(_email.text.trim(), _pass.text);
    }
    if (!mounted || vm.role == null) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
        vm.role == 'teacher' ? const TeacherHome() : const StudentHome(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('ClassTrack')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_isSignUp) ...[
            TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Full name')),
            TextField(
                controller: _studentId,
                decoration: const InputDecoration(labelText: 'Student ID')),
            DropdownButton<String>(
              value: _role,
              items: const [
                DropdownMenuItem(value: 'student', child: Text('Student')),
                DropdownMenuItem(value: 'teacher', child: Text('Teacher')),
              ],
              onChanged: (v) => setState(() => _role = v!),
            ),
          ],
          TextField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email')),
          TextField(
              controller: _pass,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password')),
          const SizedBox(height: 16),
          if (vm.error != null)
            Text(vm.error!, style: const TextStyle(color: Colors.red)),
          vm.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
              onPressed: _submit,
              child: Text(_isSignUp ? 'Sign up' : 'Sign in')),
          TextButton(
            onPressed: () => setState(() => _isSignUp = !_isSignUp),
            child: Text(_isSignUp
                ? 'Have an account? Sign in'
                : 'New user? Sign up'),
          ),
        ],
      ),
    );
  }
}