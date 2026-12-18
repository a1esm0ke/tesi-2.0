import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../shared/utils/motion.dart';
import '../../../../shared/widgets/bustina_pack.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../../../../shared/widgets/stamp_badge.dart';

/// /challenge — Sfide hub with three tabs: Quest, Minigiochi, Quiz.
/// AppBar with paper/ink tabs; each tab uses Album dei Campioni components.
/// Quest tab: weekly team sheet with primary button.
/// Minigiochi tab: two BustinaPack cards (Push-Up, Food Catch) with cooldown states.
/// Quiz tab: single BustinaPack with difficulty summary and 7-day cooldown.
class ChallengeHubScreen extends ConsumerStatefulWidget {
  const ChallengeHubScreen({super.key});

  @override
  ConsumerState<ChallengeHubScreen> createState() => _ChallengeHubScreenState();
}

class _ChallengeHubScreenState extends ConsumerState<ChallengeHubScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentTab = 0;
  bool _canPlayMiniGame = true;
  bool _canPlayQuiz = true;
  String _miniGameCooldown = '';
  String _quizCooldown = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() => _currentTab = _tabController.index);
    });
    _checkCooldowns();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _checkCooldowns() async {
    final storage = ref.read(storageServiceProvider);
    final miniGameTime = storage.getLastMiniGameTime();
    final quizTime = storage.getLastQuizTime();
    bool canMiniGame = true;
    bool canQuiz = true;
    String miniGameCooldown = '';
    String quizCooldown = '';

    if (miniGameTime.isNotEmpty) {
      final last = DateTime.tryParse(miniGameTime);
      if (last != null) {
        final diff = DateTime.now().difference(last);
        if (diff.inHours < 24) {
          canMiniGame = false;
          final remaining = const Duration(hours: 24) - diff;
          final minutes = max(0, remaining.inMinutes);
          miniGameCooldown = '${minutes ~/ 60}h ${minutes % 60}m';
        }
      }
    }

    if (quizTime.isNotEmpty) {
      final last = DateTime.tryParse(quizTime);
      if (last != null) {
        final diff = DateTime.now().difference(last);
        if (diff.inDays < 7) {
          canQuiz = false;
          final remaining = const Duration(days: 7) - diff;
          final minutes = max(0, remaining.inMinutes);
          final days = minutes ~/ (24 * 60);
          final hours = (minutes % (24 * 60)) ~/ 60;
          quizCooldown = days > 0
              ? '${days}g ${hours}h'
              : '${hours}h ${minutes % 60}m';
        }
      }
    }

    if (mounted) {
      setState(() {
        _canPlayMiniGame = canMiniGame;
        _canPlayQuiz = canQuiz;
        _miniGameCooldown = miniGameCooldown;
        _quizCooldown = quizCooldown;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = colors?.ink ?? DesignTokens.ink;
    final inkSoft = colors?.inkSoft ?? DesignTokens.inkSoft;
    final azzurro = colors?.azzurro ?? DesignTokens.azzurro;
    final azzurroLight = colors?.azzurroLight ?? DesignTokens.azzurroLight;
    final paperColor = isDark ? colors?.notte ?? DesignTokens.notte : colors?.paper ?? DesignTokens.paper;

    return LoadingOverlay(
      isLoading: false,
      child: Scaffold(
        backgroundColor: paperColor,
        appBar: AppBar(
          backgroundColor: paperColor,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: Text(
            'Sfide',
            style: TextStyle(
              fontFamily: DesignTokens.fontDisplay,
              fontSize: DesignTokens.fontSizeHeadlineL,
              fontWeight: FontWeight.w400,
              color: isDark ? colors?.notteText ?? DesignTokens.notteText : ink,
            ),
          ),
          bottom: TabBar(
            controller: _tabController,
            labelColor: isDark ? azzurroLight : azzurro,
            unselectedLabelColor: isDark ? colors?.notteTextSoft ?? DesignTokens.notteTextSoft : inkSoft,
            indicatorColor: isDark ? azzurroLight : azzurro,
            indicatorWeight: 2,
            tabs: const [
              Tab(text: 'Quest'),
              Tab(text: 'Minigiochi'),
              Tab(text: 'Quiz'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _QuestTab(onTap: () => context.go('/challenge/quest')),
            _MinigameTab(
              canPlay: _canPlayMiniGame,
              cooldown: _miniGameCooldown,
              onPushUpTap: () => context.go('/challenge/pushup'),
              onFoodCatchTap: () => context.go('/challenge/foodcatch'),
              onRefresh: _checkCooldowns,
            ),
            _QuizTab(
              canPlay: _canPlayQuiz,
              cooldown: _quizCooldown,
              onTap: () => context.go('/challenge/quiz'),
              onRefresh: _checkCooldowns,
            ),
          ],
        ),
      ),
    );
  }
}

/// Quest tab — weekly team sheet with primary action.
class _QuestTab extends StatelessWidget {
  final VoidCallback onTap;

  const _QuestTab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = colors?.ink ?? DesignTokens.ink;
    final inkSoft = colors?.inkSoft ?? DesignTokens.inkSoft;
    final azzurro = colors?.azzurro ?? DesignTokens.azzurro;
    final azzurroLight = colors?.azzurroLight ?? DesignTokens.azzurroLight;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(DesignTokens.spaceL),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: DesignTokens.spaceL),
              // Quest team sheet card
              Container(
                padding: const EdgeInsets.all(DesignTokens.spaceL),
                decoration: BoxDecoration(
                  color: isDark ? Theme.of(context).colorScheme.surfaceContainerHighest : DesignTokens.card,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusL),
                  border: Border.all(
                    color: isDark ? Theme.of(context).colorScheme.outline : DesignTokens.ink,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? Colors.black : DesignTokens.ink).withOpacity(isDark ? 0.35 : 0.14),
                      offset: const Offset(0, 2),
                      blurRadius: 0,
                    ),
                    BoxShadow(
                      color: (isDark ? Colors.black : DesignTokens.ink).withOpacity(isDark ? 0.35 : 0.14),
                      offset: const Offset(0, 8),
                      blurRadius: 18,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(DesignTokens.spaceM),
                          decoration: BoxDecoration(
                            color: (isDark ? azzurroLight : azzurro).withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.emoji_events_outlined,
                            size: 32,
                            color: isDark ? azzurroLight : azzurro,
                          ),
                        ),
                        const SizedBox(width: DesignTokens.spaceM),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Quest Settimanale',
                                style: TextStyle(
                                  fontFamily: DesignTokens.fontDisplay,
                                  fontSize: DesignTokens.fontSizeTitleL,
                                  fontWeight: FontWeight.w400,
                                  color: isDark ? Theme.of(context).colorScheme.onSurface : ink,
                                ),
                              ),
                              Text(
                                '3 esercizi a corpo libero · Video da caricare · Competitor da approvare',
                                style: TextStyle(
                                  fontFamily: DesignTokens.fontBody,
                                  fontSize: DesignTokens.fontSizeBodyM,
                                  fontWeight: FontWeight.w500,
                                  color: inkSoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: DesignTokens.spaceL),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: onTap,
                        icon: const Icon(Icons.arrow_forward, size: 20),
                        label: Text(
                          'Vai alla Quest',
                          style: TextStyle(
                            fontFamily: DesignTokens.fontBody,
                            fontSize: DesignTokens.fontSizeLabelL,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.84,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? azzurroLight : azzurro,
                          foregroundColor: isDark ? Theme.of(context).colorScheme.onPrimary : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                            side: BorderSide(
                              color: isDark ? azzurroLight : azzurro,
                              width: 2,
                            ),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                    const SizedBox(height: DesignTokens.spaceL),
                    // Info box
                    Container(
                      padding: const EdgeInsets.all(DesignTokens.spaceM),
                      decoration: BoxDecoration(
                        color: (isDark ? azzurroLight : azzurro).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                        border: Border.all(
                          color: (isDark ? azzurroLight : azzurro).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: isDark ? azzurroLight : azzurro,
                          ),
                          const SizedBox(width: DesignTokens.spaceS),
                          Expanded(
                            child: Text(
                              'Nuovi esercizi ogni lunedì. Carica i video, approva quelli del competitor e guadagna punti!',
                              style: TextStyle(
                                fontFamily: DesignTokens.fontBody,
                                fontSize: DesignTokens.fontSizeBodyM,
                                fontWeight: FontWeight.w500,
                                color: inkSoft,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Minigame tab — two BustinaPack cards with cooldown states.
class _MinigameTab extends StatelessWidget {
  final bool canPlay;
  final String cooldown;
  final VoidCallback onPushUpTap;
  final VoidCallback onFoodCatchTap;
  final VoidCallback onRefresh;

  const _MinigameTab({
    required this.canPlay,
    required this.cooldown,
    required this.onPushUpTap,
    required this.onFoodCatchTap,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = colors?.ink ?? DesignTokens.ink;
    final inkSoft = colors?.inkSoft ?? DesignTokens.inkSoft;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(DesignTokens.spaceL),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: DesignTokens.spaceL),
              // Push-Up Challenge BustinaPack
              BustinaPack(
                title: 'Push-Up Challenge',
                reward: '+1 pt',
                description: 'Tocca il pulsante in movimento 15 volte in 30 secondi',
                artwork: const _MinigameAsset('assets/images/exercises/pushup.png'),
                available: canPlay,
                cooldownText: cooldown,
                onTap: canPlay ? onPushUpTap : null,
              ),
              const SizedBox(height: DesignTokens.spaceM),
              // Food Catch BustinaPack
              BustinaPack(
                title: 'Food Catch',
                reward: '+1 pt',
                description: 'Raccogli 5 cibi sani, evita quelli cattivi in 60 secondi',
                artwork: const _MinigameAsset('assets/images/exercises/cart.png'),
                available: canPlay,
                cooldownText: cooldown,
                onTap: canPlay ? onFoodCatchTap : null,
              ),
              const SizedBox(height: DesignTokens.spaceL),
              // Refresh button when in cooldown
              if (!canPlay)
                Center(
                  child: TextButton.icon(
                    onPressed: onRefresh,
                    icon: const Icon(Icons.refresh),
                    label: Text('Controlla cooldown ($cooldown)'),
                    style: TextButton.styleFrom(
                      foregroundColor: inkSoft,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quiz tab — single BustinaPack with difficulty summary and 7-day cooldown.
class _QuizTab extends StatelessWidget {
  final bool canPlay;
  final String cooldown;
  final VoidCallback onTap;
  final VoidCallback onRefresh;

  const _QuizTab({
    required this.canPlay,
    required this.cooldown,
    required this.onTap,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = colors?.ink ?? DesignTokens.ink;
    final inkSoft = colors?.inkSoft ?? DesignTokens.inkSoft;
    final ocra = colors?.ocra ?? DesignTokens.ocra;
    final ocraLight = colors?.ocraLight ?? DesignTokens.ocraLight;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(DesignTokens.spaceL),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: DesignTokens.spaceL),
              // Quiz BustinaPack
              BustinaPack(
                title: 'Quiz Fitness',
                reward: 'Fino a +3 pts',
                description: '10 domande · 10 minuti · 3 livelli',
                artwork: const _QuizAsset(),
                available: canPlay,
                cooldownText: cooldown,
                onTap: canPlay ? onTap : null,
                isQuiz: true,
              ),
              const SizedBox(height: DesignTokens.spaceL),
              // Difficulty summary
              Column(
                children: [
                  _DifficultyBadge('Easy', '+1 pt', ocraLight),
                  const SizedBox(height: DesignTokens.spaceS),
                  _DifficultyBadge('Normal', '+2 pts', ocraLight),
                  const SizedBox(height: DesignTokens.spaceS),
                  _DifficultyBadge('Hard', '+3 pts', ocraLight),
                ],
              ),
              const SizedBox(height: DesignTokens.spaceL),
              if (!canPlay)
                Center(
                  child: TextButton.icon(
                    onPressed: onRefresh,
                    icon: const Icon(Icons.refresh),
                    label: Text('Controlla cooldown ($cooldown)'),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Difficulty badge for quiz tab.
class _DifficultyBadge extends StatelessWidget {
  final String label;
  final String points;
  final Color color;

  const _DifficultyBadge(this.label, this.points, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 80,
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(DesignTokens.radiusS),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: DesignTokens.fontBody,
              fontSize: DesignTokens.fontSizeBodyM,
              fontWeight: FontWeight.w600,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(width: DesignTokens.spaceS),
        Expanded(
          child: Text(
            points,
            style: TextStyle(
              fontFamily: DesignTokens.fontBody,
              fontSize: DesignTokens.fontSizeBodyL,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

/// Minigame asset illustration for BustinaPack.
class _MinigameAsset extends StatelessWidget {
  final String asset;

  const _MinigameAsset(this.asset);

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: 72,
      height: 72,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
    );
  }
}

/// Quiz asset illustration for BustinaPack.
class _QuizAsset extends StatelessWidget {
  const _QuizAsset();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ocra = colors?.ocra ?? DesignTokens.ocra;
    final ocraLight = colors?.ocraLight ?? DesignTokens.ocraLight;

    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: (isDark ? ocraLight : ocra).withOpacity(0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.quiz_outlined,
        size: 36,
        color: isDark ? ocraLight : ocra,
      ),
    );
  }
}