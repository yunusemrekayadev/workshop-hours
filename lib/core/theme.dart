import 'package:flutter/material.dart';

/// Workshop-specific colors that Material's [ColorScheme] does not cover.
///
/// Every status is paired with an icon and a text label in the interface, so
/// color is never the only signal.
@immutable
class WorkshopPalette extends ThemeExtension<WorkshopPalette> {
  const WorkshopPalette({
    required this.heroStart,
    required this.heroEnd,
    required this.onHero,
    required this.available,
    required this.availableContainer,
    required this.busy,
    required this.busyContainer,
    required this.laser,
    required this.printer,
    required this.bench,
  });

  static const light = WorkshopPalette(
    heroStart: Color(0xffea580c),
    heroEnd: Color(0xffb45309),
    onHero: Colors.white,
    available: Color(0xff047857),
    availableContainer: Color(0xffd1fae5),
    busy: Color(0xff9f1239),
    busyContainer: Color(0xffffe4e6),
    laser: Color(0xffe11d48),
    printer: Color(0xff7c3aed),
    bench: Color(0xff0284c7),
  );

  static const dark = WorkshopPalette(
    heroStart: Color(0xff9a3412),
    heroEnd: Color(0xff57260b),
    onHero: Color(0xfffff7ed),
    available: Color(0xff34d399),
    availableContainer: Color(0xff064e3b),
    busy: Color(0xfffda4af),
    busyContainer: Color(0xff4c0519),
    laser: Color(0xfffb7185),
    printer: Color(0xffa78bfa),
    bench: Color(0xff38bdf8),
  );

  final Color heroStart;
  final Color heroEnd;
  final Color onHero;
  final Color available;
  final Color availableContainer;
  final Color busy;
  final Color busyContainer;
  final Color laser;
  final Color printer;
  final Color bench;

  LinearGradient get heroGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [heroStart, heroEnd],
  );

  static WorkshopPalette of(BuildContext context) =>
      Theme.of(context).extension<WorkshopPalette>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  @override
  WorkshopPalette copyWith({
    Color? heroStart,
    Color? heroEnd,
    Color? onHero,
    Color? available,
    Color? availableContainer,
    Color? busy,
    Color? busyContainer,
    Color? laser,
    Color? printer,
    Color? bench,
  }) => WorkshopPalette(
    heroStart: heroStart ?? this.heroStart,
    heroEnd: heroEnd ?? this.heroEnd,
    onHero: onHero ?? this.onHero,
    available: available ?? this.available,
    availableContainer: availableContainer ?? this.availableContainer,
    busy: busy ?? this.busy,
    busyContainer: busyContainer ?? this.busyContainer,
    laser: laser ?? this.laser,
    printer: printer ?? this.printer,
    bench: bench ?? this.bench,
  );

  @override
  WorkshopPalette lerp(WorkshopPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return WorkshopPalette(
      heroStart: mix(heroStart, other.heroStart),
      heroEnd: mix(heroEnd, other.heroEnd),
      onHero: mix(onHero, other.onHero),
      available: mix(available, other.available),
      availableContainer: mix(availableContainer, other.availableContainer),
      busy: mix(busy, other.busy),
      busyContainer: mix(busyContainer, other.busyContainer),
      laser: mix(laser, other.laser),
      printer: mix(printer, other.printer),
      bench: mix(bench, other.bench),
    );
  }
}

