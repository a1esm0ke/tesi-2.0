import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tesi_fitness/core/services/storage_service.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/models/app_models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../shared/utils/motion.dart';
import '../../../../shared/widgets/figurina_card.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../../../../shared/widgets/progress_strip.dart';
import '../../../../shared/widgets/sticker_tile.dart';

/// /main-menu — Album dei Campioni bento page.
/// Header → hero FigurinaCard → ProgressStrip → sticker navigation.
class MainMenuScreen extends ConsumerStatefulWidget {
  const MainMenuScreen({super.key});

  @override
  ConsumerState<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends ConsumerState<MainMenuScreen> {
  UserProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final StorageService storage = ref.read(storageServiceProvider);
    final UserProfile profile = await storage.loadProfile();
    if (mounted) {
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final UserProfile? profile = _profile;
    final int score = profile?.totalScore ?? 0;
    final String rawName = profile?.playerName ?? '';
    final String playerName = rawName.trim().isEmpty ? 'Campione' : rawName;
    final String rawPhoto = profile?.profileImageUrl ?? '';
    final String? photoUrl = rawPhoto.isEmpty ? null : rawPhoto;
    final BodyTier tier = profile?.bodyTier ?? BodyTier.lean;

    // One authored entry moment: hero card fade/slide only.
    Widget heroCard = FigurinaCard.hero(
      name: playerName,
      score: score,
      tier: tier,
      photoUrl: photoUrl,
      editionNumber: 'N. 001',
    );
    if (!useReducedMotion(context)) {
      heroCard = heroCard
          .animate()
          .fadeIn(
            duration: DesignTokens.animEnter,
            curve: DesignTokens.easeEnter,
          )
          .slideY(
            begin: 0.06,
            duration: DesignTokens.animEnter,
            curve: DesignTokens.easeEnter,
          );
    }

    return LoadingOverlay(
      isLoading: _isLoading,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              DesignTokens.spaceXL,
              DesignTokens.spaceL,
              DesignTokens.spaceXL,
              DesignTokens.spaceSection,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Compact header
                    Text('Bentornato,', style: textTheme.bodyMedium),
                    const SizedBox(height: DesignTokens.spaceXS),
                    Text(playerName, style: textTheme.displayMedium),
                    const SizedBox(height: DesignTokens.spaceL),
                    heroCard,
                    const SizedBox(height: DesignTokens.spaceL),
                    ProgressStrip(score: score),
                    const SizedBox(height: DesignTokens.spaceXXL),
                    // Bento navigation
                    WideStickerTile(
                      title: 'Quest Settimanale',
                      description:
                          '3 esercizi a corpo libero, ogni settimana',
                      illustration: const _StickerAsset(
                          'assets/images/exercises/pushup.png'),
                      onTap: () => context.go('/challenge/quest'),
                    ),
                    const SizedBox(height: DesignTokens.spaceS),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(
                            child: StickerTile(
                              title: 'Minigiochi',
                              description: 'Bustine da aprire ogni giorno',
                              ink: StickerTileInk.rosso,
                              illustration: const _StickerAsset(
                                  'assets/images/exercises/cart.png'),
                              onTap: () => context.go('/challenge'),
                            ),
                          ),
                          const SizedBox(width: DesignTokens.spaceS),
                          Expanded(
                            child: Column(
                              children: <Widget>[
                                StickerTile(
                                  title: 'Quiz',
                                  description: 'Dieci domande, tre livelli',
                                  ink: StickerTileInk.ocra,
                                  onTap: () => context.go('/challenge/quiz'),
                                ),
                                const SizedBox(height: DesignTokens.spaceS),
                                StickerTile(
                                  title: 'Competitor',
                                  description: 'Il tuo album dei rivali',
                                  ink: StickerTileInk.verde,
                                  onTap: () => context.go('/competitors'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: DesignTokens.spaceS),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(
                            child: StickerTile(
                              title: 'Statistiche',
                              ink: StickerTileInk.cartoncino,
                              onTap: () => context.go('/stats'),
                            ),
                          ),
                          const SizedBox(width: DesignTokens.spaceS),
                          Expanded(
                            child: StickerTile(
                              title: 'Scanner QR',
                              ink: StickerTileInk.cartoncino,
                              onTap: () => context.go('/qr-scanner'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Die-cut sticker asset inside a StickerTile illustration slot.
/// Missing asset degrades to an empty slot, never a broken-image box.
class _StickerAsset extends StatelessWidget {
  final String asset;

  const _StickerAsset(this.asset);

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: 64,
      height: 64,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
    );
  }
}
