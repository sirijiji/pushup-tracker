import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Editorial push-up illustration shown on tall portrait workout screens.
///
/// Decorative and non-interactive: the rep circle below stays the primary
/// target. Kept in its own file so the counter screen does not carry asset
/// paths and frame decoration inline.
class WorkoutArtwork extends StatelessWidget {
  const WorkoutArtwork({super.key});

  static const assetPath = 'assets/images/workout_pushup.webp';
  static const semanticLabel = 'Illustration of an athlete doing a push-up';

  /// Dominant navy in the bundled engraving. Matching it makes the contained
  /// image's side gutters blend into the card at wider widths.
  static const backdropColor = Color(0xFF09101F);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Container(
          key: const Key('workoutArtwork'),
          width: double.infinity,
          height: 120,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: backdropColor,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(
              color: AppColors.textPrimary.withValues(alpha: 0.06),
              width: 1,
            ),
          ),
          child: Image.asset(
            assetPath,
            fit: BoxFit.contain,
            alignment: Alignment.center,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
