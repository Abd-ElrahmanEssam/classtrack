import 'package:classtrack/repositories/location_repository.dart';
import 'package:classtrack/repositories/session_repository.dart';
import 'package:classtrack/utils/geo_rules.dart';

AttendanceSession makeSession({int mode = 1, int minutes = 2, double radius = 25}) {
  final now = DateTime.now();
  return AttendanceSession(
    id: 's1',
    classId: 'c1',
    teacherId: 't1',
    mode: mode,
    radius: radius,
    lat: 30.0,
    lng: 31.0,
    startTime: now,
    expiryTime: now.add(Duration(minutes: minutes)),
  );
}

class FakeSessionRepository implements SessionRepository {
  final Set<String> recorded = {};
  int saveCalls = 0;
  AttendanceSession? current;
  List<QuizQuestion> quiz = List.generate(
    5,
        (i) => QuizQuestion('Question ${i + 1}',
        ['${i + 1}-A', '${i + 1}-B', '${i + 1}-C', '${i + 1}-D'], 0),
  );

  Future<PunchResult> _save(AttendanceSession s, double distance) async {
    if (!isSessionActive(DateTime.now(), s.expiryTime)) {
      return PunchResult.expired;
    }
    if (!isWithinRadius(distance, s.radius)) return PunchResult.outside;
    if (!canRecord(recorded.contains(s.id))) return PunchResult.alreadyRecorded;
    recorded.add(s.id);
    saveCalls++;
    return PunchResult.accepted;
  }

  @override
  Future<PunchResult> punchIn(
      AttendanceSession s, double lat, double lng, double distance) =>
      _save(s, distance);

  @override
  Future<PunchResult> submitQuiz(AttendanceSession s, int score, double lat,
      double lng, double distance) =>
      _save(s, distance);

  @override
  Stream<AttendanceSession?> latestSession(String classId) =>
      Stream.value(current);

  @override
  Future<List<QuizQuestion>> questions(String sessionId) async => quiz;

  @override
  Stream<List<AttendanceEntry>> records(String sessionId) => Stream.value([]);

  @override
  Future<void> startSession(String classId, int mode, double radius,
      double lat, double lng) async {}
}

class FakeLocationRepository implements LocationRepository {
  final AppPosition position;
  final double distance;
  final LocationException? error;

  FakeLocationRepository({AppPosition? position, this.distance = 5, this.error})
      : position = position ?? AppPosition(30.0, 31.0, 5, false);

  @override
  Future<AppPosition> currentPosition() async {
    if (error != null) throw error!;
    return position;
  }

  @override
  double distanceBetween(double lat1, double lng1, double lat2, double lng2) =>
      distance;
}