ThemeData workshopTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final palette = dark ? WorkshopPalette.dark : WorkshopPalette.light;
  final colors =
      ColorScheme.fromSeed(
        seedColor: const Color(0xffea580c),
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ).copyWith(
        primary: dark ? const Color(0xfffdba74) : const Color(0xffc2410c),
        onPrimary: dark ? const Color(0xff431407) : Colors.white,
        primaryContainer: dark
            ? const Color(0xff7c2d12)
            : const Color(0xffffedd5),
        onPrimaryContainer: dark
            ? const Color(0xffffedd5)
            : const Color(0xff7c2d12),
        secondary: dark ? const Color(0xffa8a29e) : const Color(0xff44403c),
        secondaryContainer: dark
            ? const Color(0xff3a3532)
            : const Color(0xffece7e2),
        onSecondaryContainer: dark
            ? const Color(0xfff5f5f4)
            : const Color(0xff292524),
        surface: dark ? const Color(0xff141110) : const Color(0xfffbf8f5),
        onSurface: dark ? const Color(0xfff5f0eb) : const Color(0xff1c1917),
        onSurfaceVariant: dark
            ? const Color(0xffb8aea6)
            : const Color(0xff57534e),
        surfaceContainerLowest: dark ? const Color(0xff0f0c0b) : Colors.white,
        surfaceContainerLow: dark
            ? const Color(0xff1c1816)
            : const Color(0xfff7f2ed),
        surfaceContainer: dark
            ? const Color(0xff221d1a)
            : const Color(0xfff3ede7),
        surfaceContainerHigh: dark
            ? const Color(0xff2a2420)
            : const Color(0xffede6df),
        surfaceContainerHighest: dark
            ? const Color(0xff332c27)
            : const Color(0xffe6ded6),
        outline: dark ? const Color(0xff7a6f67) : const Color(0xff8a7f77),
        outlineVariant: dark
            ? const Color(0xff3d3530)
            : const Color(0xffe3dad2),
      );
  final radius = BorderRadius.circular(16);
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colors,
  );
  final textTheme = base.textTheme.copyWith(
    headlineMedium: base.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
    ),
    headlineSmall: base.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    ),
    titleLarge: base.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
    ),
    titleMedium: base.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
    ),
    labelLarge: base.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    ),
  );
  return base.copyWith(
    textTheme: textTheme,
    scaffoldBackgroundColor: colors.surface,
    extensions: [palette],
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      foregroundColor: colors.onSurface,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: colors.onSurface,
        fontWeight: FontWeight.w800,
        fontSize: 21,
        letterSpacing: -0.5,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      backgroundColor: colors.surfaceContainerLowest,
      selectedColor: colors.primaryContainer,
      side: WidgetStateBorderSide.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.selected)
              ? colors.primary
              : colors.outlineVariant,
          width: states.contains(WidgetState.selected) ? 1.5 : 1,
        ),
      ),
      labelStyle: textTheme.labelLarge?.copyWith(
        color: colors.onSurface,
        fontWeight: FontWeight.w600,
      ),
      secondaryLabelStyle: textTheme.labelLarge?.copyWith(
        color: colors.onPrimaryContainer,
        fontWeight: FontWeight.w700,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: radius),
        side: BorderSide(color: colors.outlineVariant),
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: textTheme.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: colors.onSurfaceVariant),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: colors.primaryContainer,
        selectedForegroundColor: colors.onPrimaryContainer,
        side: BorderSide(color: colors.outlineVariant),
        minimumSize: const Size(0, 46),
        textStyle: textTheme.labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      elevation: 0,
      backgroundColor: colors.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      indicatorColor: colors.primaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => textTheme.labelMedium?.copyWith(
          fontSize: 12.5,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w600,
          color: states.contains(WidgetState.selected)
              ? colors.onSurface
              : colors.onSurfaceVariant,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? colors.onPrimaryContainer
              : colors.onSurfaceVariant,
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titleTextStyle: textTheme.headlineSmall?.copyWith(
        color: colors.onSurface,
        fontSize: 22,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? const Color(0xfff5f0eb) : const Color(0xff292524),
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: dark ? const Color(0xff1c1917) : const Color(0xfffbf8f5),
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.primary,
      linearTrackColor: colors.primaryContainer,
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: radius),
      iconColor: colors.onSurfaceVariant,
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.primary
            : colors.outline,
      ),
    ),
  );
}
