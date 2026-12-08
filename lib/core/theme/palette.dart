import 'package:flutter/painting.dart';

/// Raw brand colours. This is the ONLY file allowed to contain colour
/// literals; widgets read colours from `ColorScheme` or [AppColors].
///
/// Brief palette: #0891B2 (primary), #E6F6FA (surface tint), #0F2530 (ink),
/// #E5484D (error). The other values are tints/shades derived from them so
/// both themes keep readable contrast.
abstract final class Palette {
  // Brand (from the brief).
  static const Color primary = Color(0xFF0891B2);
  static const Color tint = Color(0xFFE6F6FA);
  static const Color ink = Color(0xFF0F2530);
  static const Color error = Color(0xFFE5484D);

  // Light theme support colours.
  static const Color white = Color(0xFFFFFFFF);
  // One step darker than the brand cyan: white text on it is 5.4:1 (the
  // brand #0891B2 gives 3.7:1, below WCAG AA for normal text).
  static const Color primaryDeep = Color(0xFF0E7490);
  static const Color inkMuted = Color(0xFF5B6B76);
  static const Color inkFaded = Color(0xFF6B7780); // 4.6:1 on white
  static const Color outline = Color(0xFFDDE3EC);
  static const Color skeletonBase = Color(0xFFE1E5EE);
  static const Color skeletonHighlight = Color(0xFFF2F4F8);
  static const Color errorTint = Color(0xFFFBE7E5);
  static const Color snackbarAction = Color(0xFFF6AD55);

  // Dark theme support colours.
  static const Color darkSurface = Color(0xFF0B1B22);
  static const Color darkSurfaceHigh = Color(0xFF13272F);
  static const Color darkPrimary = Color(0xFF38BDD8);
  static const Color darkOnPrimary = Color(0xFF032A33);
  static const Color darkTint = Color(0xFF123A45);
  static const Color darkText = Color(0xFFE6F1F4);
  static const Color darkTextMuted = Color(0xFF9DB0B8);
  static const Color darkTextFaded = Color(0xFF8095A0); // 5.6:1 on surface
  static const Color darkOutline = Color(0xFF24404A);
  static const Color darkSkeletonBase = Color(0xFF1A3039);
  static const Color darkSkeletonHighlight = Color(0xFF26414B);
  static const Color darkError = Color(0xFFFF7A7E);
  static const Color darkErrorTint = Color(0xFF3A1E22);
}
