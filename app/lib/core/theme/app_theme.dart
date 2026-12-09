import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/theme/app_colors.dart';

/// Colours the [ColorScheme] has no slot for: countdown tones, kinds and the brand gradient.
/// Read with `AppTones.of(context)`.
@immutable
class AppTones extends ThemeExtension<AppTones> {
  const new({
    required this.overdue,
    required this.overdueSoft,
    required this.soon,
    required this.soonSoft,
    required this.upcoming,
    required this.upcomingSoft,
    required this.later,
    required this.laterSoft,
    required this.document,
    required this.documentSoft,
    required this.subscription,
    required this.subscriptionSoft,
    required this.heroGradient,
  });

  /// Past its date.
  final Color overdue;
  final Color overdueSoft;

  /// Within the next week.
  final Color soon;
  final Color soonSoft;

  /// Within the month.
  final Color upcoming;
  final Color upcomingSoft;

  /// Further away.
  final Color later;
  final Color laterSoft;

  final Color document;
  final Color documentSoft;
  final Color subscription;
  final Color subscriptionSoft;

  /// Summary cards at the top of Home and Subscriptions.
  final Gradient heroGradient;

  static const light = AppTones(
    overdue: AppColors.danger,
    overdueSoft: AppColors.dangerSoft,
    soon: AppColors.warning,
    soonSoft: AppColors.warningSoft,
    upcoming: AppColors.tealDeep,
    upcomingSoft: AppColors.tealSoft,
    later: AppColors.inkMuted,
    laterSoft: AppColors.neutralSoft,
    document: AppColors.document,
    documentSoft: AppColors.documentSoft,
    subscription: AppColors.tealDeep,
    subscriptionSoft: AppColors.tealSoft,
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.tealDeep, AppColors.teal, Color(0xFF2FB49A)],
    ),
  );

  static AppTones of(BuildContext context) => Theme.of(context).extension<AppTones>() ?? light;

  @override
  AppTones copyWith() => this;

  @override
  AppTones lerp(AppTones? other, double t) => t < 0.5 ? this : (other ?? this);
}

/// The app's theme. Light only for now; dark mode comes in a later update.
abstract final class AppTheme {
  static final ColorScheme _scheme = ColorScheme.fromSeed(seedColor: AppColors.teal).copyWith(
    primary: AppColors.teal,
    onPrimary: Colors.white,
    primaryContainer: AppColors.tealSoft,
    onPrimaryContainer: AppColors.tealDeep,
    secondary: AppColors.mint,
    onSecondary: AppColors.ink,
    secondaryContainer: AppColors.tealSoft,
    onSecondaryContainer: AppColors.tealDeep,
    error: AppColors.danger,
    errorContainer: AppColors.dangerSoft,
    onErrorContainer: const Color(0xFF8A1F23),
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.inkMuted,
    surfaceContainerLowest: AppColors.surface,
    surfaceContainerLow: AppColors.background,
    surfaceContainer: AppColors.surfaceMuted,
    surfaceContainerHigh: AppColors.surfaceMuted,
    surfaceContainerHighest: AppColors.surfaceMuted,
    outline: AppColors.outlineStrong,
    outlineVariant: AppColors.outline,
  );

  static ThemeData get light {
    final scheme = _scheme;
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final text = base.textTheme
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink)
        .copyWith(
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: AppColors.ink,
          ),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: AppColors.ink,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        );
    final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md));
    const buttonSize = Size(64, 52);

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: AppColors.background,
      extensions: const [AppTones.light],
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(fontSize: 22),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.outline),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: AppColors.inkMuted,
        titleTextStyle: text.titleMedium?.copyWith(fontSize: 16),
        subtitleTextStyle: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.outline, space: 1, thickness: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: rounded,
          textStyle: text.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: rounded,
          side: const BorderSide(color: AppColors.outlineStrong),
          foregroundColor: AppColors.ink,
          textStyle: text.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: rounded,
          textStyle: text.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        elevation: 2,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.teal, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.tealSoft,
        checkmarkColor: AppColors.tealDeep,
        side: const BorderSide(color: AppColors.outline),
        labelStyle: text.labelLarge?.copyWith(color: AppColors.ink),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: AppColors.tealDeep),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.xs),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: AppColors.surface,
          selectedBackgroundColor: AppColors.tealSoft,
          selectedForegroundColor: AppColors.tealDeep,
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.outline),
          minimumSize: const Size(48, 48),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.tealSoft,
        elevation: 0,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? AppColors.tealDeep : AppColors.inkMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelMedium?.copyWith(
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? AppColors.tealDeep : AppColors.inkMuted,
          ),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppColors.outlineStrong,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        shape: rounded,
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? null : AppColors.outlineStrong,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.teal),
    );
  }
}
