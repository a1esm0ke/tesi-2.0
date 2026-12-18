import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tesi_fitness/core/services/firestore_service.dart';
import 'package:tesi_fitness/core/services/storage_service.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/models/app_models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/error_display.dart';
import '../../../../shared/widgets/loading_overlay.dart';

class CompetitorListScreen extends ConsumerStatefulWidget {
  const CompetitorListScreen({super.key});

  @override
  ConsumerState<CompetitorListScreen> createState() => _CompetitorListScreenState();
}

class _CompetitorListScreenState extends ConsumerState<CompetitorListScreen> {
  List<Competitor> _competitors = <Competitor>[];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCompetitors();
  }

  Future<void> _loadCompetitors() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final StorageService storage = ref.read(storageServiceProvider);
      final FirestoreService firestore = ref.read(firestoreServiceProvider);

      final List<String> ids = await storage.loadScannedCompetitors();
      final List<Competitor> remote =
          await firestore.getScannedCompetitors(ids);
      final Set<String> remoteIds =
          remote.map((Competitor c) => c.competitorId).toSet();
      final List<Competitor> merged = <Competitor>[
        ...remote,
        for (final String id in ids)
          if (!remoteIds.contains(id))
            Competitor(competitorId: id, name: id, totalScore: 0),
      ]..sort((Competitor a, Competitor b) =>
          b.totalScore.compareTo(a.totalScore));

      if (!mounted) return;
      setState(() {
        _competitors = merged;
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

  void _showCompetitorDetail(Competitor competitor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CompetitorDetailSheet(competitor: competitor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('I miei Competitor'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/main-menu'),
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCompetitors,
          ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        message: 'Caricamento competitor...',
        child: RefreshIndicator(
          onRefresh: _loadCompetitors,
          child: _error != null
              ? ErrorDisplay(message: _error!, onRetry: _loadCompetitors)
              : _competitors.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(Icons.people_outline, size: 80, color: DesignTokens.textSecondary.withOpacity(0.5)),
                          const SizedBox(height: DesignTokens.spaceL),
                          Text(
                            'Nessun competitor',
                            style: Theme.of(context).textTheme.displaySmall?.copyWith(color: DesignTokens.textSecondary),
                          ),
                          const SizedBox(height: DesignTokens.spaceS),
                          Text(
                            'Scansiona QR code per aggiungere competitor',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: DesignTokens.textSecondary),
                          ),
                          const SizedBox(height: DesignTokens.spaceL),
                          AppButton(
                            label: 'Apri QR Scanner',
                            icon: Icons.qr_code_scanner,
                            onTap: () => context.go('/qr-scanner'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(DesignTokens.spaceM),
                      itemCount: _competitors.length,
                      itemBuilder: (_, int i) => _CompetitorCard(
                        competitor: _competitors[i],
                        onTap: () => _showCompetitorDetail(_competitors[i]),
                      ).animate().fadeIn(delay: Duration(milliseconds: i * 100)).slideX(begin: 0.2),
                    ),
        ),
      ),
    );
  }
}

class _CompetitorCard extends StatelessWidget {
  final Competitor competitor;
  final VoidCallback onTap;

  const _CompetitorCard({
    required this.competitor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final BodyTier tier = BodyTier.values.firstWhere(
      (BodyTier t) => t == (competitor.totalScore <= 100 ? BodyTier.lean : competitor.totalScore <= 500 ? BodyTier.normal : BodyTier.heavy),
      orElse: () => BodyTier.lean,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: DesignTokens.spaceM),
      elevation: DesignTokens.elevationS,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusM)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignTokens.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spaceM),
          child: Row(
            children: <Widget>[
              Stack(
                children: <Widget>[
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: DesignTokens.primary.withOpacity(0.1),
                    backgroundImage: competitor.profileImageUrl.isNotEmpty
                        ? CachedNetworkImageProvider(competitor.profileImageUrl)
                        : null,
                    child: competitor.profileImageUrl.isEmpty
                        ? Icon(Icons.person, size: 30, color: DesignTokens.primary.withOpacity(0.5))
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: tier.color,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Text(
                        tier.label[0],
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: DesignTokens.spaceM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      competitor.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: <Widget>[
                        const Icon(Icons.star, size: 16, color: DesignTokens.accent),
                        const SizedBox(width: 4),
                        Text(
                          '${competitor.totalScore} pts',
                          style: const TextStyle(
                            fontFamily: DesignTokens.fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: DesignTokens.accent,
                          ),
                        ),
                        const SizedBox(width: DesignTokens.spaceM),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: tier.color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(DesignTokens.radiusS),
                          ),
                          child: Text(
                            tier.label,
                            style: TextStyle(
                              fontFamily: DesignTokens.fontFamily,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: tier.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: DesignTokens.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompetitorDetailSheet extends StatelessWidget {
  final Competitor competitor;

  const _CompetitorDetailSheet({required this.competitor});

  @override
  Widget build(BuildContext context) {
    final BodyTier tier = BodyTier.values.firstWhere(
      (BodyTier t) => t == (competitor.totalScore <= 100 ? BodyTier.lean : competitor.totalScore <= 500 ? BodyTier.normal : BodyTier.heavy),
      orElse: () => BodyTier.lean,
    );

    return Container(
      padding: const EdgeInsets.all(DesignTokens.spaceL),
      decoration: const BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(DesignTokens.radiusXL)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: DesignTokens.spaceL),
            decoration: BoxDecoration(
              color: DesignTokens.textSecondary.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          Stack(
            alignment: Alignment.bottomRight,
            children: <Widget>[
              CircleAvatar(
                radius: 60,
                backgroundColor: tier.color.withOpacity(0.1),
                backgroundImage: competitor.profileImageUrl.isNotEmpty
                    ? CachedNetworkImageProvider(competitor.profileImageUrl)
                    : null,
                child: competitor.profileImageUrl.isEmpty
                    ? Icon(Icons.person, size: 60, color: tier.color.withOpacity(0.5))
                    : null,
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: tier.color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: Text(
                  tier.label,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignTokens.spaceL),
          
          Text(
            competitor.name,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: DesignTokens.spaceS),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _DetailStat('Punteggio', '${competitor.totalScore}', Icons.star, DesignTokens.accent),
              const SizedBox(width: DesignTokens.spaceXL),
              _DetailStat('Livello', tier.label, Icons.trending_up, tier.color),
            ],
          ),
          
          const SizedBox(height: DesignTokens.spaceXL),
          
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  label: const Text('Chiudi'),
                ),
              ),
              const SizedBox(width: DesignTokens.spaceM),
              Expanded(
                child: AppButton(
                  label: 'Sfida',
                  icon: Icons.sports_mma,
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
          
          SizedBox(height: MediaQuery.of(context).viewPadding.bottom + DesignTokens.spaceL),
        ],
      ),
    );
  }
}

class _DetailStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _DetailStat(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontFamily: DesignTokens.fontFamily, fontSize: 24, fontWeight: FontWeight.w700, color: color)),
        Text(label, style: const TextStyle(fontFamily: DesignTokens.fontFamily, fontSize: 12, color: DesignTokens.textSecondary)),
      ],
    );
  }
}