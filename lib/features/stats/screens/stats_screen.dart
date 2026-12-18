import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tesi_fitness/core/models/app_models.dart';
import 'package:tesi_fitness/core/services/firestore_service.dart';
import 'package:tesi_fitness/core/services/storage_service.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/services/score_engine.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/loading_overlay.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _basalController = TextEditingController();
  final TextEditingController _trainingController = TextEditingController();
  final TextEditingController _bodyFatController = TextEditingController();

  bool _isLoading = false;
  int _currentStatsScore = 0;
  int _currentTotalScore = 0;
  String? _error;
  bool _hasCalculated = false;

  bool _isSaving = false;

  double? _parseDecimal(String value) => double.tryParse(value.trim().replaceAll(',', '.'));

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _ageController.dispose();
    _basalController.dispose();
    _trainingController.dispose();
    _bodyFatController.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);

    try {
      final StorageService storage = ref.read(storageServiceProvider);
      final FirestoreService firestore = ref.read(firestoreServiceProvider);
      await storage.loadProfile();

      await firestore.pullProfileFromFirebase(storage);
      final UserProfile updatedProfile = await storage.loadProfile();
      if (!mounted) return;
      _heightController.text =
          updatedProfile.height > 0 ? _formatNumber(updatedProfile.height) : '';
      _weightController.text =
          updatedProfile.weight > 0 ? _formatNumber(updatedProfile.weight) : '';
      _ageController.text =
          updatedProfile.age > 0 ? updatedProfile.age.toString() : '';
      _basalController.text = updatedProfile.basalMetabolism > 0
          ? _formatNumber(updatedProfile.basalMetabolism)
          : '';
      _trainingController.text = updatedProfile.trainingDaysPerWeek > 0
          ? updatedProfile.trainingDaysPerWeek.toString()
          : '';
      _bodyFatController.text = updatedProfile.bodyFatPercentage > 0
          ? _formatNumber(updatedProfile.bodyFatPercentage)
          : '';

      setState(() {
        _currentTotalScore = updatedProfile.totalScore;
        _currentStatsScore = updatedProfile.statsScore;
        _hasCalculated = updatedProfile.statsScore > 0;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Errore caricamento: $e';
      });
    }
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) return value.round().toString();
    return value.toString();
  }

  Future<void> _calculateAndSave() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final StorageService storage = ref.read(storageServiceProvider);
      final FirestoreService firestore = ref.read(firestoreServiceProvider);
      final UserProfile profile = await storage.loadProfile();

      final double height = _parseDecimal(_heightController.text)!;
      final double weight = _parseDecimal(_weightController.text)!;
      final int age = int.parse(_ageController.text.trim());
      final double basal = _parseDecimal(_basalController.text)!;
      final int training = int.parse(_trainingController.text.trim());
      final double bodyFat = _parseDecimal(_bodyFatController.text)!;

      final int newStatsScore = ScoreEngine.calcStatsScore(
        profile.copyWith(
          height: height,
          weight: weight,
          age: age,
          basalMetabolism: basal,
          trainingDaysPerWeek: training,
          bodyFatPercentage: bodyFat,
        ),
      );

      final UserProfile updatedProfile = profile.copyWith(
        height: height,
        weight: weight,
        age: age,
        basalMetabolism: basal,
        trainingDaysPerWeek: training,
        bodyFatPercentage: bodyFat,
        statsScore: newStatsScore,
        totalScore: profile.totalScore - profile.statsScore + newStatsScore,
      );

      await storage.saveProfile(updatedProfile);
      await firestore.updateProfile(updatedProfile);

      if (!mounted) return;
      setState(() {
        _currentStatsScore = newStatsScore;
        _currentTotalScore = updatedProfile.totalScore;
        _hasCalculated = true;
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('Statistiche salvate! Punteggio stats: $newStatsScore'),
            backgroundColor: DesignTokens.success),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _error = 'Errore salvataggio: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiche Fisiche'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/main-menu'),
        ),
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        message: 'Salvataggio...',
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(DesignTokens.spaceM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (_hasCalculated)
                  Column(
                    children: <Widget>[
                      Card(
                        color: DesignTokens.accent.withOpacity(0.1),
                        child: Padding(
                          padding: const EdgeInsets.all(DesignTokens.spaceM),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: <Widget>[
                              _ScoreDisplay(
                                  'Punteggio Totale',
                                  '$_currentTotalScore',
                                  Icons.star,
                                  DesignTokens.accent),
                              _ScoreDisplay(
                                  'Punteggio Stat',
                                  '$_currentStatsScore',
                                  Icons.fitness_center,
                                  DesignTokens.primary),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: DesignTokens.spaceM),
                    ],
                  )
                else
                  const SizedBox.shrink(),
                _StatInputField(
                  label: 'Altezza (cm)',
                  controller: _heightController,
                  icon: Icons.height,
                  validator: (String? v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Altezza obbligatoria';
                    }
                    final double? val = _parseDecimal(v);
                    if (val == null || val < 50 || val > 250) {
                      return 'Altezza non valida (50-250)';
                    }
                    return null;
                  },
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  suffixText: 'cm',
                ),
                const SizedBox(height: DesignTokens.spaceM),
                _StatInputField(
                  label: 'Peso (kg)',
                  controller: _weightController,
                  icon: Icons.monitor_weight,
                  validator: (String? v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Peso obbligatorio';
                    }
                    final double? val = _parseDecimal(v);
                    if (val == null || val < 20 || val > 300) {
                      return 'Peso non valido (20-300)';
                    }
                    return null;
                  },
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  suffixText: 'kg',
                ),
                const SizedBox(height: DesignTokens.spaceM),
                _StatInputField(
                  label: 'Età',
                  controller: _ageController,
                  icon: Icons.cake,
                  validator: (String? v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Età obbligatoria';
                    }
                    final int? val = int.tryParse(v.trim());
                    if (val == null || val < 10 || val > 100) {
                      return 'Età non valida (10-100)';
                    }
                    return null;
                  },
                  keyboardType: TextInputType.number,
                  suffixText: 'anni',
                ),
                const SizedBox(height: DesignTokens.spaceM),
                _StatInputField(
                  label: 'Metabolismo Basale (kcal)',
                  controller: _basalController,
                  icon: Icons.local_fire_department,
                  validator: (String? v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Metabolismo obbligatorio';
                    }
                    final double? val = _parseDecimal(v);
                    if (val == null || val < 500 || val > 5000) {
                      return 'Metabolismo non valido (500-5000)';
                    }
                    return null;
                  },
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  suffixText: 'kcal',
                ),
                const SizedBox(height: DesignTokens.spaceM),
                _StatInputField(
                  label: 'Giorni Allenamento/Settimana',
                  controller: _trainingController,
                  icon: Icons.calendar_today,
                  validator: (String? v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Giorni allenamento obbligatorio';
                    }
                    final int? val = int.tryParse(v.trim());
                    if (val == null || val < 0 || val > 7) {
                      return 'Giorni non validi (0-7)';
                    }
                    return null;
                  },
                  keyboardType: TextInputType.number,
                  suffixText: 'giorni',
                ),
                const SizedBox(height: DesignTokens.spaceM),
                _StatInputField(
                  label: 'Grasso Corporeo (%)',
                  controller: _bodyFatController,
                  icon: Icons.percent,
                  validator: (String? v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Grasso corporeo obbligatorio';
                    }
                    final double? val = _parseDecimal(v);
                    if (val == null || val < 2 || val > 50) {
                      return 'Grasso non valido (2-50)';
                    }
                    return null;
                  },
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  suffixText: '%',
                ),
                const SizedBox(height: DesignTokens.spaceXL),
                _error != null
                    ? Container(
                        padding: const EdgeInsets.all(DesignTokens.spaceM),
                        decoration: BoxDecoration(
                          color: DesignTokens.error.withOpacity(0.1),
                          borderRadius:
                              BorderRadius.circular(DesignTokens.radiusM),
                          border: Border.all(
                              color: DesignTokens.error.withOpacity(0.3)),
                        ),
                        child: Text(
                          _error!,
                          style: const TextStyle(
                              fontFamily: DesignTokens.fontFamily,
                              color: DesignTokens.error),
                          textAlign: TextAlign.center,
                        ),
                      ).animate().shake()
                    : const SizedBox.shrink(),
                AppButton(
                  label:
                      _hasCalculated ? 'Ricalcola e Salva' : 'Calcola e Salva',
                  icon: Icons.calculate,
                  onTap: _calculateAndSave,
                  isLoading: _isSaving,
                ),
                const SizedBox(height: DesignTokens.spaceM),
                Container(
                  padding: const EdgeInsets.all(DesignTokens.spaceM),
                  decoration: BoxDecoration(
                    color: DesignTokens.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                    border: Border.all(
                        color: DesignTokens.primary.withOpacity(0.3)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(Icons.info_outline, color: DesignTokens.primary),
                          SizedBox(width: DesignTokens.spaceS),
                          Text(
                            'Come funziona il punteggio',
                            style: TextStyle(
                                fontFamily: DesignTokens.fontFamily,
                                fontWeight: FontWeight.w600,
                                color: DesignTokens.primary),
                          ),
                        ],
                      ),
                      SizedBox(height: DesignTokens.spaceS),
                      Text(
                        'Il punteggio si basa su BMI, % grasso corporeo, allenamenti settimanali, metabolismo basale ed età. '
                        'Aggiorna i tuoi dati regolarmente per mantenere il punteggio accurato.',
                        style: TextStyle(
                            fontFamily: DesignTokens.fontFamily,
                            fontSize: 13,
                            color: DesignTokens.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreDisplay extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _ScoreDisplay(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(value,
            style: TextStyle(
                fontFamily: DesignTokens.fontFamily,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: color)),
        Text(label,
            style: const TextStyle(
                fontFamily: DesignTokens.fontFamily,
                fontSize: 12,
                color: DesignTokens.textSecondary)),
      ],
    );
  }
}

class _StatInputField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final String? suffixText;

  const _StatInputField({
    required this.label,
    required this.controller,
    required this.icon,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.suffixText,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: DesignTokens.primary),
        suffixText: suffixText,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DesignTokens.radiusS)),
      ),
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
    );
  }
}
