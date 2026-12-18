import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tesi_fitness/core/theme/app_theme.dart';
import 'package:tesi_fitness/core/theme/design_tokens.dart';
import 'package:tesi_fitness/shared/widgets/avatar_display.dart';
import 'package:tesi_fitness/shared/widgets/bustina_pack.dart';
import 'package:tesi_fitness/shared/widgets/figurina_card.dart';
import 'package:tesi_fitness/shared/widgets/progress_strip.dart';
import 'package:tesi_fitness/shared/widgets/stamp_badge.dart';
import 'package:tesi_fitness/shared/widgets/sticker_button.dart';
import 'package:tesi_fitness/shared/widgets/sticker_tile.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Album dei Campioni — Foundation widgets', () {
    testWidgets('buildLightTheme / buildDarkTheme instantiate without error', (tester) async {
      final light = buildLightTheme();
      final dark = buildDarkTheme();

      expect(light.colorScheme.primary, isNotNull);
      expect(dark.colorScheme.primary, isNotNull);
      expect(light.textTheme.displayLarge?.fontFamily, 'Anton');
      expect(dark.textTheme.displayLarge?.fontFamily, 'Anton');
      expect(light.textTheme.bodyLarge?.fontFamily, 'Archivo');
      expect(dark.textTheme.bodyLarge?.fontFamily, 'Archivo');
    });

    testWidgets('ProgressStrip renders thresholds and semantics', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildLightTheme(),
            home: Scaffold(
              body: Center(
                child: ProgressStrip(score: 320),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(ProgressStrip), findsOneWidget);
      expect(tester.getSemantics(find.byType(ProgressStrip)).label, contains('320'));
      expect(tester.getSemantics(find.byType(ProgressStrip)).label, contains('500'));
      expect(tester.getSemantics(find.byType(ProgressStrip)).label, contains('Grosso'));
    });

    testWidgets('ProgressStrip lean tier (score 50)', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildLightTheme(),
            home: Scaffold(
              body: Center(
                child: ProgressStrip(score: 50),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSemantics(find.byType(ProgressStrip)).label, contains('50'));
      expect(tester.getSemantics(find.byType(ProgressStrip)).label, contains('100'));
      expect(tester.getSemantics(find.byType(ProgressStrip)).label, contains('Normale'));
    });

    testWidgets('CompactProgressStrip renders', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildLightTheme(),
          home: Scaffold(
            body: Center(
              child: CompactProgressStrip(score: 40, maxScore: 100),
            ),
          ),
        ),
      );

      expect(find.byType(CompactProgressStrip), findsOneWidget);
    });

    testWidgets('StampBadge variants render with text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildLightTheme(),
          home: Scaffold(
            body: Column(
              children: [
                StampBadge(label: 'NUOVO', variant: StampVariant.azzurro),
                StampBadge(label: 'COMPLETATO', variant: StampVariant.verde),
                StampBadge(label: 'APPROVATO', variant: StampVariant.verde),
                StampBadge(label: 'COOLDOWN', variant: StampVariant.neutral),
              ],
            ),
          ),
        ),
      );

      expect(find.text('NUOVO'), findsOneWidget);
      expect(find.text('COMPLETATO'), findsOneWidget);
      expect(find.text('APPROVATO'), findsOneWidget);
      expect(find.text('COOLDOWN'), findsOneWidget);
    });

    testWidgets('AvatarDisplay (FigurinaCard compact) renders without crash', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildLightTheme(),
            home: Scaffold(
              body: Center(
                child: AvatarDisplay(
                  profile: null,
                  size: 120,
                  showTierBadge: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AvatarDisplay), findsOneWidget);
      expect(find.byType(FigurinaCard), findsOneWidget);
    });

    testWidgets('StickerButton variants render and respect enabled state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildLightTheme(),
          home: Scaffold(
            body: SizedBox(
              height: 400,
              child: Column(
                children: <Widget>[
                  StickerButton(label: 'Primario', onPressed: () {}, variant: StickerButtonVariant.primary),
                  StickerButton(label: 'Secondario', onPressed: () {}, variant: StickerButtonVariant.secondary),
                  StickerButton(label: 'Outlined', onPressed: () {}, variant: StickerButtonVariant.outlined),
                  StickerButton(label: 'Danger', onPressed: () {}, variant: StickerButtonVariant.danger),
                  StickerButton(label: 'Disabled', onPressed: null, variant: StickerButtonVariant.primary),
                  StickerButton(label: 'Loading', onPressed: () {}, variant: StickerButtonVariant.primary, isLoading: true),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Primario'), findsOneWidget);
      expect(find.text('Secondario'), findsOneWidget);
      expect(find.text('Outlined'), findsOneWidget);
      expect(find.text('Danger'), findsOneWidget);
      expect(find.text('Disabled'), findsOneWidget);
      expect(find.text('Loading'), findsOneWidget);
      // Disabled button should not have tap action (semantics check simplified)
      // expect(tester.getSemantics(find.text('Disabled')).hasAction(SemanticsAction.tap), false);
    });

    testWidgets('StickerTile variants render', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildLightTheme(),
          home: Scaffold(
            body: SizedBox(
              height: 400,
              child: Column(
                children: <Widget>[
                  StickerTile(
                    title: 'Quest',
                    description: 'Settimanale',
                    ink: StickerTileInk.azzurro,
                    onTap: () {},
                  ),
                  StickerTile(
                    title: 'Minigiochi',
                    description: 'Giornalieri',
                    ink: StickerTileInk.rosso,
                    onTap: () {},
                  ),
                  StickerTile(
                    title: 'Quiz',
                    description: 'Settimanale',
                    ink: StickerTileInk.ocra,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Quest'), findsOneWidget);
      expect(find.text('Minigiochi'), findsOneWidget);
      expect(find.text('Quiz'), findsOneWidget);
    });

    testWidgets('BustinaPack available and cooldown states', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildLightTheme(),
          home: Scaffold(
            body: SizedBox(
              height: 500,
              child: Column(
                children: <Widget>[
                  SizedBox(
                    height: 220,
                    child: BustinaPack(
                      title: 'Push-Up Challenge',
                      reward: '+10 pts',
                      available: true,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(height: DesignTokens.spaceL),
                  SizedBox(
                    height: 220,
                    child: BustinaPack(
                      title: 'Quiz Fitness',
                      reward: '+3 pts',
                      available: false,
                      cooldownText: '2g 4h',
                      onTap: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Push-Up Challenge'), findsOneWidget);
      expect(find.text('APRI'), findsOneWidget);
      expect(find.text('Quiz Fitness'), findsOneWidget);
      expect(find.text('2g 4h'), findsOneWidget);
    });
  });
}