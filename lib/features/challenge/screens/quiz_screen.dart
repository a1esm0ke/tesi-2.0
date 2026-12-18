import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/models/app_models.dart';
import '../../../../core/services/score_engine.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../shared/utils/motion.dart';
import '../../../../shared/widgets/print_texture.dart';
import '../../../../shared/widgets/stamp_badge.dart';
import '../../../../shared/widgets/sticker_button.dart';

/// Quiz questions with proper Italian accents (UTF-8 fixed).
final Map<String, List<QuizQuestion>> _quizQuestions = <String, List<QuizQuestion>>{
  'Easy': <QuizQuestion>[
    const QuizQuestion(id: 'e1', questionText: 'Quanti minuti di attività moderata a settimana raccomanda l\'OMS?', answers: <String>['150', '100', '200', '300'], difficulty: 'Easy'),
    const QuizQuestion(id: 'e2', questionText: 'Quale muscolo è il più grande del corpo umano?', answers: <String>['Gluteo massimo', 'Quadricipite', 'Dorsale', 'Pettorale'], difficulty: 'Easy'),
    const QuizQuestion(id: 'e3', questionText: 'Cosa significa BMI?', answers: <String>['Body Mass Index', 'Body Muscle Index', 'Bone Mass Indicator', 'Basal Metabolic Index'], difficulty: 'Easy'),
    const QuizQuestion(id: 'e4', questionText: 'Quante calorie ha 1 grammo di proteine?', answers: <String>['4', '9', '7', '2'], difficulty: 'Easy'),
    const QuizQuestion(id: 'e5', questionText: 'Quale esercizio lavora principalmente il petto?', answers: <String>['Push-up', 'Squat', 'Plank', 'Lunge'], difficulty: 'Easy'),
    const QuizQuestion(id: 'e6', questionText: 'Quanti giorni di riposo a settimana sono consigliati?', answers: <String>['1-2', '0', '3-4', '5-6'], difficulty: 'Easy'),
    const QuizQuestion(id: 'e7', questionText: 'Cosa fa il metabolismo basale?', answers: <String>['Calorie a riposo', 'Calorie in movimento', 'Massa muscolare', 'Grasso corporeo'], difficulty: 'Easy'),
    const QuizQuestion(id: 'e8', questionText: 'Quale è un esercizio per le gambe?', answers: <String>['Squat', 'Push-up', 'Plank', 'Crunch'], difficulty: 'Easy'),
    const QuizQuestion(id: 'e9', questionText: 'L\'acqua aiuta a...', answers: <String>['Idratare', 'Aumentare massa', 'Bruciare grassi direttamente', 'Dormire meno'], difficulty: 'Easy'),
    const QuizQuestion(id: 'e10', questionText: 'Lo stretching serve a...', answers: <String>['Migliorare flessibilità', 'Aumentare forza', 'Bruciare calorie', 'Costruire muscoli'], difficulty: 'Easy'),
  ],
  'Normal': <QuizQuestion>[
    const QuizQuestion(id: 'n1', questionText: 'Qual è la frequenza cardiaca massima stimata per un 30enne?', answers: <String>['190 bpm', '170 bpm', '200 bpm', '180 bpm'], difficulty: 'Normal'),
    const QuizQuestion(id: 'n2', questionText: 'Che cos\'è l\'iperplasia muscolare?', answers: <String>['Aumento numero fibre', 'Aumento volume fibre', 'Rottura fibre', 'Infiammazione'], difficulty: 'Normal'),
    const QuizQuestion(id: 'n3', questionText: 'Quale ormone favorisce la crescita muscolare?', answers: <String>['Testosterone', 'Cortisolo', 'Insulina', 'Adrenalina'], difficulty: 'Normal'),
    const QuizQuestion(id: 'n4', questionText: 'Cos\'è il DOMS?', answers: <String>['Dolore muscolare post-allenamento', 'Strappo muscolare', 'Crampo', 'Tendinite'], difficulty: 'Normal'),
    const QuizQuestion(id: 'n5', questionText: 'Quanto riposo tra serie per ipertrofia?', answers: <String>['60-90 sec', '30 sec', '3 min', '5 min'], difficulty: 'Normal'),
    const QuizQuestion(id: 'n6', questionText: 'Quale macronutriente ha 9 kcal/g?', answers: <String>['Grassi', 'Proteine', 'Carboidrati', 'Alcol'], difficulty: 'Normal'),
    const QuizQuestion(id: 'n7', questionText: 'Cosa indica il VO2 max?', answers: <String>['Capacità aerobica max', 'Forza max', 'Velocità max', 'Flessibilità'], difficulty: 'Normal'),
    const QuizQuestion(id: 'n8', questionText: 'Il core include principalmente:', answers: <String>['Addominali, lombari, glutei', 'Solo addominali', 'Solo schiena', 'Braccia e spalle'], difficulty: 'Normal'),
    const QuizQuestion(id: 'n9', questionText: 'Il principio di sovraccarico progressivo:', answers: <String>['Aumentare gradualmente il carico', 'Allenarsi sempre uguale', 'Diminuire il carico', 'Cambiare esercizi sempre'], difficulty: 'Normal'),
    const QuizQuestion(id: 'n10', questionText: 'Quale esercizio è composto multi-articolare?', answers: <String>['Stacco da terra', 'Curl bicipiti', 'Alzate laterali', 'Crunch'], difficulty: 'Normal'),
  ],
  'Hard': <QuizQuestion>[
    const QuizQuestion(id: 'h1', questionText: 'Qual è il rapporto ottimale leucina/isoleucina/valina nei BCAA?', answers: <String>['2:1:1', '1:1:1', '3:1:1', '4:1:1'], difficulty: 'Hard'),
    const QuizQuestion(id: 'h2', questionText: 'Cos\'è la mTOR?', answers: <String>['Via segnalazione sintesi proteica', 'Ormone crescita', 'Enzima digestivo', 'Recettore androgeno'], difficulty: 'Hard'),
    const QuizQuestion(id: 'h3', questionText: 'Quale fibra muscolare è più resistente alla fatica?', answers: <String>['Tipo I (lenta)', 'Tipo IIa', 'Tipo IIx', 'Tipo IIb'], difficulty: 'Hard'),
    const QuizQuestion(id: 'h4', questionText: 'Cos\'è il RPE?', answers: <String>['Rate of Perceived Exertion', 'Repetitions Per Exercise', 'Rest Period Equation', 'Recovery Performance Efficiency'], difficulty: 'Hard'),
    const QuizQuestion(id: 'h5', questionText: 'Quale minerale è cruciale per la contrazione muscolare?', answers: <String>['Calcio', 'Ferro', 'Zinco', 'Magnesio'], difficulty: 'Hard'),
    const QuizQuestion(id: 'h6', questionText: 'Il deficit calorico per perdere 1kg grasso:', answers: <String>['~7700 kcal', '~3500 kcal', '~5000 kcal', '~9000 kcal'], difficulty: 'Hard'),
    const QuizQuestion(id: 'h7', questionText: 'Cos\'è la periodizzazione ondulata?', answers: <String>['Variazione carico giornaliera/settimanale', 'Stesso carico sempre', 'Solo scarico', 'Solo picco'], difficulty: 'Hard'),
    const QuizQuestion(id: 'h8', questionText: 'Quale aminoacido è precursore ossido nitrico?', answers: <String>['Arginina', 'Leucina', 'Glutammina', 'Tirosina'], difficulty: 'Hard'),
    const QuizQuestion(id: 'h9', questionText: 'Il rapporto testosterone/cortisolo indica:', answers: <String>['Stato anabolico/catabolico', 'Solo testosterone', 'Solo stress', 'Massa grassa'], difficulty: 'Hard'),
    const QuizQuestion(id: 'h10', questionText: 'Quale enzima degrada ATP per energia?', answers: <String>['ATPasi miosinica', 'Creatin chinasi', 'Lattato deidrogenasi', 'Adenilato ciclasi'], difficulty: 'Hard'),
  ],
};

