import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tesi_fitness/core/services/storage_service.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../shared/widgets/app_button.dart';

class QRScannerScreen extends ConsumerStatefulWidget {
  const QRScannerScreen({super.key});

  @override
  ConsumerState<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends ConsumerState<QRScannerScreen> {
  final MobileScannerController _scannerController = MobileScannerController(
    
  );
  bool _isScanning = true;
  bool _flashOn = false;
  String? _lastScannedId;
  bool _showResult = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _toggleTorch() async {
    try {
      await _scannerController.toggleTorch();
      if (mounted) setState(() => _flashOn = !_flashOn);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Torcia non disponibile')),
        );
      }
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (!_isScanning || _showResult) return;

    final Barcode? barcode = capture.barcodes.firstOrNull;
    final String? rawValue = barcode?.rawValue;
    if (rawValue == null) return;

    final String scannedId = rawValue.trim();
    if (scannedId.isEmpty || scannedId == _lastScannedId) return;

    setState(() {
      _lastScannedId = scannedId;
      _isScanning = false;
      _showResult = true;
    });

    _saveCompetitor(scannedId);
  }

  Future<void> _saveCompetitor(String competitorId) async {
    try {
      final StorageService storage = ref.read(storageServiceProvider);
      await storage.addScannedCompetitor(competitorId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Competitor aggiunto!'), backgroundColor: DesignTokens.success),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isScanning = true;
          _showResult = false;
          _lastScannedId = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Errore: $e'), backgroundColor: DesignTokens.error),
        );
      }
    }
  }

  void _continueScanning() {
    setState(() {
      _isScanning = true;
      _showResult = false;
    });
  }

  void _goToCompetitors() {
    context.go('/competitors');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Scanner'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/main-menu'),
        ),
        actions: <Widget>[
          IconButton(
            icon: Icon(_flashOn ? Icons.flash_on : Icons.flash_off),
            onPressed: _toggleTorch,
          ),
        ],
      ),
      body: Stack(
        children: <Widget>[
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
            errorBuilder: (
              BuildContext context,
              MobileScannerException error,
              Widget? child,
            ) {
              final bool denied = error.errorCode ==
                  MobileScannerErrorCode.permissionDenied;
              return ColoredBox(
                color: DesignTokens.background,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(DesignTokens.spaceL),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          denied ? Icons.no_photography : Icons.videocam_off,
                          size: 56,
                          color: DesignTokens.error,
                        ),
                        const SizedBox(height: DesignTokens.spaceM),
                        Text(
                          denied
                              ? 'Permesso fotocamera negato. Consentilo dalle impostazioni del telefono e riprova.'
                              : 'Fotocamera non disponibile. Riprova.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: DesignTokens.fontFamily,
                            fontSize: 15,
                            color: DesignTokens.textPrimary,
                          ),
                        ),
                        const SizedBox(height: DesignTokens.spaceM),
                        OutlinedButton.icon(
                          onPressed: () async {
                            try {
                              await _scannerController.start();
                            } catch (_) {}
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Riprova'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          
          SafeArea(
            child: Column(
              children: <Widget>[
                const SizedBox(height: DesignTokens.spaceL),
                Expanded(
                  child: Center(
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        border: Border.all(color: DesignTokens.primary, width: 3),
                        borderRadius: BorderRadius.circular(DesignTokens.radiusL),
                      ),
                      child: Stack(
                        children: <Widget>[
                          ...<Alignment>[
                            Alignment.topLeft,
                            Alignment.topRight,
                            Alignment.bottomLeft,
                            Alignment.bottomRight,
                          ].map((Alignment align) => Align(
                            alignment: align,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                border: Border(
                                  left: align.x < 0 ? const BorderSide(color: DesignTokens.primary, width: 4) : BorderSide.none,
                                  right: align.x > 0 ? const BorderSide(color: DesignTokens.primary, width: 4) : BorderSide.none,
                                  top: align.y < 0 ? const BorderSide(color: DesignTokens.primary, width: 4) : BorderSide.none,
                                  bottom: align.y > 0 ? const BorderSide(color: DesignTokens.primary, width: 4) : BorderSide.none,
                                ),
                              ),
                            ),
                          )),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(Icons.qr_code, size: 48, color: DesignTokens.primary.withOpacity(0.5)),
                                const SizedBox(height: 8),
                                const Text(
                                  'Inquadra il QR code',
                                  style: TextStyle(
                                    fontFamily: DesignTokens.fontFamily,
                                    fontSize: 14,
                                    color: DesignTokens.textSecondary,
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
                
                Padding(
                  padding: const EdgeInsets.all(DesignTokens.spaceL),
                  child: Container(
                    padding: const EdgeInsets.all(DesignTokens.spaceM),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                    ),
                    child: Text(
                      _isScanning 
                        ? 'Inquadra il QR code del competitor per aggiungerlo'
                        : 'Competitor aggiunto! Tocca per continuare',
                      style: const TextStyle(
                        fontFamily: DesignTokens.fontFamily,
                        fontSize: 16,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ).animate().fadeIn().slideY(begin: 0.5),
                ),
              ],
            ),
          ),
          
          if (_showResult)
            ColoredBox(
              color: Colors.black.withOpacity(0.8),
              child: Center(
                child: Container(
                  margin: const EdgeInsets.all(DesignTokens.spaceL),
                  padding: const EdgeInsets.all(DesignTokens.spaceXL),
                  decoration: BoxDecoration(
                    color: DesignTokens.surface,
                    borderRadius: BorderRadius.circular(DesignTokens.radiusL),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(Icons.check_circle, size: 64, color: DesignTokens.success)
                          .animate().scale(duration: const Duration(milliseconds: 600), curve: Curves.elasticOut),
                      const SizedBox(height: DesignTokens.spaceL),
                      Text(
                        'Competitor Aggiunto!',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: DesignTokens.success,
                        ),
                      ),
                      const SizedBox(height: DesignTokens.spaceS),
                      Text(
                        'ID: $_lastScannedId',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: DesignTokens.textSecondary,
                        ),
                      ),
                      const SizedBox(height: DesignTokens.spaceXL),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _continueScanning,
                              icon: const Icon(Icons.qr_code_scanner),
                              label: const Text('Scansiona altro'),
                            ),
                          ),
                          const SizedBox(width: DesignTokens.spaceM),
                          Expanded(
                            child: AppButton(
                              label: 'Vedi Lista',
                              icon: Icons.people,
                              onTap: _goToCompetitors,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
