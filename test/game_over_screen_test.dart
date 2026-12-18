import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tesi_fitness/core/models/app_models.dart';
import 'package:tesi_fitness/core/theme/app_theme.dart';
import 'package:tesi_fitness/features/challenge/screens/game_over_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrap(Widget child) => ProviderScope(
        child: MaterialApp(theme: buildLightTheme(), home: child),
      );

  testWidgets('missing result shows graceful fallback', (tester) async {
    await tester.pumpWidget(wrap(const GameOverScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Nessun risultato da mostrare'), findsOneWidget);
    expect(find.text('Torna alle sfide'), findsOneWidget);
  });

  testWidgets('failed run shows compact stamp result', (tester) async {
    await tester.pumpWidget(
      wrap(
        const GameOverScreen(
          result: GameResult(gameType: 'Push-Up', score: 12),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Puoi fare di meglio!'), findsOneWidget);
    expect(find.text('RISULTATO'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    // No pack reveal on a failed run.
    expect(find.text('BUSTINA'), findsNothing);
  });

  testWidgets('passed run reveals figurina card', (tester) async {
    await tester.pumpWidget(
      wrap(
        const GameOverScreen(
          result: GameResult(
            gameType: 'Push-Up',
            score: 15,
            scoreIncrement: 1,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Risultato stampato!'), findsOneWidget);
    expect(find.text('+1 punti'), findsOneWidget);
    // The reveal section carries the figurina semantics.
    expect(
      find.byWidgetPredicate((Widget w) =>
          w is Semantics &&
          (w.properties.label?.contains('nuova figurina') ?? false)),
      findsWidgets,
    );
  });
}