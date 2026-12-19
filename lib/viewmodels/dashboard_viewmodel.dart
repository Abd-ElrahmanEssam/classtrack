import 'package:flutter/foundation.dart';
import '../repositories/session_repository.dart';

class DashboardViewModel extends ChangeNotifier {
  final SessionRepository _sessions;
  DashboardViewModel(this._sessions);

  Stream<AttendanceSession?> session(String classId) =>
      _sessions.latestSession(classId);

  Stream<List<AttendanceEntry>> records(String sessionId) =>
      _sessions.records(sessionId);
}