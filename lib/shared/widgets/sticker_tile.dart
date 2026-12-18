import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';

/// Navigation sticker tile for the bento menu.
/// Each has its own ink field, die-cut illustration, Anton uppercase title,
/// one-line Archivo description, optional state chip.
/// No nested cards. 48dp+ target, pressed 1dp shift.
class StickerTile extends StatefulWidget {
  final String title;
  final String? description;
  final Widget? illustration; // die-cut sticker asset or icon
  final StickerTileInk ink;
  final VoidCallback? onTap;
  final Widget? trailingChip; // e.g. StampBadge for cooldown/state
  final bool enabled;

  const StickerTile({
    super.key,
    required this.title,
    this.description,
    this.illustration,
    required this.ink,
    this.onTap,
    this.trailingChip,
    this.enabled = true,
  });

  @override
  State<StickerTile> createState() => _StickerTileState();
}

class _StickerTileState extends State<StickerTile> with SingleTickerProviderStateMixin {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabled = widget.enabled && widget.onTap != null;

    late Color bg;
    late Color fg;
    late Color borderColor;
    late Color descriptionColor;

    switch (widget.ink) {
      case StickerTileInk.azzurro:
        bg = isDark ? colors!.azzurroLight.withOpacity(0.18) : colors!.azzurro.withOpacity(0.12);
        fg = isDark ? colors.azzurroLight : colors.azzurro;
        borderColor = isDark ? colors.azzurroLight : colors.azzurro;
        descriptionColor = isDark ? colors.notteTextSoft : colors.inkSoft;
      case StickerTileInk.rosso:
        bg = isDark ? colors!.rossoLight.withOpacity(0.18) : colors!.rosso.withOpacity(0.12);
        fg = isDark ? colors.rossoLight : colors.rosso;
        borderColor = isDark ? colors.rossoLight : colors.rosso;
        descriptionColor = isDark ? colors.notteTextSoft : colors.inkSoft;
      case StickerTileInk.ocra:
        bg = isDark ? colors!.ocraLight.withOpacity(0.18) : colors!.ocra.withOpacity(0.12);
        fg = isDark ? colors.ocraLight : colors.ocra;
        borderColor = isDark ? colors.ocraLight : colors.ink;
        descriptionColor = isDark ? colors.notteTextSoft : colors.inkSoft;
      case StickerTileInk.verde:
        bg = isDark ? colors!.verdeLight.withOpacity(0.18) : colors!.verde.withOpacity(0.12);
        fg = isDark ? colors.verdeLight : colors.verde;
        borderColor = isDark ? colors.verdeLight : colors.verde;
        descriptionColor = isDark ? colors.notteTextSoft : colors.inkSoft;
      case StickerTileInk.cartoncino:
        bg = isDark ? colors!.notteSurface : colors!.card;
        fg = isDark ? colors.notteText : colors.ink;
        borderColor = isDark ? colors.notteOutline : colors.ink;
        descriptionColor = isDark ? colors.notteTextSoft : colors.inkSoft;
    }

    final double opacity = enabled ? 1.0 : 0.5;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.title,
      child: AnimatedContainer(
        duration: DesignTokens.animPress,
        curve: DesignTokens.easeEnter,
        transform: _pressed ? (Matrix4.identity()..translate(0, 1)) : Matrix4.identity(),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? widget.onTap : null,
            borderRadius: BorderRadius.circular(DesignTokens.radiusM),
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: Container(
              padding: const EdgeInsets.all(DesignTokens.spaceL),
              decoration: BoxDecoration(
                color: bg.withOpacity(opacity),
                borderRadius: BorderRadius.circular(DesignTokens.radiusM),
                border: Border.all(color: borderColor.withOpacity(opacity), width: 2),
                boxShadow: enabled ? [
                  BoxShadow(
                    color: (isDark ? Colors.black : colors!.paperDeep).withOpacity(0.6),
                    offset: const Offset(0, 1),
                    blurRadius: 0,
                  ),
                  BoxShadow(
                    color: (isDark ? Colors.black : colors.ink).withOpacity(0.16),
                    offset: const Offset(0, 3),
                    blurRadius: 8,
                  ),
                ] : null,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Illustration (die-cut sticker)
                  if (widget.illustration != null)
                    Padding(
                      padding: const EdgeInsets.only(right: DesignTokens.spaceM),
                      child: SizedBox(
                        width: 72,
                        height: 72,
                        child: Center(child: widget.illustration),
                      ),
                    ),
                  // Title + description
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.title,
                          style: TextStyle(
                            fontFamily: DesignTokens.fontDisplay,
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                            height: 1.1,
                            letterSpacing: 0.18,
                            color: fg.withOpacity(opacity),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (widget.description != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            widget.description!,
                            style: TextStyle(
                              fontFamily: DesignTokens.fontBody,
                              fontSize: DesignTokens.fontSizeBodyM,
                              fontWeight: FontWeight.w500,
                              height: 1.45,
                              color: descriptionColor.withOpacity(opacity),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Trailing chip (state)
                  if (widget.trailingChip != null)
                    Padding(
                      padding: const EdgeInsets.only(left: DesignTokens.spaceS),
                      child: widget.trailingChip!,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum StickerTileInk {
  azzurro,
  rosso,
  ocra,
  verde,
  cartoncino,
}

/// Wide variant for Quest (full-width, azzurro field).
class WideStickerTile extends StatelessWidget {
  final String title;
  final String? description;
  final Widget? illustration;
  final VoidCallback? onTap;
  final Widget? trailingChip;
  final bool enabled;

  const WideStickerTile({
    super.key,
    required this.title,
    this.description,
    this.illustration,
    this.onTap,
    this.trailingChip,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) => StickerTile(
        title: title,
        description: description,
        illustration: illustration,
        ink: StickerTileInk.azzurro,
        onTap: onTap,
        trailingChip: trailingChip,
        enabled: enabled,
      );
}