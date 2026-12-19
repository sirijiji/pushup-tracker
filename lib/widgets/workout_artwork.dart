import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Quiet push-up band shown on tall portrait workout screens.
///
/// Decorative and non-interactive: the rep circle below stays the primary
/// target. The artwork is frameless, kept to 96px, and slightly muted so the
/// count remains the brightest element on the screen.
class WorkoutArtwork extends StatelessWidget {
  const WorkoutArtwork({super.key});

  static const assetPath = 'assets/images/workout_pushup.webp';
  static const semanticLabel = 'Illustration of an athlete doing a push-up';

  /// Dominant navy in the bundled engraving. Matching it makes the contained
  /// image's side gutters blend into the band at wider widths.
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
          height: 96,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: backdropColor,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          child: Opacity(
            opacity: 0.86,
            child: Image.asset(
              assetPath,
              fit: BoxFit.contain,
              alignment: Alignment.center,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}
