import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tesi_fitness/core/services/storage_service.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/models/app_models.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';
import '../providers/auth_provider.dart';
import '../../../../shared/utils/motion.dart';
import '../../../../shared/widgets/figurina_card.dart';
import '../../../../shared/widgets/stamp_badge.dart';
import '../../../../shared/widgets/sticker_button.dart';

/// / — AuthWrapper: splash/loading/error with album-opening mark.
/// Replaces generic spinner with album-opening figurina loader.
/// No permanent loop; error state with retry; fast route to /main-menu or /avatar-setup.
class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = colors?.ink ?? DesignTokens.ink;
    final inkSoft = colors?.inkSoft ?? DesignTokens.inkSoft;
    final azzurro = colors?.azzurro ?? DesignTokens.azzurro;
    final paperColor = isDark ? colors?.notte ?? DesignTokens.notte : colors?.paper ?? DesignTokens.paper;

    final AsyncValue<AuthState> authState = ref.watch(authStateNotifierProvider);

    return authState.when(
      data: (AuthState state) {
        if (state is AuthAuthenticated) {
          final StorageService storage = ref.read(storageServiceProvider);
          return FutureBuilder<UserProfile>(
            future: storage.loadProfile(),
            builder:
                (BuildContext context, AsyncSnapshot<UserProfile> snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _SplashScreen(
                  ink: ink,
                  inkSoft: inkSoft,
                  azzurro: azzurro,
                  paperColor: paperColor,
                  isDark: isDark,
                );
              }
              final UserProfile profile = snapshot.data ?? const UserProfile();
              if (profile.nicknameSet && profile.playerName.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  context.go('/main-menu');
                });
              } else {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  context.go('/avatar-setup');
                });
              }
              return _SplashScreen(
                ink: ink,
                inkSoft: inkSoft,
                azzurro: azzurro,
                paperColor: paperColor,
                isDark: isDark,
              );
            },
          );
        }
        return _SplashScreen(
          ink: ink,
          inkSoft: inkSoft,
          azzurro: azzurro,
          paperColor: paperColor,
          isDark: isDark,
        );
      },
      loading: () => _SplashScreen(
        ink: ink,
        inkSoft: inkSoft,
        azzurro: azzurro,
        paperColor: paperColor,
        isDark: isDark,
      ),
      error: (_, __) => _ErrorScreen(
        ink: ink,
        inkSoft: inkSoft,
        rosso: isDark ? colors!.rossoLight : DesignTokens.rossoDeep,
        paperColor: paperColor,
        isDark: isDark,
        onRetry: () => ref.invalidate(authStateNotifierProvider),
      ),
    );
  }
}

/// Splash/loading screen with album-opening figurina loader.
class _SplashScreen extends StatefulWidget {
  final Color ink;
  final Color inkSoft;
  final Color azzurro;
  final Color paperColor;
  final bool isDark;

  const _SplashScreen({
    required this.ink,
    required this.inkSoft,
    required this.azzurro,
    required this.paperColor,
    required this.isDark,
  });

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _rotationAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _scaleAnim = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _rotationAnim = Tween<double>(begin: -0.05, end: 0.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final useReduced = useReducedMotion(context);

    Widget figurina = FigurinaCard.hero(
      name: 'Tesi Fitness',
      score: 0,
      tier: BodyTier.lean,
      editionNumber: 'N. 001',
      showTilt: false,
    );

    if (!useReduced) {
      figurina = AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnim.value,
          child: Transform.rotate(
            angle: _rotationAnim.value,
            child: child,
          ),
        ),
        child: figurina,
      );
    }

    return Scaffold(
      backgroundColor: widget.paperColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            figurina,
            const SizedBox(height: DesignTokens.spaceXL),
            StampBadge(
              label: 'CARICAMENTO',
              variant: StampVariant.azzurro,
              rotationDegrees: 0,
            ),
            const SizedBox(height: DesignTokens.spaceL),
            Text(
              'Apertura album in corso...',
              style: TextStyle(
                fontFamily: DesignTokens.fontBody,
                fontSize: DesignTokens.fontSizeBodyM,
                fontWeight: FontWeight.w500,
                color: widget.inkSoft,
              ),
            ),
          ],
        )
      )
    );
  }
}

/// Error screen with retry action.
class _ErrorScreen extends StatelessWidget {
  final Color ink;
  final Color inkSoft;
  final Color rosso;
  final Color paperColor;
  final bool isDark;
  final VoidCallback onRetry;

  const _ErrorScreen({
    required this.ink,
    required this.inkSoft,
    required this.rosso,
    required this.paperColor,
    required this.isDark,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paperColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spaceXL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(DesignTokens.spaceXL),
                decoration: BoxDecoration(
                  color: rosso.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusL),
                  border: Border.all(color: rosso, width: 2),
                ),
                child: Icon(
                  Icons.error_outline,
                  size: 64,
                  color: rosso,
                ),
              ),
              const SizedBox(height: DesignTokens.spaceXL),
              Text(
                'Errore di autenticazione',
                style: TextStyle(
                  fontFamily: DesignTokens.fontDisplay,
                  fontSize: DesignTokens.fontSizeHeadlineM,
                  fontWeight: FontWeight.w400,
                  color: ink,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: DesignTokens.spaceM),
              Text(
                'Impossibile caricare il profilo. Riprova o controlla la connessione.',
                style: TextStyle(
                  fontFamily: DesignTokens.fontBody,
                  fontSize: DesignTokens.fontSizeBodyM,
                  fontWeight: FontWeight.w500,
                  color: inkSoft,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: DesignTokens.spaceXL),
              StickerButton(
                label: 'Riprova',
                variant: StickerButtonVariant.primary,
                leadingIcon: Icons.refresh,
                onPressed: onRetry,
                fullWidth: true,
              ),
            ],
          ),
        ),
      )
    );
  }
}