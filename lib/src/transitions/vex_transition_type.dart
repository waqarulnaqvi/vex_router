
/// Built-in page transition styles.
enum VexTransitionType {
  /// Material default (platform-adaptive).
  material,

  /// Cupertino iOS-style slide from right.
  cupertino,

  /// Fade in/out.
  fade,

  /// Scale from center.
  scale,

  /// Slide from bottom (modal-style).
  slideUp,

  /// Slide from left.
  slideLeft,

  /// Slide from right.
  slideRight,

  /// Rotate + fade.
  rotation,

  /// Size + fade.
  size,

  /// No animation.
  none,

  /// Fully custom — supply VexRoute.transitionBuilder.
  custom,
}