/// Builds a shuffled quiz session: question order and answer order are
/// randomised, and `correctAnswerIndex` is remapped to the new answer order so
/// the correct answer is preserved. All 10 questions of the difficulty are used.
List<QuizQuestion> buildQuizSession(String difficulty, {Random? random}) {
  final Random rng = random ?? Random();
  final List<QuizQuestion> base = _quizQuestions[difficulty] ?? <QuizQuestion>[];
  return base.map((QuizQuestion q) {
    final List<int> order =
        List<int>.generate(q.answers.length, (int i) => i)..shuffle(rng);
    return q.copyWith(
      answers: order.map((int i) => q.answers[i]).toList(),
      correctAnswerIndex: order.indexOf(q.correctAnswerIndex),
    );
  }).toList()
    ..shuffle(rng);
}

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> with SingleTickerProviderStateMixin {
  String _selectedDifficulty = '';
  List<QuizQuestion> _questions = <QuizQuestion>[];
  int _currentIndex = 0;
  int _score = 0;
  int _timeLeft = 600;
  bool _isPlaying = false;
  bool _isFinished = false;
  bool _isSaving = false;
  bool _answerSelected = false;
  int? _selectedAnswer;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _checkCooldown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool _checkCooldown() {
    final storage = ref.read(storageServiceProvider);
    final String quizTime = storage.getLastQuizTime();
    final DateTime? last = DateTime.tryParse(quizTime);
    final bool active = last != null &&
        DateTime.now().difference(last) < const Duration(days: 7);
    _timeLeft = active ? -1 : 600;
    return active;
  }

  void _startQuiz(String difficulty) {
    if (_checkCooldown()) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quiz in cooldown: riprova tra qualche giorno.')),
      );
      return;
    }
    _timer?.cancel();
    _selectedDifficulty = difficulty;
    _questions = buildQuizSession(difficulty);
    _currentIndex = 0;
    _score = 0;
    _timeLeft = 600;
    _isPlaying = true;
    _isFinished = false;
    _isSaving = false;
    _answerSelected = false;
    _selectedAnswer = null;
    _startTimer();
    setState(() {});
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted || !_isPlaying || _isFinished) {
        timer.cancel();
        return;
      }
      setState(() => _timeLeft = max(0, _timeLeft - 1));
      if (_timeLeft <= 0) _finishQuiz();
    });
  }

  void _selectAnswer(int index) {
    if (_answerSelected || _isFinished || !_isPlaying) return;
    final QuizQuestion question = _questions[_currentIndex];
    setState(() {
      _answerSelected = true;
      _selectedAnswer = index;
      if (index == question.correctAnswerIndex) {
        _score += 10;
      }
    });

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) _nextQuestion();
    });
  }

  void _nextQuestion() {
    if (!_isPlaying || _isFinished) return;
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _answerSelected = false;
        _selectedAnswer = null;
      });
    } else {
      _finishQuiz();
    }
  }

  void _finishQuiz() {
    if (_isFinished) return;
    _timer?.cancel();
    setState(() {
      _isPlaying = false;
      _isFinished = true;
      _answerSelected = false;
      _selectedAnswer = null;
    });
    _saveResult();
  }

  Future<void> _saveResult() async {
    final int correctAnswers = _score ~/ 10;
    if (correctAnswers < 10) {
      // Failure: stays on the result screen ("Ritenta!"), no points, no cooldown.
      return;
    }

    setState(() => _isSaving = true);
    try {
      final storage = ref.read(storageServiceProvider);
      final firestore = ref.read(firestoreServiceProvider);
      UserProfile profile = await storage.loadProfile();

      final int increment = ScoreEngine.quizIncrement(_selectedDifficulty);
      profile = profile.copyWith(totalScore: profile.totalScore + increment);

      await storage.saveProfile(profile);
      await firestore.updateProfile(profile);
      await storage.setLastQuizTime(DateTime.now().toIso8601String());

      if (mounted) {
        context.go('/challenge/game-over', extra: <String, GameResult>{
          'result': GameResult(
            gameType: 'Quiz $_selectedDifficulty',
            score: _score,
            scoreIncrement: increment,
            tierUpgraded: increment > 0 &&
                ScoreEngine.getBodyTier(profile.totalScore - increment) !=
                    ScoreEngine.getBodyTier(profile.totalScore),
            oldTier: ScoreEngine.getBodyTier(profile.totalScore - increment),
            newTier: ScoreEngine.getBodyTier(profile.totalScore),
          ),
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Errore salvataggio: $e'), backgroundColor: DesignTokens.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? colors.notte : colors.paper;
    final ink = isDark ? colors.notteText : colors.ink;
    final inkSoft = isDark ? colors.notteTextSoft : colors.inkSoft;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: bg,
        body: Stack(
          children: <Widget>[
            Positioned.fill(
              child: PrintTexture(
                color: ink,
                spacing: 16,
                dotRadius: 0.8,
                opacity: isDark ? 0.03 : 0.04,
              ),
            ),
            SafeArea(
              child: _isFinished
                  ? _ResultView(
                      ink: ink,
                      inkSoft: inkSoft,
                      correctAnswers: _score ~/ 10,
                      total: _questions.isEmpty ? 10 : _questions.length,
                      increment: ScoreEngine.quizIncrement(_selectedDifficulty),
                      isSaving: _isSaving,
                      selectedDifficulty: _selectedDifficulty,
                      onReplay: () => setState(() {
                        _isFinished = false;
                        _isPlaying = false;
                        _isSaving = false;
                        _answerSelected = false;
                        _selectedAnswer = null;
                        _timeLeft = 600;
                      }),
                      onExit: () => context.go('/challenge'),
                    )
                  : _isPlaying
                      ? _QuizView(
                          ink: ink,
                          inkSoft: inkSoft,
                          questions: _questions,
                          currentIndex: _currentIndex,
                          timeLeft: _timeLeft,
                          score: _score,
                          selectedAnswer: _selectedAnswer,
                          answerSelected: _answerSelected,
                          onSelectAnswer: _selectAnswer,
                        )
                      : _DifficultySelectView(
                          ink: ink,
                          inkSoft: inkSoft,
                          onStartQuiz: _startQuiz,
                          cooldownActive: _timeLeft < 0,
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Difficulty selection as three ticket stubs (ocra, verde, rosso).
class _DifficultySelectView extends StatelessWidget {
  final Color ink;
  final Color inkSoft;
  final ValueChanged<String> onStartQuiz;
  final bool cooldownActive;

  const _DifficultySelectView({
    required this.ink,
    required this.inkSoft,
    required this.onStartQuiz,
    required this.cooldownActive,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? colors.notteSurface : colors.card;
    final border = isDark ? colors.notteOutline : colors.ink;
    final onColor = isDark ? colors.notteText : colors.ink;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(DesignTokens.spaceXL),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: DesignTokens.spaceL),
            Text(
              'Edizione Quiz',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: DesignTokens.fontDisplay,
                fontSize: DesignTokens.fontSizeDisplayM,
                height: 1.05,
                color: ink,
              ),
            ),
            const SizedBox(height: DesignTokens.spaceS),
            Text(
              'Rispondi correttamente a tutte le 10 domande per guadagnare punti',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: DesignTokens.fontBody,
                fontSize: DesignTokens.fontSizeBodyL,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: onColor.withOpacity(0.88),
              ),
            ),
            const SizedBox(height: DesignTokens.spaceXL),
            _TicketStub(
              label: 'FACILE',
              reward: '+1 pt',
              description: '10 domande base',
              color: isDark ? colors.verdeLight : colors.verde,
              inkSoft: isDark ? colors.notteTextSoft : colors.inkSoft,
              onTap: () => onStartQuiz('Easy'),
            ),
            const SizedBox(height: DesignTokens.spaceM),
            _TicketStub(
              label: 'NORMALE',
              reward: '+2 pt',
              description: '10 domande intermedie',
              color: isDark ? colors.azzurroLight : colors.azzurro,
              inkSoft: isDark ? colors.notteTextSoft : colors.inkSoft,
              onTap: () => onStartQuiz('Normal'),
            ),
            const SizedBox(height: DesignTokens.spaceM),
            _TicketStub(
              label: 'DIFFICILE',
              reward: '+3 pt',
              description: '10 domande avanzate',
              color: isDark ? colors.rossoLight : colors.rosso,
              inkSoft: isDark ? colors.notteTextSoft : colors.inkSoft,
              onTap: () => onStartQuiz('Hard'),
            ),
            if (cooldownActive) ...<Widget>[
              const SizedBox(height: DesignTokens.spaceL),
              Container(
                padding: const EdgeInsets.all(DesignTokens.spaceM),
                decoration: BoxDecoration(
                  color: (isDark ? colors.ocraLight : colors.ocra).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                  border: Border.all(
                    color: (isDark ? colors.ocraLight : colors.ocra).withOpacity(0.4),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.schedule, color: isDark ? colors.ocraLight : colors.ink),
                    const SizedBox(width: DesignTokens.spaceS),
                    Expanded(
                      child: Text(
                        'Quiz in cooldown. Riprova tra qualche giorno.',
                        style: TextStyle(
                          fontFamily: DesignTokens.fontBody,
                          fontSize: DesignTokens.fontSizeBodyM,
                          color: isDark ? colors.ocraLight : colors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Ticket stub for difficulty selection.
class _TicketStub extends StatelessWidget {
  final String label;
  final String reward;
  final String description;
  final Color color;
  final Color inkSoft;
  final VoidCallback onTap;

  const _TicketStub({
    required this.label,
    required this.reward,
    required this.description,
    required this.color,
    required this.inkSoft,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? colors.notteSurface : colors.card;
    final border = isDark ? colors.notteOutline : colors.ink;
    final onColor = isDark ? colors.notte : colors.ink;

    return Material(
      color: card,
      borderRadius: BorderRadius.circular(DesignTokens.radiusL),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
        child: Container(
          padding: const EdgeInsets.all(DesignTokens.spaceL),
          decoration: BoxDecoration(
            border: Border.all(color: border, width: 2),
            borderRadius: BorderRadius.circular(DesignTokens.radiusL),
          ),
          child: Row(
            children: <Widget>[
              // Left coloured strip (ticket edge)
              Container(
                width: 8,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(DesignTokens.radiusL - 2),
                    bottomLeft: Radius.circular(DesignTokens.radiusL - 2),
                  ),
                ),
              ),
              const SizedBox(width: DesignTokens.spaceM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          label,
                          style: TextStyle(
                            fontFamily: DesignTokens.fontDisplay,
                            fontSize: DesignTokens.fontSizeTitleL,
                            color: onColor,
                          ),
                        ),
                        const SizedBox(width: DesignTokens.spaceS),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignTokens.spaceS,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
                            border: Border.all(color: color, width: 1.5),
                          ),
                          child: Text(
                            reward,
                            style: TextStyle(
                              fontFamily: DesignTokens.fontBody,
                              fontSize: DesignTokens.fontSizeLabelS,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: DesignTokens.spaceXS),
                    Text(
                      description,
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
              Icon(Icons.chevron_right, color: inkSoft),
            ],
          ),
        ),
      ),
    );
  }
}

/// Unused local vars suppressed in _DifficultySelectView (card, border).

/// Active quiz view: paper card, timer strip, sticker-button answers.
class _QuizView extends StatelessWidget {
  final Color ink;
  final Color inkSoft;
  final List<QuizQuestion> questions;
  final int currentIndex;
  final int timeLeft;
  final int score;
  final int? selectedAnswer;
  final bool answerSelected;
  final ValueChanged<int> onSelectAnswer;

  const _QuizView({
    required this.ink,
    required this.inkSoft,
    required this.questions,
    required this.currentIndex,
    required this.timeLeft,
    required this.score,
    required this.selectedAnswer,
    required this.answerSelected,
    required this.onSelectAnswer,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? colors.notteSurface : colors.card;
    final border = isDark ? colors.notteOutline : colors.ink;
    final question = questions[currentIndex];
    final double progress = (currentIndex + 1) / questions.length;
    final int minutes = timeLeft ~/ 60;
    final int seconds = timeLeft % 60;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Timer strip + question counter
        Padding(
          padding: const EdgeInsets.fromLTRB(
            DesignTokens.spaceL,
            DesignTokens.spaceS,
            DesignTokens.spaceL,
            0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Domanda ${currentIndex + 1}/${questions.length}',
                style: TextStyle(
                  fontFamily: DesignTokens.fontBody,
                  fontSize: DesignTokens.fontSizeTitleM,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignTokens.spaceM,
                  vertical: DesignTokens.spaceXS,
                ),
                decoration: BoxDecoration(
                  color: timeLeft < 60
                      ? (isDark ? colors.rossoLight : colors.rosso).withOpacity(0.12)
                      : (isDark ? colors.azzurroLight : colors.azzurro).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                  border: Border.all(
                    color: timeLeft < 60
                        ? (isDark ? colors.rossoLight : colors.rosso)
                        : (isDark ? colors.azzurroLight : colors.azzurro),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  '$minutes:${seconds.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    fontFamily: DesignTokens.fontDisplay,
                    fontSize: DesignTokens.fontSizeHeadlineM,
                    fontWeight: FontWeight.w400,
                    color: timeLeft < 60
                        ? (isDark ? colors.rossoLight : colors.rosso)
                        : (isDark ? colors.azzurroLight : colors.azzurro),
                    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: DesignTokens.spaceM),
        // Progress strip
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceL),
          child: _QuizProgressStrip(progress: progress, ink: ink, isDark: isDark),
        ),
        const SizedBox(height: DesignTokens.spaceXL),
        // Question card (paper)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceL),
          child: Container(
            padding: const EdgeInsets.all(DesignTokens.spaceXL),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(DesignTokens.radiusL),
              border: Border.all(color: border, width: 2),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: (isDark ? Colors.black : colors.paperDeep).withOpacity(0.6),
                  offset: const Offset(0, 2),
                  blurRadius: 0,
                ),
                BoxShadow(
                  color: (isDark ? Colors.black : colors.ink).withOpacity(0.14),
                  offset: const Offset(0, 8),
                  blurRadius: 18,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  question.questionText,
                  style: TextStyle(
                    fontFamily: DesignTokens.fontBody,
                    fontSize: DesignTokens.fontSizeTitleL,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: ink,
                  ),
                ),
                const SizedBox(height: DesignTokens.spaceXL),
                // Answers as custom answer buttons
                ...List.generate(question.answers.length, (int i) {
                  final bool isSelected = selectedAnswer == i;
                  final bool isCorrect = i == question.correctAnswerIndex;
                  final bool showResult = answerSelected;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: DesignTokens.spaceM),
                    child: _AnswerButton(
                      label: '${String.fromCharCode(65 + i)}. ${question.answers[i]}',
                      selected: isSelected,
                      correct: isCorrect,
                      showResult: showResult,
                      ink: ink,
                      inkSoft: inkSoft,
                      card: card,
                      border: border,
                      colors: colors,
                      isDark: isDark,
                      onPressed: showResult ? null : () => onSelectAnswer(i),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        const Spacer(),
        // Page indicator dots
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceL),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(questions.length, (int i) => Container(
              width: i <= currentIndex ? 12 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: i <= currentIndex ? ink : ink.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
            )),
          ),
        ),
        const SizedBox(height: DesignTokens.spaceXL),
      ],
    );
  }
}

/// Custom answer button with state-dependent colours.
class _AnswerButton extends StatelessWidget {
  final String label;
  final bool selected;
  final bool correct;
  final bool showResult;
  final Color ink;
  final Color inkSoft;
  final Color card;
  final Color border;
  final AlbumColors colors;
  final bool isDark;
  final VoidCallback? onPressed;

  const _AnswerButton({
    required this.label,
    required this.selected,
    required this.correct,
    required this.showResult,
    required this.ink,
    required this.inkSoft,
    required this.card,
    required this.border,
    required this.colors,
    required this.isDark,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {

    Color fill;
    Color textColor;
    Color borderColor;
    IconData? trailingIcon;
    Color iconColor = Colors.transparent;

    if (showResult) {
      if (correct) {
        fill = isDark ? colors.verdeLight.withOpacity(0.18) : colors.verde.withOpacity(0.12);
        textColor = isDark ? colors.verdeLight : colors.verde;
        borderColor = isDark ? colors.verdeLight : colors.verde;
        trailingIcon = Icons.check;
        iconColor = isDark ? colors.verdeLight : colors.verde;
      } else if (selected) {
        fill = isDark ? colors.rossoLight.withOpacity(0.18) : colors.rossoDeep.withOpacity(0.12);
        textColor = isDark ? colors.rossoLight : colors.rossoDeep;
        borderColor = isDark ? colors.rossoLight : colors.rossoDeep;
        trailingIcon = Icons.close;
        iconColor = isDark ? colors.rossoLight : colors.rossoDeep;
      } else {
        fill = card;
        textColor = ink;
        borderColor = border.withOpacity(0.3);
      }
    } else {
      if (selected) {
        fill = (isDark ? colors.azzurroLight : colors.azzurro).withOpacity(0.12);
        textColor = isDark ? colors.azzurroLight : colors.azzurro;
        borderColor = isDark ? colors.azzurroLight : colors.azzurro;
      } else {
        fill = card;
        textColor = ink;
        borderColor = border.withOpacity(0.3);
      }
    }

    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(DesignTokens.radiusM),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(DesignTokens.radiusM),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(DesignTokens.spaceM),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor, width: 2),
            borderRadius: BorderRadius.circular(DesignTokens.radiusM),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: borderColor, width: 2),
                  color: selected && !showResult
                      ? (isDark ? colors.azzurroLight : colors.azzurro)
                      : Colors.transparent,
                ),
                child: showResult && trailingIcon != null
                    ? Icon(trailingIcon, color: iconColor, size: 16)
                    : (selected && !showResult
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null),
              ),
              const SizedBox(width: DesignTokens.spaceM),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: DesignTokens.fontBody,
                    fontSize: DesignTokens.fontSizeBodyL,
                    fontWeight: FontWeight.w500,
                    color: textColor,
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

/// Simple progress strip for quiz.
class _QuizProgressStrip extends StatelessWidget {
  final double progress;
  final Color ink;
  final bool isDark;

  const _QuizProgressStrip({
    required this.progress,
    required this.ink,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final track = isDark ? colors.notteOutline : colors.ink.withOpacity(0.1);
    final fill = isDark ? colors.azzurroLight : colors.azzurro;

    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: track,
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}

/// Result view with stamp result.
class _ResultView extends StatelessWidget {
  final Color ink;
  final Color inkSoft;
  final int correctAnswers;
  final int total;
  final int increment;
  final bool isSaving;
  final String selectedDifficulty;
  final VoidCallback onReplay;
  final VoidCallback onExit;

  const _ResultView({
    required this.ink,
    required this.inkSoft,
    required this.correctAnswers,
    required this.total,
    required this.increment,
    required this.isSaving,
    required this.selectedDifficulty,
    required this.onReplay,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? colors.notteSurface : colors.card;
    final border = isDark ? colors.notteOutline : colors.ink;
    final passed = correctAnswers >= 10;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DesignTokens.spaceXL),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            padding: const EdgeInsets.all(DesignTokens.spaceXXL),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(DesignTokens.radiusL),
              border: Border.all(color: border, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                StampBadge(
                  label: passed ? 'COMPLETATO' : 'RISULTATO',
                  variant: passed ? StampVariant.verde : StampVariant.neutral,
                  rotationDegrees: -2,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignTokens.spaceL,
                    vertical: DesignTokens.spaceM,
                  ),
                ),
                const SizedBox(height: DesignTokens.spaceL),
                Text(
                  passed ? 'Complimenti!' : 'Ritenta!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: DesignTokens.fontDisplay,
                    fontSize: DesignTokens.fontSizeDisplayM,
                    height: 1.05,
                    color: passed ? ink : inkSoft,
                  ),
                ),
                const SizedBox(height: DesignTokens.spaceM),
                Text(
                  '$correctAnswers/$total risposte corrette',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: DesignTokens.fontBody,
                    fontSize: DesignTokens.fontSizeBodyL,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                    color: inkSoft,
                  ),
                ),
                if (passed) ...<Widget>[
                  const SizedBox(height: DesignTokens.spaceS),
                  Text(
                    '+$increment punti total score!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: DesignTokens.fontDisplay,
                      fontSize: DesignTokens.fontSizeHeadlineL,
                      color: isDark ? colors.ocraLight : colors.ocra,
                      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                    ),
                  ),
                ],
                const SizedBox(height: DesignTokens.spaceXL),
                if (isSaving)
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(ink),
                    ),
                  )
                else
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: StickerButton(
                          label: 'Rigioca',
                          variant: StickerButtonVariant.outlined,
                          leadingIcon: Icons.refresh,
                          onPressed: onReplay,
                        ),
                      ),
                      const SizedBox(width: DesignTokens.spaceM),
                      Expanded(
                        child: StickerButton(
                          label: passed ? 'Continua' : 'Torna alle sfide',
                          leadingIcon: Icons.arrow_back,
                          onPressed: onExit,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}