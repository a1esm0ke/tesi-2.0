import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/src/shared_preferences_legacy.dart';
import 'package:tesi_fitness/core/services/cloudinary_service.dart';
import 'package:tesi_fitness/core/services/firestore_service.dart';
import 'package:tesi_fitness/core/services/storage_service.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/models/app_models.dart';
import '../../../../core/services/score_engine.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/loading_overlay.dart';

final List<QuestExercise> _exerciseList = <QuestExercise>[
  const QuestExercise(exerciseName: 'Push-up', imageAssetPath: 'assets/images/exercises/pushup.png'),
  const QuestExercise(exerciseName: 'Squat', imageAssetPath: 'assets/images/exercises/squat.png'),
  const QuestExercise(exerciseName: 'Plank', imageAssetPath: 'assets/images/exercises/plank.png'),
  const QuestExercise(exerciseName: 'Burpee', imageAssetPath: 'assets/images/exercises/burpee.png'),
  const QuestExercise(exerciseName: 'Mountain Climber', imageAssetPath: 'assets/images/exercises/mountain_climber.png'),
  const QuestExercise(exerciseName: 'Jumping Jacks', imageAssetPath: 'assets/images/exercises/jumping_jacks.png'),
  const QuestExercise(exerciseName: 'Lunges', imageAssetPath: 'assets/images/exercises/lunges.png'),
  const QuestExercise(exerciseName: 'Sit-ups', imageAssetPath: 'assets/images/exercises/situp.png'),
  const QuestExercise(exerciseName: 'Tricep Dips', imageAssetPath: 'assets/images/exercises/dips.png'),
  const QuestExercise(exerciseName: 'Wall Sit', imageAssetPath: 'assets/images/exercises/wall_sit.png'),
];

class QuestScreen extends ConsumerStatefulWidget {
  const QuestScreen({super.key});

  @override
  ConsumerState<QuestScreen> createState() => _QuestScreenState();
}

