import 'package:flutter/material.dart';
import 'package:warisan_kating/shared/models/item_model.dart';
import 'package:warisan_kating/shared/widgets/app_image.dart';
import 'package:warisan_kating/shared/widgets/sketchbook_widgets.dart';

/// A product card shaped like a taped-in polaroid on a sketchbook page.
class ItemCard extends StatelessWidget {
  final Item item;
  final VoidCallback? onTap;
  final bool isBookmarked;
  final VoidCallback? onBookmarkTap;

  const ItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.isBookmarked = false,
    this.onBookmarkTap,
  });

  String get _priceLabel {
    if (item.price <= 0) {
      return item.listingType == 'Jual' ? 'Barter / Gratis' : item.listingType;
    }
    return 'Rp ${item.price.toStringAsFixed(0)}';
  }

  String get _timeLabel {
    final diff = DateTime.now().difference(item.timestamp);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mnt lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hr lalu';
    return '${item.timestamp.day}/${item.timestamp.month}/${item.timestamp.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final seed = item.id.hashCode & 0xFFFF;
    final tilt = ((seed % 9) - 4) * 0.0045; // about +-1 degree
    final tape = SketchPalette.tapes[seed % SketchPalette.tapes.length];

    return GestureDetector(
      onTap: onTap,
      child: SketchBox(
        color: SketchPalette.paperLight,
        radius: 8,
        strokeWidth: 1.6,
        seed: seed,
        rotation: tilt,
        tape: tape,
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Photo "pasted" on the page.
                  SketchBox(
                    color: SketchPalette.paperShade,
                    radius: 5,
                    strokeWidth: 1.2,
                    seed: seed + 3,
                    shadow: false,
                    padding: const EdgeInsets.all(3),
                    child: ClipPath(
                      clipper: const _RoughClipper(),
                      child: AppImage(
                        url: item.imageUrl,
                        placeholder: const _ImagePlaceholder(),
                      ),
                    ),
                  ),
                  if (item.category.isNotEmpty)
                    Positioned(
                      left: 2,
                      top: 6,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 108),
                        child: SketchBox(
                          color: SketchPalette.stickyYellow,
                          radius: 4,
                          strokeWidth: 1.1,
                          shadow: true,
                          hatch: false,
                          rotation: -0.05,
                          seed: seed + 9,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          child: Text(
                            item.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: SketchPalette.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (onBookmarkTap != null)
                    Positioned(
                      right: 2,
                      top: 4,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onBookmarkTap,
                        child: SketchBox(
                          color: SketchPalette.paperLight,
                          radius: 20,
                          strokeWidth: 1.3,
                          shadow: true,
                          hatch: false,
                          seed: seed + 5,
                          padding: const EdgeInsets.all(5),
                          child: Icon(
                            isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 18,
                            color: isBookmarked
                                ? SketchPalette.terracotta
                                : SketchPalette.ink,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 8, 2, 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    _priceLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: SketchPalette.sage,
                    ),
                  ),
                  const SizedBox(height: 1),
                  const SketchDivider(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.condition,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
                        ),
                      ),
                      Text(
                        _timeLabel,
                        style: theme.textTheme.labelSmall?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Clips the photo to a slightly irregular, hand-cut shape.
class _RoughClipper extends CustomClipper<Path> {
  const _RoughClipper();

  @override
  Path getClip(Size size) =>
      Rough.blob(Offset.zero & size, seed: 17, radius: 3, jitter: 0.8);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.image_outlined,
        size: 42,
        color: SketchPalette.inkSoft.withValues(alpha: 0.6),
      ),
    );
  }
}
