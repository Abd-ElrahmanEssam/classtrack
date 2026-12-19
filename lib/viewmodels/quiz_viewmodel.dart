import 'package:flutter/foundation.dart';
import '../repositories/location_repository.dart';
import '../repositories/session_repository.dart';
import '../utils/geo_rules.dart';

class QuizViewModel extends ChangeNotifier {
  final SessionRepository _sessions;
  final LocationRepository _location;
  QuizViewModel(this._sessions, this._location);

  List<QuizQuestion> questions = [];
  List<int?> answers = [];
  bool isLoading = true;
  bool submitting = false;
  String? error;
  PunchResult? result;
  int? score;
  double? distance;

  bool get done =>
      result == PunchResult.accepted ||
          result == PunchResult.alreadyRecorded ||
          result == PunchResult.expired;

  bool get canSubmit =>
      !isLoading &&
          questions.isNotEmpty &&
          allAnswered(answers) &&
          !submitting &&
          !done;

  Future<void> load(String sessionId) async {
    try {
      questions = await _sessions.questions(sessionId);
      answers = List<int?>.filled(questions.length, null);
    } catch (_) {
      error = 'Could not load the questions. Check your internet.';
    }
    isLoading = false;
    notifyListeners();
  }

  void select(int question, int option) {
    answers[question] = option;
    notifyListeners();
  }

  Future<void> submit(AttendanceSession s) async {
    submitting = true;
    error = null;
    notifyListeners();
    try {
      final p = await _location.currentPosition();
      if (p.isMocked) {
        error = 'Fake location detected. Submission refused.';
      } else {
        distance = _location.distanceBetween(p.lat, p.lng, s.lat, s.lng);
        score = quizScore(
            answers.cast<int>(), questions.map((q) => q.correct).toList());
        result = await _sessions.submitQuiz(s, score!, p.lat, p.lng, distance!);
      }
    } on LocationException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Something went wrong. Check your internet and try again.';
    }
    submitting = false;
    notifyListeners();
  }
}