class _QuestScreenState extends ConsumerState<QuestScreen> {
  List<QuestExercise> _selectedExercises = <QuestExercise>[];
  String _enemyId = '';
  Map<String, String> _enemyVideos = <String, String>{};
  Map<String, bool> _checkmarks = <String, bool>{};
  int _weeklyScore = 0;
  bool _isLoading = true;
  String? _error;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadQuest();
  }

  List<int> _resolveIndices(String? stored, int count) {
    if (stored != null && stored.isNotEmpty) {
      final List<int> parsed = stored
          .split(',')
          .map((String s) => int.tryParse(s.trim()))
          .whereType<int>()
          .where((int i) => i >= 0 && i < _exerciseList.length)
          .toList();
      if (parsed.length == count && parsed.toSet().length == count) {
        return parsed;
      }
    }
    return List<int>.generate(min(count, _exerciseList.length), (int i) => i);
  }

  int _countApproved(Map<String, bool> marks, String enemyId) {
    int approved = 0;
    for (int i = 0; i < _selectedExercises.length; i++) {
      if (marks['checkmark_${i + 1}_$enemyId'] ?? false) approved++;
    }
    return approved;
  }

  Future<void> _loadQuest() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final StorageService storage = ref.read(storageServiceProvider);
      final FirestoreService firestore = ref.read(firestoreServiceProvider);
      final SharedPreferences prefs = ref.read(sharedPreferencesProvider);

      UserProfile profile = await storage.loadProfile();
      final String currentWeek = ScoreEngine.currentWeekKey();
      if (profile.lastWeekReset != currentWeek) {
        profile = profile.copyWith(
          totalScore: profile.totalScore + profile.weeklyQuestScore,
          weeklyQuestScore: 0,
          checkmarks: <String, bool>{},
          lastWeekReset: currentWeek,
          exerciseVideoUrls: <String, String>{},
        );
        await storage.saveProfile(profile);
        await firestore.weeklyRollup();
        await firestore.resetEnemyCheckmarks(profile.userId);
      }

      final String enemyId = prefs.getString('EnemyID') ?? '';
      final Map<String, String> videoUrls =
          Map<String, String>.from(profile.exerciseVideoUrls);

      List<int> indices;
      if (videoUrls.isEmpty) {
        indices = List<int>.generate(_exerciseList.length, (int i) => i)
          ..shuffle();
        indices = indices.take(3).toList()..sort();
        await prefs.setString('quest_selected_indices', indices.join(','));
        final Map<String, String> newVideoUrls = <String, String>{};
        for (int i = 0; i < indices.length; i++) {
          newVideoUrls['esercizio${i + 1}'] = '';
        }
        profile = profile.copyWith(exerciseVideoUrls: newVideoUrls);
        await storage.saveProfile(profile);
      } else {
        indices = _resolveIndices(
          prefs.getString('quest_selected_indices'),
          videoUrls.length,
        );
      }

      final List<QuestExercise> selected =
          List<QuestExercise>.generate(indices.length, (int i) {
        final String url = videoUrls['esercizio${i + 1}'] ?? '';
        return _exerciseList[indices[i]].copyWith(
          videoUrl: url,
          isUploaded: url.isNotEmpty,
        );
      });

      Map<String, String> enemyVideos = <String, String>{};
      if (enemyId.isNotEmpty) {
        final Map<String, dynamic>? dynamicVideos =
            await firestore.getEnemyQuestVideos(enemyId);
        if (dynamicVideos != null) {
          enemyVideos = dynamicVideos.map(
              (String k, dynamic v) => MapEntry(k, v?.toString() ?? ''));
        }
      }

      profile = await firestore.pullCheckmarks(enemyId, profile);
      final Map<String, bool> checkmarks =
          Map<String, bool>.from(profile.checkmarks);

      if (!mounted) return;
      setState(() {
        _enemyId = enemyId;
        _enemyVideos = enemyVideos;
        _selectedExercises = selected;
        _checkmarks = checkmarks;
        _weeklyScore = _countApproved(checkmarks, enemyId);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Errore caricamento quest: $e';
      });
    }
  }

  Future<void> _uploadVideo(int index) async {
    XFile? picked;
    try {
      picked = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(seconds: 60),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Impossibile aprire la galleria: $e'),
            backgroundColor: DesignTokens.error,
          ),
        );
      }
      return;
    }
    if (picked == null) return;

    if (mounted) setState(() => _isLoading = true);

    try {
      final CloudinaryService cloudinary = ref.read(cloudinaryServiceProvider);
      final FirestoreService firestore = ref.read(firestoreServiceProvider);
      final StorageService storage = ref.read(storageServiceProvider);
      UserProfile profile = await storage.loadProfile();

      final File file = File(picked.path);
      final String? url = await cloudinary.uploadVideo(file);

      if (url == null || url.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Caricamento non riuscito. Controlla la connessione e riprova.'),
              backgroundColor: DesignTokens.error,
            ),
          );
        }
        return;
      }

      final String key = 'esercizio${index + 1}';
      final Map<String, String> newVideoUrls =
          Map<String, String>.from(profile.exerciseVideoUrls);
      newVideoUrls[key] = url;
      profile = profile.copyWith(exerciseVideoUrls: newVideoUrls);
      await storage.saveProfile(profile);
      await firestore.saveVideoUrl(key, url);

      if (mounted) {
        setState(() {
          _selectedExercises[index] = _selectedExercises[index]
              .copyWith(videoUrl: url, isUploaded: true);
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Video caricato!'),
              backgroundColor: DesignTokens.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Errore upload: $e'),
              backgroundColor: DesignTokens.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _approveCheckmark(int index) async {
    try {
      final FirestoreService firestore = ref.read(firestoreServiceProvider);
      final StorageService storage = ref.read(storageServiceProvider);
      final UserProfile profile = await storage.loadProfile();

      await firestore.approveCheckmark(index, _enemyId);

      final Map<String, bool> updatedCheckmarks =
          Map<String, bool>.from(_checkmarks);
      updatedCheckmarks['checkmark_${index + 1}_$_enemyId'] = true;

      UserProfile updatedProfile = await firestore.pullCheckmarks(
        _enemyId,
        profile.copyWith(checkmarks: updatedCheckmarks),
      );
      final Map<String, bool> merged =
          Map<String, bool>.from(updatedProfile.checkmarks)
            ..addAll(updatedCheckmarks);
      final int approved = _countApproved(merged, _enemyId);
      updatedProfile = profile.copyWith(
        checkmarks: merged,
        weeklyQuestScore: approved,
      );
      await storage.saveProfile(updatedProfile);

      if (!mounted) return;
      setState(() {
        _checkmarks = merged;
        _weeklyScore = approved;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Errore: $e'), backgroundColor: DesignTokens.error),
        );
      }
    }
  }

  Future<void> _playVideo(String url) async {
    if (url.isEmpty) return;
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(16),
        child: _VideoDialog(videoUrl: url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isLoading,
      message: 'Caricamento quest...',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quest Settimanale'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/challenge'),
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(DesignTokens.spaceL),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.error_outline, size: 48, color: DesignTokens.error),
                          const SizedBox(height: DesignTokens.spaceM),
                          const Text('Errore', style: TextStyle(fontFamily: DesignTokens.fontFamily, fontSize: 20, fontWeight: FontWeight.w700, color: DesignTokens.error)),
                          const SizedBox(height: DesignTokens.spaceS),
                          Text(_error!, style: const TextStyle(fontFamily: DesignTokens.fontFamily, color: DesignTokens.textSecondary), textAlign: TextAlign.center),
                          const SizedBox(height: DesignTokens.spaceL),
                          AppButton(label: 'Riprova', icon: Icons.refresh, onTap: _loadQuest),
                        ],
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(DesignTokens.spaceM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Card(
                          color: DesignTokens.primary.withOpacity(0.1),
                          child: Padding(
                            padding: const EdgeInsets.all(DesignTokens.spaceM),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: <Widget>[
                                _ScoreStat('Tuoi video', '${_selectedExercises.where((QuestExercise e) => e.isUploaded).length}/3', Icons.videocam, DesignTokens.primary),
                                _ScoreStat('Approvati', '$_weeklyScore/3', Icons.check_circle, DesignTokens.success),
                                _ScoreStat('Punti', '$_weeklyScore', Icons.star, DesignTokens.accent),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: DesignTokens.spaceM),

                        Expanded(
                          child: ListView.builder(
                            itemCount: _selectedExercises.length,
                            itemBuilder: (_, int i) => _ExerciseCard(
                              exercise: _selectedExercises[i],
                              index: i,
                              myVideoUrl: _selectedExercises[i].videoUrl,
                              enemyVideoUrl: _enemyVideos['esercizio${i + 1}'] ?? '',
                              isApproved: _checkmarks['checkmark_${i + 1}_$_enemyId'] ?? false,
                              onUpload: () => _uploadVideo(i),
                              onPlayMyVideo: () => _playVideo(_selectedExercises[i].videoUrl),
                              onPlayEnemyVideo: () => _playVideo(_enemyVideos['esercizio${i + 1}'] ?? ''),
                              onApprove: () => _approveCheckmark(i),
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

class _ScoreStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _ScoreStat(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontFamily: DesignTokens.fontFamily, fontSize: 20, fontWeight: FontWeight.w700, color: color)),
        Text(label, style: const TextStyle(fontFamily: DesignTokens.fontFamily, fontSize: 12, color: DesignTokens.textSecondary)),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final QuestExercise exercise;
  final int index;
  final String myVideoUrl;
  final String enemyVideoUrl;
  final bool isApproved;
  final VoidCallback onUpload;
  final VoidCallback onPlayMyVideo;
  final VoidCallback onPlayEnemyVideo;
  final VoidCallback onApprove;

  const _ExerciseCard({
    required this.exercise,
    required this.index,
    required this.myVideoUrl,
    required this.enemyVideoUrl,
    required this.isApproved,
    required this.onUpload,
    required this.onPlayMyVideo,
    required this.onPlayEnemyVideo,
    required this.onApprove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: DesignTokens.spaceM),
      elevation: DesignTokens.elevationS,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusM)),
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.spaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: DesignTokens.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                  ),
                  child: Center(
                    child: Text('${index + 1}', style: const TextStyle(fontFamily: DesignTokens.fontFamily, fontSize: 20, fontWeight: FontWeight.w700, color: DesignTokens.primary)),
                  ),
                ),
                const SizedBox(width: DesignTokens.spaceM),
                Expanded(
                  child: Text(
                    exercise.exerciseName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                if (exercise.isUploaded)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: DesignTokens.success.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(Icons.check, size: 14, color: DesignTokens.success),
                        SizedBox(width: 4),
                        Text('Caricato', style: TextStyle(fontFamily: DesignTokens.fontFamily, fontSize: 12, fontWeight: FontWeight.w600, color: DesignTokens.success)),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: DesignTokens.spaceM),
            Row(
              children: <Widget>[
                Expanded(
                  child: _VideoButton(
                    label: 'Il mio video',
                    hasVideo: myVideoUrl.isNotEmpty,
                    onTap: onUpload,
                    onPlay: onPlayMyVideo,
                    color: DesignTokens.primary,
                  ),
                ),
                const SizedBox(width: DesignTokens.spaceS),
                Expanded(
                  child: _VideoButton(
                    label: 'Video competitor',
                    hasVideo: enemyVideoUrl.isNotEmpty,
                    onPlay: onPlayEnemyVideo,
                    color: const Color(0xFF9C27B0),
                  ),
                ),
              ],
            ),
            if (enemyVideoUrl.isNotEmpty) ...<Widget>[
              const SizedBox(height: DesignTokens.spaceM),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isApproved ? null : onApprove,
                      icon: Icon(isApproved ? Icons.check_circle : Icons.check_circle_outline),
                      label: Text(isApproved ? 'Approvato' : 'Approva'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isApproved ? DesignTokens.success : DesignTokens.primary,
                        side: BorderSide(color: isApproved ? DesignTokens.success : DesignTokens.primary),
                      ),
                    ),
                  ),
                  if (isApproved)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: DesignTokens.success.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(Icons.verified, size: 16, color: DesignTokens.success),
                          SizedBox(width: 4),
                          Text('Punto guadagnato!', style: TextStyle(fontFamily: DesignTokens.fontFamily, fontSize: 12, fontWeight: FontWeight.w600, color: DesignTokens.success)),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ).animate().fadeIn(delay: Duration(milliseconds: index * 100)).slideY(begin: 0.2),
    );
    }
}

