import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repositories/session_repository.dart';
import '../utils/geo_rules.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class TeacherDashboard extends StatefulWidget {
  final String classId;
  final String className;
  const TeacherDashboard(
      {super.key, required this.classId, required this.className});
  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  late final Stream<AttendanceSession?> _stream;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _stream = context.read<DashboardViewModel>().session(widget.classId);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<DashboardViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text('${widget.className} - Attendance')),
      body: StreamBuilder<AttendanceSession?>(
        stream: _stream,
        builder: (context, snap) {
          final s = snap.data;
          if (s == null) {
            return const Center(child: Text('No session yet'));
          }
          final active = isSessionActive(DateTime.now(), s.expiryTime);
          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                color: active ? Colors.green.shade100 : Colors.grey.shade300,
                child: Text(
                  '${active ? 'Session Active' : 'Session closed'}'
                      ' | Mode ${s.mode} | Radius ${s.radius.toStringAsFixed(0)} m',
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: StreamBuilder<List<AttendanceEntry>>(
                  stream: vm.records(s.id),
                  builder: (context, rs) {
                    final list = rs.data ?? [];
                    if (list.isEmpty) {
                      return const Center(child: Text('No records yet'));
                    }
                    final showQuiz = s.mode == 2 && !active;
                    final sorted = [...list];
                    if (showQuiz) {
                      sorted.sort((a, b) =>
                          (b.quizScore ?? 0).compareTo(a.quizScore ?? 0));
                    }
                    return ListView(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            showQuiz
                                ? 'Quiz results (${list.length} submitted)'
                                : 'Present: ${list.length}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                        for (final e in sorted)
                          ListTile(
                            leading: const Icon(Icons.check_circle,
                                color: Colors.green),
                            title: Text(e.name),
                            subtitle: Text(
                                'ID ${e.code} | ${e.distance.toStringAsFixed(1)} m'),
                            trailing: showQuiz
                                ? Text('${e.quizScore ?? 0}/5')
                                : Text(e.status),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}