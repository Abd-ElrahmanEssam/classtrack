import 'package:classtrack/repositories/location_repository.dart';
import 'package:classtrack/repositories/session_repository.dart';
import 'package:classtrack/utils/geo_rules.dart';
import 'package:classtrack/viewmodels/punch_in_viewmodel.dart';
import 'package:classtrack/viewmodels/quiz_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'fakes.dart';

void main() {
  group('isWithinRadius', () {
    test('distance inside the radius is accepted', () {
      expect(isWithinRadius(10, 25), true);
    });
    test('distance equal to the radius is accepted (boundary)', () {
      expect(isWithinRadius(25, 25), true);
    });
    test('distance outside the radius is rejected', () {
      expect(isWithinRadius(25.1, 25), false);
    });
  });

  group('isSessionActive', () {
    final now = DateTime(2026, 12, 19, 10, 0, 0);
    test('session before expiry is active', () {
      expect(isSessionActive(now, now.add(const Duration(minutes: 1))), true);
    });
    test('session after expiry is not active', () {
      expect(isSessionActive(now, now.subtract(const Duration(seconds: 1))),
          false);
    });
    test('session at the exact expiry moment is not active', () {
      expect(isSessionActive(now, now), false);
    });
  });

  group('canRecord (one record per student)', () {
    test('first record is allowed', () => expect(canRecord(false), true));
    test('second record is refused', () => expect(canRecord(true), false));
  });

  group('quizScore', () {
    test('all correct gives 5', () {
      expect(quizScore([0, 1, 2, 3, 0], [0, 1, 2, 3, 0]), 5);
    });
    test('partly correct gives 2', () {
      expect(quizScore([0, 1, 0, 0, 0], [0, 1, 2, 3, 1]), 2);
    });
  });

  group('PunchInViewModel with fake repositories', () {
    test('accepted when inside the radius', () async {
      final repo = FakeSessionRepository();
      final vm = PunchInViewModel(repo, FakeLocationRepository(distance: 5));
      await vm.punch(makeSession());
      expect(vm.result, PunchResult.accepted);
      expect(vm.distance, 5);
      expect(repo.saveCalls, 1);
    });

    test('outside when the distance is bigger than the radius', () async {
      final repo = FakeSessionRepository();
      final vm = PunchInViewModel(repo, FakeLocationRepository(distance: 100));
      await vm.punch(makeSession(radius: 25));
      expect(vm.result, PunchResult.outside);
      expect(repo.saveCalls, 0);
    });

    test('second punch-in is already recorded', () async {
      final repo = FakeSessionRepository();
      final vm = PunchInViewModel(repo, FakeLocationRepository());
      final s = makeSession();
      await vm.punch(s);
      await vm.punch(s);
      expect(vm.result, PunchResult.alreadyRecorded);
      expect(repo.saveCalls, 1);
    });

    test('fake GPS is refused and nothing is saved', () async {
      final repo = FakeSessionRepository();
      final loc = FakeLocationRepository(
          position: AppPosition(30.0, 31.0, 5, true));
      final vm = PunchInViewModel(repo, loc);
      await vm.punch(makeSession());
      expect(vm.error, 'Fake location detected. Punch-in refused.');
      expect(vm.result, isNull);
      expect(repo.saveCalls, 0);
    });

    test('location error shows a clear message and does not crash', () async {
      final loc = FakeLocationRepository(
          error: LocationException('Location is turned off. Turn on GPS.'));
      final vm = PunchInViewModel(FakeSessionRepository(), loc);
      await vm.punch(makeSession());
      expect(vm.error, 'Location is turned off. Turn on GPS.');
      expect(vm.isLoading, false);
    });
  });

  group('QuizViewModel with fake repositories', () {
    test('cannot submit until all 5 questions are answered', () async {
      final vm = QuizViewModel(FakeSessionRepository(), FakeLocationRepository());
      await vm.load('s1');
      expect(vm.questions.length, 5);
      expect(vm.canSubmit, false);
      for (var i = 0; i < 4; i++) {
        vm.select(i, 0);
      }
      expect(vm.canSubmit, false);
      vm.select(4, 0);
      expect(vm.canSubmit, true);
    });

    test('submit calculates and saves the score', () async {
      final repo = FakeSessionRepository();
      final vm = QuizViewModel(repo, FakeLocationRepository());
      await vm.load('s1');
      for (var i = 0; i < 5; i++) {
        vm.select(i, i < 3 ? 0 : 1); // 3 correct, 2 wrong
      }
      await vm.submit(makeSession(mode: 2));
      expect(vm.score, 3);
      expect(vm.result, PunchResult.accepted);
      expect(repo.saveCalls, 1);
    });
  });
}