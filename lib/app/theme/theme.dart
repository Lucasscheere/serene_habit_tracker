import "package:material_ui/material_ui.dart";

abstract final class AppColors {
  static const Color primary = Color(0xff3C66DF);
  static const Color onPrimary = Color(0xffffffff);
  static const Color primaryContainer = Color(0xffDCE1FF);
  static const Color onPrimaryContainer = Color(0xff194cc5);

  static const Color secondary = Color(0xff484f57);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xffE5E4E0);
  static const Color onSecondaryContainer = Color(0xff484F57);

  static const Color error = Color(0xffBA1A1A);
  static const Color onError = Color(0xffFFFFFF);
  static const Color errorContainer = Color(0xffffdad6);
  static const Color onErrorContainer = Color(0xffBA1A1A);

  static const Color surface = Color(0xffF4F3F0);
  static const Color surfaceContainerLowest = Color(0xffFFFFFF);
  static const Color surfaceContainerLow = Color(0xffE5E4E0);
  static const Color onSurface = Color(0xff484f57);
  static const Color onSurfaceVariant = Color(0xff5e656d);
  static const Color inverseSurface = Color(0xff30312e);
  static const Color onInverseSurface = Color(0xffF2F1EC);

  static const Color outline = Color(0xff80868D);
  static const Color outlineVariant = Color(0xffC9C8C4);

  static const ColorScheme colorScheme = ColorScheme(
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    secondary: secondary,
    onSecondary: onSecondary,
    secondaryContainer: secondaryContainer,
    onSecondaryContainer: onSecondaryContainer,
    error: error,
    onError: onError,
    surface: surface,
    onSurface: onSurface,
    surfaceContainerLowest: surfaceContainerLowest,
    surfaceContainerLow: surfaceContainerLow,
    outline: outline,
    outlineVariant: outlineVariant,
    inverseSurface: inverseSurface,
    onInverseSurface: onInverseSurface,
    brightness: Brightness.light,
  );
}

@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final Color completed;
  final Color partial;
  final Color empty;
  final Color disabled;
  final Color streakBackground;
  final Color streakForeground;

  const AppSemanticColors({
    required this.completed,
    required this.partial,
    required this.empty,
    required this.disabled,
    required this.streakBackground,
    required this.streakForeground,
  });

  @override
  AppSemanticColors copyWith({
    Color? completed,
    Color? partial,
    Color? empty,
    Color? disabled,
    Color? streakBackground,
    Color? streakForeground,
  }) {
    return AppSemanticColors(
      completed: completed ?? this.completed,
      partial: partial ?? this.partial,
      empty: empty ?? this.empty,
      disabled: disabled ?? this.disabled,
      streakBackground: streakBackground ?? this.streakBackground,
      streakForeground: streakForeground ?? this.streakForeground,
    );
  }

  @override
  AppSemanticColors lerp(covariant AppSemanticColors? other, double t) {
    if (other == null) return this;

    return AppSemanticColors(
      completed: Color.lerp(completed, other.completed, t)!,
      partial: Color.lerp(partial, other.partial, t)!,
      empty: Color.lerp(empty, other.empty, t)!,
      disabled: Color.lerp(disabled, other.disabled, t)!,
      streakBackground: Color.lerp(
        streakBackground,
        other.streakBackground,
        t,
      )!,
      streakForeground: Color.lerp(
        streakForeground,
        other.streakForeground,
        t,
      )!,
    );
  }
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 36;

  static const double screenMargin = 16;
  static const double screenGutter = 16;
}

abstract final class AppRadius {
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 12;

  static const BorderRadius button = BorderRadius.all(Radius.circular(sm));

  static const BorderRadius card = BorderRadius.all(Radius.circular(md));

  static const BorderRadius dialog = BorderRadius.all(Radius.circular(lg));
}

abstract class AppTypography {
  static const String bodyFont = 'PlusJakartaSans';
  static const String headingFont = 'Lora';

  static const TextTheme textTheme = TextTheme(
    headlineMedium: TextStyle(fontFamily: headingFont),
    bodyLarge: TextStyle(
      fontFamily: bodyFont,
      fontSize: 16,
      fontWeight: FontWeight.w400,
    ),
    bodyMedium: TextStyle(
      fontFamily: bodyFont,
      fontSize: 14,
      fontWeight: FontWeight.w400,
    ),
    labelMedium: TextStyle(
      fontFamily: bodyFont,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    ),
  );
}