class _VideoButton extends StatelessWidget {
  final String label;
  final bool hasVideo;
  final VoidCallback? onTap;
  final VoidCallback? onPlay;
  final Color color;

  const _VideoButton({
    required this.label,
    required this.hasVideo,
    required this.color, this.onTap,
    this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (hasVideo && onPlay != null)
          OutlinedButton.icon(
            onPressed: onPlay,
            icon: Icon(Icons.play_arrow, color: color),
            label: Text('Guarda', style: TextStyle(color: color)),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: color),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusS)),
            ),
          )
        else if (onTap != null)
          OutlinedButton.icon(
            onPressed: onTap,
            icon: Icon(Icons.cloud_upload, color: color),
            label: Text(label, style: TextStyle(color: color)),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: color),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusS)),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(DesignTokens.radiusS),
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
            ),
            child: const Text(
              'Nessun video',
              style: TextStyle(fontFamily: DesignTokens.fontFamily, fontSize: 14, color: DesignTokens.textSecondary),
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontFamily: DesignTokens.fontFamily, fontSize: 12, color: DesignTokens.textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _VideoDialog extends StatefulWidget {
  final String videoUrl;

  const _VideoDialog({required this.videoUrl});

  @override
  State<_VideoDialog> createState() => _VideoDialogState();
}

class _VideoDialogState extends State<_VideoDialog> {
  late final VideoPlayerController _controller;
  bool _initialized = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() => _initialized = true);
      _controller.play();
    }).catchError((Object e) {
      if (!mounted) return;
      setState(() => _error = 'Impossibile riprodurre il video.');
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: _initialized && _controller.value.aspectRatio > 0
          ? _controller.value.aspectRatio
          : 16 / 9,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          if (_initialized)
            Center(
              child: AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
            )
          else if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _error!,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            )
          else
            const CircularProgressIndicator(color: Colors.white),
          if (_initialized)
            IconButton(
              iconSize: 56,
              color: Colors.white,
              icon: Icon(_controller.value.isPlaying
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_filled),
              onPressed: () {
                setState(() {
                  _controller.value.isPlaying
                      ? _controller.pause()
                      : _controller.play();
                });
              },
            ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              color: Colors.white,
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}
