import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ClassItem {
  final String id;
  final String name;
  final String joinCode;
  ClassItem(this.id, this.name, this.joinCode);
}

abstract class ClassRepository {
  Future<String> createClass(String name); // returns the join code
  Future<String> joinClass(String code); // returns the class name
  Stream<List<ClassItem>> teacherClasses();
  Stream<List<ClassItem>> studentClasses();
}

class FirebaseClassRepository implements ClassRepository {
  final _db = FirebaseFirestore.instance;
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  String _randomCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random();
    return List.generate(6, (_) => chars[r.nextInt(chars.length)]).join();
  }

  @override
  Future<String> createClass(String name) async {
    final code = _randomCode();
    await _db.collection('classes').add({
      'name': name,
      'teacherId': _uid,
      'joinCode': code,
    });
    return code;
  }

  @override
  Future<String> joinClass(String code) async {
    final result = await _db
        .collection('classes')
        .where('joinCode', isEqualTo: code.trim().toUpperCase())
        .limit(1)
        .get();
    if (result.docs.isEmpty) throw Exception('Class not found');
    final doc = result.docs.first;
    final name = doc['name'] as String;
    await _db.collection('enrollments').doc('${doc.id}_$_uid').set({
      'classId': doc.id,
      'studentId': _uid,
      'className': name,
    });
    return name;
  }

  @override
  Stream<List<ClassItem>> teacherClasses() => _db
      .collection('classes')
      .where('teacherId', isEqualTo: _uid)
      .snapshots()
      .map((s) => s.docs
      .map((d) => ClassItem(d.id, d['name'], d['joinCode']))
      .toList());

  @override
  Stream<List<ClassItem>> studentClasses() => _db
      .collection('enrollments')
      .where('studentId', isEqualTo: _uid)
      .snapshots()
      .map((s) => s.docs
      .map((d) => ClassItem(d['classId'], d['className'], ''))
      .toList());
}