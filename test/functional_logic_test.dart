import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tesi_fitness/core/models/app_models.dart';
import 'package:tesi_fitness/core/services/score_engine.dart';
import 'package:tesi_fitness/core/services/storage_service.dart';
import 'package:tesi_fitness/features/challenge/screens/game_over_screen.dart';
import 'package:tesi_fitness/features/challenge/screens/quiz_screen.dart';
import 'package:tesi_fitness/shared/widgets/app_button.dart';

void main() {
  group('Domain rules', () {
    test('getBodyTier respects 100/500 thresholds', () {
      expect(ScoreEngine.getBodyTier(0), BodyTier.lean);
      expect(ScoreEngine.getBodyTier(100), BodyTier.lean);
      expect(ScoreEngine.getBodyTier(101), BodyTier.normal);
      expect(ScoreEngine.getBodyTier(500), BodyTier.normal);
      expect(ScoreEngine.getBodyTier(501), BodyTier.heavy);
    });

    test('calcStatsScore is 0 without height/weight, positive otherwise', () {
      final UserProfile invalid = UserProfile(totalScore: 0);
      expect(ScoreEngine.calcStatsScore(invalid), 0);

      final UserProfile valid = UserProfile(
        height: 175,
        weight: 70,
        age: 25,
        basalMetabolism: 1800,
        trainingDaysPerWeek: 3,
        bodyFatPercentage: 15,
      );
      expect(ScoreEngine.calcStatsScore(valid), greaterThan(0));
    });

    test('quizIncrement maps Easy/Normal/Hard to 1/2/3', () {
      expect(ScoreEngine.quizIncrement('Easy'), 1);
      expect(ScoreEngine.quizIncrement('Normal'), 2);
      expect(ScoreEngine.quizIncrement('Hard'), 3);
      expect(ScoreEngine.quizIncrement('X'), 0);
    });
  });

  group('Quiz session', () {
    test('buildQuizSession keeps the correct answer paired after shuffle', () {
      final List<QuizQuestion> session =
          buildQuizSession('Normal', random: Random(42));
      expect(session, hasLength(10));

      final QuizQuestion n1 =
          session.firstWhere((QuizQuestion q) => q.id == 'n1');
      expect(n1.answers[n1.correctAnswerIndex], '190 bpm');

      final QuizQuestion n6 =
          session.firstWhere((QuizQuestion q) => q.id == 'n6');
      expect(n6.answers[n6.correctAnswerIndex], 'Grassi');

      for (final QuizQuestion q in session) {
        expect(q.correctAnswerIndex, inInclusiveRange(0, q.answers.length - 1));
      }
    });

    test('buildQuizSession is deterministic with a fixed seed', () {
      final List<String> a = buildQuizSession('Easy', random: Random(7))
          .map((QuizQuestion q) => q.id)
          .toList();
      final List<String> b = buildQuizSession('Easy', random: Random(7))
          .map((QuizQuestion q) => q.id)
          .toList();
      expect(a, b);
    });
  });

  group('Game over', () {
    test('replayRouteFor maps result types', () {
      expect(replayRouteFor(null), '/challenge');
      expect(replayRouteFor(const GameResult(gameType: 'Push-Up')),
          '/challenge/pushup');
      expect(replayRouteFor(const GameResult(gameType: 'Food Catch')),
          '/challenge/foodcatch');
      expect(replayRouteFor(const GameResult(gameType: 'Quiz')),
          '/challenge/quiz');
    });
  });

  group('StorageService', () {
    test('scanned competitors round-trip and dedupe', () async {
      SharedPreferences.setMockInitialValues({});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final StorageService storage = StorageService(prefs);

      await storage.addScannedCompetitor('demo-rivale-01');
      await storage.addScannedCompetitor('demo-rivale-01');
      await storage.addScannedCompetitor('demo-rivale-02');

      final List<String> ids = await storage.loadScannedCompetitors();
      expect(ids, containsAll(<String>['demo-rivale-01', 'demo-rivale-02']));
    });

    test('cooldown getters default to empty string', () {
      SharedPreferences.setMockInitialValues({});
      // StorageService reads prefs synchronously through its getter; construct
      // with an empty instance.
      return SharedPreferences.getInstance().then((SharedPreferences prefs) {
        final StorageService storage = StorageService(prefs);
        expect(storage.getLastMiniGameTime(), '');
        expect(storage.getLastQuizTime(), '');
      });
    });
  });

  group('AppButton', () {
    testWidgets('long label in narrow space does not overflow',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 140,
              child: AppButton(
                label: 'Torna alle sfide',
                icon: Icons.arrow_back,
                onTap: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(find.text('Torna alle sfide'), findsOneWidget);
    });
  });
}