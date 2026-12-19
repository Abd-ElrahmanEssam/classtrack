import 'package:flutter/foundation.dart';
import '../repositories/location_repository.dart';
import '../repositories/session_repository.dart';

class TeacherSessionViewModel extends ChangeNotifier {
  final SessionRepository _sessions;
  final LocationRepository _location;
  TeacherSessionViewModel(this._sessions, this._location);

  bool isLoading = false;
  String? message;
  String? error;

  Future<void> start(String classId, double radius, int mode) async {
    isLoading = true;
    message = null;
    error = null;
    notifyListeners();
    try {
      final p = await _location.currentPosition();
      await _sessions.startSession(classId, mode, radius, p.lat, p.lng);
      message = 'Session started. It lasts 2 minutes.';
    } on LocationException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Could not start the session. Check your internet.';
    }
    isLoading = false;
    notifyListeners();
  }
}