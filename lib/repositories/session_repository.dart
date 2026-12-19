import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/geo_rules.dart';

class AttendanceSession {
  final String id, classId;
  final int mode;
  final double radius, lat, lng;
  final DateTime startTime, expiryTime;
  AttendanceSession({
    required this.id,
    required this.classId,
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
      mode: m['mode'],
      radius: (m['radius'] as num).toDouble(),
      lat: (m['lat'] as num).toDouble(),
      lng: (m['lng'] as num).toDouble(),
      startTime: (m['startTime'] as Timestamp).toDate(),
      expiryTime: (m['expiryTime'] as Timestamp).toDate(),
    );
  }
}

enum PunchResult { accepted, outside, expired, alreadyRecorded }

abstract class SessionRepository {
  Future<void> startSession(
      String classId, int mode, double radius, double lat, double lng);
  Stream<AttendanceSession?> latestSession(String classId);
  Future<PunchResult> punchIn(
      AttendanceSession s, double lat, double lng, double distance);
}

class FirebaseSessionRepository implements SessionRepository {
  final _db = FirebaseFirestore.instance;
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  @override
  Future<void> startSession(
      String classId, int mode, double radius, double lat, double lng) async {
    final start = DateTime.now();
    await _db.collection('attendance_sessions').add({
      'classId': classId,
      'teacherId': _uid,
      'mode': mode,
      'radius': radius,
      'lat': lat,
      'lng': lng,
      'startTime': Timestamp.fromDate(start),
      'expiryTime': Timestamp.fromDate(start.add(const Duration(minutes: 2))),
    });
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

  @override
  Future<PunchResult> punchIn(
      AttendanceSession s, double lat, double lng, double distance) async {
    if (!isSessionActive(DateTime.now(), s.expiryTime)) {
      return PunchResult.expired;
    }
    if (!isWithinRadius(distance, s.radius)) return PunchResult.outside;
    final ref = _db.collection('attendance_records').doc('${s.id}_$_uid');
    if ((await ref.get()).exists) return PunchResult.alreadyRecorded;
    await ref.set({
      'sessionId': s.id,
      'classId': s.classId,
      'studentId': _uid,
      'time': Timestamp.now(),
      'lat': lat,
      'lng': lng,
      'distance': distance,
      'status': 'present',
      'quizScore': null,
    });
    return PunchResult.accepted;
  }
}