import 'package:classtrack/repositories/session_repository.dart';
import 'package:classtrack/viewmodels/punch_in_viewmodel.dart';
import 'package:classtrack/viewmodels/quiz_viewmodel.dart';
import 'package:classtrack/views/punch_in_screen.dart';
import 'package:classtrack/views/quiz_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'fakes.dart';

Future<void> pumpPunchScreen(
    WidgetTester tester,
    FakeSessionRepository repo,
    FakeLocationRepository loc,
    ) async {
  await tester.pumpWidget(MaterialApp(
    home: ChangeNotifierProvider(
      create: (_) => PunchInViewModel(repo, loc),
      child: const PunchInScreen(classId: 'c1', className: 'Test class'),
    ),
  ));
  await tester.pump(); // the stream delivers the session
}

Future<void> pumpQuizScreen(
    WidgetTester tester,
    FakeSessionRepository repo,
    AttendanceSession session,
    ) async {
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(
    home: ChangeNotifierProvider(
      create: (_) => QuizViewModel(repo, FakeLocationRepository())..load('s1'),
      child: QuizScreen(session: session),
    ),
  ));
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('PUNCH IN shows "Outside allowed area" when rejected',
          (tester) async {
        final repo = FakeSessionRepository()..current = makeSession(radius: 25);
        await pumpPunchScreen(tester, repo, FakeLocationRepository(distance: 100));

        await tester.tap(find.text('PUNCH IN'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Outside allowed area'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });

  testWidgets('PUNCH IN shows accepted message inside the radius',
          (tester) async {
        final repo = FakeSessionRepository()..current = makeSession(radius: 25);
        await pumpPunchScreen(tester, repo, FakeLocationRepository(distance: 5));

        await tester.tap(find.text('PUNCH IN'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Accepted: you are present'), findsOneWidget);
        expect(find.textContaining('5.0 m'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });

  testWidgets('"Session Active" banner is shown for an active session',
          (tester) async {
        final repo = FakeSessionRepository()..current = makeSession();
        await pumpPunchScreen(tester, repo, FakeLocationRepository());
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Session Active'), findsOneWidget);
        expect(find.text('No active session'), findsNothing);
        await tester.pumpWidget(const SizedBox());
      });

  testWidgets('"No active session" is shown when there is no session',
          (tester) async {
        final repo = FakeSessionRepository()..current = null;
        await pumpPunchScreen(tester, repo, FakeLocationRepository());
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('No active session'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });

  testWidgets('quiz cannot be submitted until all 5 questions are answered',
          (tester) async {
        await pumpQuizScreen(
            tester, FakeSessionRepository(), makeSession(mode: 2));

        final submit = find.widgetWithText(ElevatedButton, 'SUBMIT');
        expect(tester.widget<ElevatedButton>(submit).onPressed, isNull);

        for (var i = 1; i <= 4; i++) {
          await tester.tap(find.text('$i-A'));
          await tester.pump();
        }
        expect(tester.widget<ElevatedButton>(submit).onPressed, isNull);

        await tester.tap(find.text('5-A'));
        await tester.pump();
        expect(tester.widget<ElevatedButton>(submit).onPressed, isNotNull);

        await tester.tap(submit);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.textContaining('Score: 5/5'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });
}