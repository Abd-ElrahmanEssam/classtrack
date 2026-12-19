import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repositories/session_repository.dart';
import '../repositories/location_repository.dart';
import '../utils/geo_rules.dart';
import '../viewmodels/punch_in_viewmodel.dart';
import '../viewmodels/quiz_viewmodel.dart';
import 'countdown_ring.dart';
import 'quiz_screen.dart';

class PunchInScreen extends StatefulWidget {
  final String classId;
  final String className;
  const PunchInScreen(
      {super.key, required this.classId, required this.className});
  @override
  State<PunchInScreen> createState() => _PunchInScreenState();
}

class _PunchInScreenState extends State<PunchInScreen> {
  late final Stream<AttendanceSession?> _stream;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _stream = context.read<PunchInViewModel>().sessionStream(widget.classId);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Color _color(PunchResult? r) {
    if (r == null) return Colors.blue;
    return r == PunchResult.accepted ? Colors.green : Colors.red;
  }

  String _msg(PunchResult r) {
    switch (r) {
      case PunchResult.accepted:
        return 'Accepted: you are present';
      case PunchResult.outside:
        return 'Outside allowed area';
      case PunchResult.expired:
        return 'Session expired';
      case PunchResult.alreadyRecorded:
        return 'Already recorded';
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PunchInViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(widget.className)),
      body: StreamBuilder<AttendanceSession?>(
        stream: _stream,
        builder: (context, snap) {
          final s = snap.data;
          final active =
              s != null && isSessionActive(DateTime.now(), s.expiryTime);
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Implicit animation 1: banner fades between states
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: active
                      ? Container(
                    key: const ValueKey('on'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    color: Colors.green.shade100,
                    child: const Text('Session Active',
                        textAlign: TextAlign.center),
                  )
                      : Container(
                    key: const ValueKey('off'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    color: Colors.grey.shade300,
                    child: const Text('No active session',
                        textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(height: 16),
                if (s != null && active)
                  CountdownRing(key: ValueKey(s.id), expiry: s.expiryTime),
                const SizedBox(height: 16),
                if (vm.distance != null)
                  Text(
                      'Distance to teacher: ${vm.distance!.toStringAsFixed(1)} m'),
                if (vm.error != null)
                  Text(vm.error!, style: const TextStyle(color: Colors.red)),
                if (vm.result != null)
                  Text(_msg(vm.result!),
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _color(vm.result))),
                if (s != null && active && s.mode == 2)
                  ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (ctx) => QuizViewModel(ctx.read<SessionRepository>(),
                              ctx.read<LocationRepository>())
                            ..load(s.id),
                          child: QuizScreen(session: s),
                        ),
                      ),
                    ),
                    child: const Text('START QUIZ'),
                  ),
                const Spacer(),
                vm.isLoading
                    ? const CircularProgressIndicator()
                // Implicit animation 2: button colour changes smoothly
                    : AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    color: _color(vm.result),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextButton(
                    style: TextButton.styleFrom(
                        foregroundColor: Colors.white),
                    onPressed: s != null && active && s.mode == 1
                        ? () => vm.punch(s)
                        : null,
                    child: const Text('PUNCH IN'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}