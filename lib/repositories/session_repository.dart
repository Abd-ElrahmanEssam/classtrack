import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/geo_rules.dart';

class AttendanceSession {
  final String id, classId, teacherId;
  final int mode;
  final double radius, lat, lng;
  final DateTime startTime, expiryTime;
  AttendanceSession({
    required this.id,
    required this.classId,
    required this.teacherId,
    required this.mode,
    required this.radius,
    required this.lat,
    required this.lng,
    required this.startTime,
    required this.expiryTime,
  });

  factory AttendanceSession.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    return AttendanceSession(
      id: d.id,
      classId: m['classId'],
      teacherId: m['teacherId'],
      mode: m['mode'],
      radius: (m['radius'] as num).toDouble(),
      lat: (m['lat'] as num).toDouble(),
      lng: (m['lng'] as num).toDouble(),
      startTime: (m['startTime'] as Timestamp).toDate(),
      expiryTime: (m['expiryTime'] as Timestamp).toDate(),
    );
  }
}

class QuizQuestion {
  final String text;
  final List<String> options;
  final int correct;
  QuizQuestion(this.text, this.options, this.correct);
}

class AttendanceEntry {
  final String name, code, status;
  final double distance;
  final int? quizScore;
  AttendanceEntry(
      this.name, this.code, this.status, this.distance, this.quizScore);
}

enum PunchResult { accepted, outside, expired, alreadyRecorded }

abstract class SessionRepository {
  Future<void> startSession(
      String classId, int mode, double radius, double lat, double lng);
  Stream<AttendanceSession?> latestSession(String classId);
  Future<PunchResult> punchIn(
      AttendanceSession s, double lat, double lng, double distance);
  Future<List<QuizQuestion>> questions(String sessionId);
  Future<PunchResult> submitQuiz(AttendanceSession s, int score, double lat,
      double lng, double distance);
  Stream<List<AttendanceEntry>> records(String sessionId);
}

final List<QuizQuestion> _defaultQuiz = [
  QuizQuestion('Which widget animates colour changes automatically?',
      ['AnimatedContainer', 'Text', 'Scaffold', 'Column'], 0),
  QuizQuestion('Which pattern separates UI from logic?',
      ['SQL', 'MVVM', 'HTTP', 'JSON'], 1),
  QuizQuestion('Which Firebase service stores documents?',
      ['Crashlytics', 'Cloud Messaging', 'Cloud Firestore', 'Analytics'], 2),
  QuizQuestion('Which protocol should the app use for network calls?',
      ['HTTP', 'FTP', 'Telnet', 'HTTPS'], 3),
  QuizQuestion('What must an AnimationController receive?',
      ['vsync', 'a database', 'a token', 'a file'], 0),
];

class FirebaseSessionRepository implements SessionRepository {
  final _db = FirebaseFirestore.instance;
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  @override
  Future<void> startSession(
      String classId, int mode, double radius, double lat, double lng) async {
    final start = DateTime.now();
    final ref = _db.collection('attendance_sessions').doc();
    final batch = _db.batch();
    batch.set(ref, {
      'classId': classId,
      'teacherId': _uid,
      'mode': mode,
      'radius': radius,
      'lat': lat,
      'lng': lng,
      'startTime': Timestamp.fromDate(start),
      'expiryTime': Timestamp.fromDate(start.add(const Duration(minutes: 2))),
    });
    if (mode == 2) {
      for (var i = 0; i < _defaultQuiz.length; i++) {
        final q = _defaultQuiz[i];
        batch.set(_db.collection('questions').doc(), {
          'sessionId': ref.id,
          'index': i,
          'text': q.text,
          'options': q.options,
          'correct': q.correct,
        });
      }
    }
    await batch.commit();
  }

  @override
  Stream<AttendanceSession?> latestSession(String classId) => _db
      .collection('attendance_sessions')
      .where('classId', isEqualTo: classId)
      .snapshots()
      .map((snap) {
    if (snap.docs.isEmpty) return null;
    final list = snap.docs.map(AttendanceSession.fromDoc).toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
    return list.first;
  });

  Future<PunchResult> _save(AttendanceSession s, double lat, double lng,
      double distance, int? score) async {
    if (!isSessionActive(DateTime.now(), s.expiryTime)) {
      return PunchResult.expired;
    }
    if (!isWithinRadius(distance, s.radius)) return PunchResult.outside;
    final ref = _db.collection('attendance_records').doc('${s.id}_$_uid');
    if (!canRecord((await ref.get()).exists)) return PunchResult.alreadyRecorded;
    final profile = (await _db.collection('users').doc(_uid).get()).data() ?? {};
    await ref.set({
      'sessionId': s.id,
      'classId': s.classId,
      'teacherId': s.teacherId,
      'studentId': _uid,
      'studentName': profile['name'] ?? '',
      'studentCode': profile['studentId'] ?? '',
      'time': Timestamp.now(),
      'lat': lat,
      'lng': lng,
      'distance': distance,
      'status': 'present',
      'quizScore': score,
    });
    return PunchResult.accepted;
  }

  @override
  Future<PunchResult> punchIn(
      AttendanceSession s, double lat, double lng, double distance) =>
      _save(s, lat, lng, distance, null);

  @override
  Future<PunchResult> submitQuiz(AttendanceSession s, int score, double lat,
      double lng, double distance) =>
      _save(s, lat, lng, distance, score);

  @override
  Future<List<QuizQuestion>> questions(String sessionId) async {
    final snap = await _db
        .collection('questions')
        .where('sessionId', isEqualTo: sessionId)
        .get();
    final docs = snap.docs.toList()
      ..sort((a, b) => (a['index'] as int).compareTo(b['index'] as int));
    return docs
        .map((d) => QuizQuestion(
        d['text'], List<String>.from(d['options']), d['correct'] as int))
        .toList();
  }

  @override
  Stream<List<AttendanceEntry>> records(String sessionId) => _db
      .collection('attendance_records')
      .where('sessionId', isEqualTo: sessionId)
      .where('teacherId', isEqualTo: _uid)
      .snapshots()
      .map((snap) => snap.docs
      .map((d) => AttendanceEntry(
    d['studentName'] ?? '',
    d['studentCode'] ?? '',
    d['status'] ?? '',
    (d['distance'] as num).toDouble(),
    d['quizScore'] as int?,
  ))
      .toList());
}