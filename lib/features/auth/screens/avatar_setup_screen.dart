import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tesi_fitness/core/services/cloudinary_service.dart';
import 'package:tesi_fitness/core/services/firestore_service.dart';
import 'package:tesi_fitness/core/services/storage_service.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/models/app_models.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../../../shared/utils/motion.dart';
import '../../../../shared/widgets/figurina_card.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../../../../shared/widgets/paper_input.dart';
import '../../../../shared/widgets/sticker_button.dart';

/// /avatar-setup — "Stampa la tua prima figurina".
/// Live FigurinaCard preview updating nickname as typed; photo medallion inside card.
/// PaperInput for nickname; primary StickerButton "Entra nell'album", secondary "Scegli una foto".
/// Keyboard-aware scroll; photo optional.
class AvatarSetupScreen extends ConsumerStatefulWidget {
  const AvatarSetupScreen({super.key});

  @override
  ConsumerState<AvatarSetupScreen> createState() => _AvatarSetupScreenState();
}

class _AvatarSetupScreenState extends ConsumerState<AvatarSetupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  File? _selectedImage;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() => setState(() {}));
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _selectedImage = File(picked.path));
    }
  }

  Future<void> _removeImage() async {
    setState(() => _selectedImage = null);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final AuthService authService = ref.read(authServiceProvider);
      final StorageService storage = ref.read(storageServiceProvider);
      final FirestoreService firestore = ref.read(firestoreServiceProvider);
      final CloudinaryService cloudinary = ref.read(cloudinaryServiceProvider);

      String? imageUrl;
      if (_selectedImage != null) {
        imageUrl = await cloudinary.uploadImage(_selectedImage!);
      }

      final String userId = authService.currentUserId ?? '';
      final UserProfile profile = UserProfile(
        userId: userId,
        playerName: _nameController.text.trim(),
        profileImageUrl: imageUrl ?? '',
        nicknameSet: true,
      );

      await storage.saveProfile(profile);
      await firestore.updateProfile(profile);

      if (mounted) context.go('/main-menu');
    } catch (e) {
      setState(() => _error = 'Errore durante il salvataggio: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = colors?.ink ?? DesignTokens.ink;
    final inkSoft = colors?.inkSoft ?? DesignTokens.inkSoft;
    final azzurro = colors?.azzurro ?? DesignTokens.azzurro;
    final ocra = colors?.ocra ?? DesignTokens.ocra;
    final cardColor = isDark ? colors?.notteSurface ?? DesignTokens.notteSurface : colors?.card ?? DesignTokens.card;

    final String name = _nameController.text.trim();
    final String displayName = name.isEmpty ? 'Campione' : name;

    return LoadingOverlay(
      isLoading: _isLoading,
      message: 'Salvataggio profilo...',
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  DesignTokens.spaceXL,
                  DesignTokens.spaceL,
                  DesignTokens.spaceXL,
                  DesignTokens.spaceSection + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: DesignTokens.spaceXL),

                        // Header
                        Text(
                          'Stampa la tua prima figurina',
                          style: textTheme.headlineMedium?.copyWith(
                            color: ink,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: DesignTokens.spaceS),
                        Text(
                          'Scegli un nickname e una foto (opzionale)',
                          style: textTheme.bodyMedium?.copyWith(
                            color: inkSoft,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: DesignTokens.spaceXL),

                        // Live FigurinaCard preview (compact variant with photo medallion)
                        Center(
                          child: FigurinaCard.compact(
                            name: displayName,
                            score: 0,
                            tier: BodyTier.lean,
                            photoUrl: _selectedImage?.path,
                            onTap: null,
                          ),
                        ),

                        const SizedBox(height: DesignTokens.spaceXL),

                        // Nickname input (PaperInput)
                        Form(
                          key: _formKey,
                          child: PaperInput(
                            controller: _nameController,
                            label: 'Nickname',
                            hint: 'Inserisci il tuo nickname',
                            helperText: '2–20 caratteri. Sarà visibile sull\'album.',
                            prefixIcon: const Icon(Icons.person_outline),
                            textCapitalization: TextCapitalization.words,
                            maxLength: 20,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Nickname obbligatorio';
                              }
                              if (v.trim().length < 2) return 'Minimo 2 caratteri';
                              if (v.trim().length > 20) return 'Massimo 20 caratteri';
                              return null;
                            },
                          ),
                        ),

                        const SizedBox(height: DesignTokens.spaceL),

                        // Photo picker row
                        Row(
                          children: [
                            Expanded(
                              child: StickerButton(
                                label: _selectedImage == null
                                    ? 'Scegli una foto'
                                    : 'Cambia foto',
                                variant: StickerButtonVariant.outlined,
                                leadingIcon: Icons.photo_library_outlined,
                                onPressed: _pickImage,
                                fullWidth: true,
                              ),
                            ),
                            if (_selectedImage != null) ...[
                              const SizedBox(width: DesignTokens.spaceS),
                              StickerIconButton(
                                icon: Icons.delete_outline,
                                variant: StickerButtonVariant.danger,
                                tooltip: 'Rimuovi foto',
                                semanticsLabel: 'Rimuovi foto selezionata',
                                onPressed: _removeImage,
                              ),
                            ],
                          ],
                        ),

                        const SizedBox(height: DesignTokens.spaceM),

                        // Helper text
                        Text(
                          'La foto è opzionale. Se non ne scegli una, la figurina userà l\'avatar di default per il tier "Magro".',
                          style: textTheme.bodySmall?.copyWith(
                            color: inkSoft,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: DesignTokens.spaceM),

                        // Error display
                        if (_error != null)
                          Container(
                            padding: const EdgeInsets.all(DesignTokens.spaceM),
                            decoration: BoxDecoration(
                              color: (isDark ? colors?.rossoLight : DesignTokens.rossoDeep)!.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                              border: Border.all(
                                color: (isDark ? colors?.rossoLight : DesignTokens.rossoDeep)!.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              _error!,
                              style: TextStyle(
                                fontFamily: DesignTokens.fontBody,
                                color: isDark ? colors?.rossoLight : DesignTokens.rossoDeep,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ).animate().shake(),

                        const Spacer(),

                        // Primary action
                        StickerButton(
                          label: 'Entra nell\'album',
                          variant: StickerButtonVariant.primary,
                          trailingIcon: Icons.arrow_forward,
                          onPressed: _submit,
                          isLoading: _isLoading,
                          fullWidth: true,
                        ),

                        const SizedBox(height: DesignTokens.spaceM),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}