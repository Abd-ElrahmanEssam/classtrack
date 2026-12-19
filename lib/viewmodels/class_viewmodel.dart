import 'package:flutter/foundation.dart';
import '../repositories/class_repository.dart';

class ClassViewModel extends ChangeNotifier {
  final ClassRepository _repo;
  ClassViewModel(this._repo);

  bool isLoading = false;
  String? message;
  String? error;

  Stream<List<ClassItem>> get teacherClasses => _repo.teacherClasses();
  Stream<List<ClassItem>> get studentClasses => _repo.studentClasses();

  Future<void> createClass(String name) async {
    await _run(() async {
      final code = await _repo.createClass(name);
      message = 'Class created. Join code: $code';
    });
  }

  Future<void> joinClass(String code) async {
    await _run(() async {
      final name = await _repo.joinClass(code);
      message = 'Joined $name';
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    isLoading = true;
    message = null;
    error = null;
    notifyListeners();
    try {
      await action();
    } catch (e) {
      error = 'Could not complete. Check the code and your internet.';
    }
    isLoading = false;
    notifyListeners();
  }
}