import 'package:flutter/foundation.dart';
import '../repositories/location_repository.dart';
import '../repositories/session_repository.dart';

class PunchInViewModel extends ChangeNotifier {
  final SessionRepository _sessions;
  final LocationRepository _location;
  PunchInViewModel(this._sessions, this._location);

  bool isLoading = false;
  String? error;
  double? distance;
  PunchResult? result;

  Stream<AttendanceSession?> sessionStream(String classId) =>
      _sessions.latestSession(classId);

  Future<void> punch(AttendanceSession s) async {
    isLoading = true;
    error = null;
    result = null;
    notifyListeners();
    try {
      final p = await _location.currentPosition();
      if (p.isMocked) {
        error = 'Fake location detected. Punch-in refused.';
      } else {
        distance = _location.distanceBetween(p.lat, p.lng, s.lat, s.lng);
        result = await _sessions.punchIn(s, p.lat, p.lng, distance!);
      }
    } on LocationException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Something went wrong. Check your internet and try again.';
    }
    isLoading = false;
    notifyListeners();
  }
}