import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repositories/session_repository.dart';
import '../viewmodels/quiz_viewmodel.dart';
import 'countdown_ring.dart';

class QuizScreen extends StatelessWidget {
  final AttendanceSession session;
  const QuizScreen({super.key, required this.session});

  String _msg(PunchResult r) {
    switch (r) {
      case PunchResult.accepted:
        return 'Submitted. You are present';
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
    final vm = context.watch<QuizViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: CountdownRing(expiry: session.expiryTime)),
          const SizedBox(height: 16),
          for (var i = 0; i < vm.questions.length; i++) ...[
            Text('${i + 1}. ${vm.questions[i].text}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            for (var o = 0; o < vm.questions[i].options.length; o++)
              RadioListTile<int>(
                value: o,
                groupValue: vm.answers[i],
                title: Text(vm.questions[i].options[o]),
                onChanged: vm.done ? null : (v) => vm.select(i, v!),
              ),
          ],
          if (vm.error != null)
            Text(vm.error!, style: const TextStyle(color: Colors.red)),
          if (vm.result != null)
            Text(
              '${_msg(vm.result!)}'
                  '${vm.score != null ? '  |  Score: ${vm.score}/5' : ''}',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: vm.result == PunchResult.accepted
                      ? Colors.green
                      : Colors.red),
            ),
          const SizedBox(height: 12),
          vm.submitting
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
            onPressed: vm.canSubmit ? () => vm.submit(session) : null,
            child: const Text('SUBMIT'),
          ),
        ],
      ),
    );
  }
}