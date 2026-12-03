import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ==========================================================
  // IDENTIDADE SAFRA+
  // ==========================================================

  static const Color primary = Color(0xFF3F7D4F);
  static const Color primaryDark = Color(0xFF285C38);
  static const Color primaryLight = Color(0xFFE4F0E6);

  // ==========================================================
  // TEMA CLARO
  // ==========================================================

  static const Color background = Color(0xFFF6F8F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFF0F4EE);

  static const Color textPrimary = Color(0xFF23301F);
  static const Color textSecondary = Color(0xFF6D7A68);

  static const Color divider = Color(0xFFE1E8DE);
  static const Color disabled = Color(0xFFB6C0B3);

  // ==========================================================
  // TEMA ESCURO
  // ==========================================================

  static const Color darkBackground = Color(0xFF111713);
  static const Color darkSurface = Color(0xFF192019);
  static const Color darkSurfaceSoft = Color(0xFF202920);

  static const Color darkTextPrimary = Color(0xFFF0F5EF);
  static const Color darkTextSecondary = Color(0xFFAAB7A8);

  static const Color darkDivider = Color(0xFF2C372D);
  static const Color darkDisabled = Color(0xFF637064);

  static const Color darkPrimary = Color(0xFF78B987);
  static const Color darkPrimaryLight = Color(0xFF243B2A);

  // ==========================================================
  // CORES SEMÂNTICAS
  // ==========================================================

  static const Color accent = Color(0xFFE8A33D);
  static const Color error = Color(0xFFD6553B);
  static const Color info = Color(0xFF4378B8);
  static const Color success = Color(0xFF3F7D4F);

  static const Color darkAccent = Color(0xFFF0B354);
  static const Color darkError = Color(0xFFE87861);
  static const Color darkInfo = Color(0xFF72A3DD);
  static const Color darkSuccess = Color(0xFF78B987);
}

class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

class AppRadius {
  AppRadius._();

  static const double sm = 14;
  static const double md = 18;
  static const double lg = 22;
  static const double pill = 999;
}

class AppTheme {
  AppTheme._();

  // ==========================================================
  // COMPATIBILIDADE
  // ==========================================================

  /// Mantemos este getter temporariamente para que as telas
  /// existentes que usam AppTheme.tema continuem funcionando.
  static ThemeData get tema {
    return temaClaro;
  }

  // ==========================================================
  // TEMA CLARO
  // ==========================================================

  static ThemeData get temaClaro {
    final esquema =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          primaryContainer: AppColors.primaryLight,
          onPrimaryContainer: AppColors.primaryDark,
          secondary: AppColors.accent,
          onSecondary: Colors.white,
          error: AppColors.error,
          onError: Colors.white,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          surfaceContainerHighest: AppColors.surfaceSoft,
          outline: AppColors.divider,
          outlineVariant: AppColors.divider,
        );

    return _construirTema(
      brightness: Brightness.light,
      colorScheme: esquema,
      background: AppColors.background,
      surface: AppColors.surface,
      surfaceSoft: AppColors.surfaceSoft,
      textoPrincipal: AppColors.textPrimary,
      textoSecundario: AppColors.textSecondary,
      divisor: AppColors.divider,
      primary: AppColors.primary,
      primaryLight: AppColors.primaryLight,
      accent: AppColors.accent,
      error: AppColors.error,
    );
  }

  // ==========================================================
  // TEMA ESCURO
  // ==========================================================

  static ThemeData get temaEscuro {
    final esquema =
        ColorScheme.fromSeed(
          seedColor: AppColors.darkPrimary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.darkBackground,
          primaryContainer: AppColors.darkPrimaryLight,
          onPrimaryContainer: AppColors.darkTextPrimary,
          secondary: AppColors.darkAccent,
          onSecondary: AppColors.darkBackground,
          error: AppColors.darkError,
          onError: AppColors.darkBackground,
          surface: AppColors.darkSurface,
          onSurface: AppColors.darkTextPrimary,
          surfaceContainerHighest: AppColors.darkSurfaceSoft,
          outline: AppColors.darkDivider,
          outlineVariant: AppColors.darkDivider,
        );

    return _construirTema(
      brightness: Brightness.dark,
      colorScheme: esquema,
      background: AppColors.darkBackground,
      surface: AppColors.darkSurface,
      surfaceSoft: AppColors.darkSurfaceSoft,
      textoPrincipal: AppColors.darkTextPrimary,
      textoSecundario: AppColors.darkTextSecondary,
      divisor: AppColors.darkDivider,
      primary: AppColors.darkPrimary,
      primaryLight: AppColors.darkPrimaryLight,
      accent: AppColors.darkAccent,
      error: AppColors.darkError,
    );
  }

  // ==========================================================
  // CONSTRUÇÃO COMPARTILHADA
  // ==========================================================

  static ThemeData _construirTema({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required Color background,
    required Color surface,
    required Color surfaceSoft,
    required Color textoPrincipal,
    required Color textoSecundario,
    required Color divisor,
    required Color primary,
    required Color primaryLight,
    required Color accent,
    required Color error,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
    );

    final textTheme = base.textTheme.copyWith(
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: textoPrincipal,
        height: 1.2,
      ),
      headlineSmall: TextStyle(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        color: textoPrincipal,
        height: 1.25,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: textoPrincipal,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textoPrincipal,
        height: 1.3,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: textoPrincipal,
        height: 1.4,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        color: textoPrincipal,
        height: 1.4,
      ),
      bodySmall: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: textoSecundario,
        height: 1.35,
      ),
      labelLarge: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: textoPrincipal,
      ),
      labelMedium: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: textoSecundario,
      ),
    );

    return base.copyWith(
      textTheme: textTheme,
      dividerColor: divisor,

      // ======================================================
      // APP BAR
      // ======================================================
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textoPrincipal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: AppSpacing.lg,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textoPrincipal,
        ),
      ),

      // ======================================================
      // CARD
      // ======================================================
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: divisor),
        ),
      ),

      // ======================================================
      // INPUTS
      // ======================================================
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: TextStyle(color: textoSecundario),
        hintStyle: TextStyle(color: textoSecundario.withValues(alpha: 0.75)),
        prefixIconColor: textoSecundario,
        suffixIconColor: textoSecundario,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: divisor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: divisor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: error, width: 1.6),
        ),
      ),

      // ======================================================
      // ELEVATED BUTTON
      // ======================================================
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: brightness == Brightness.dark
              ? AppColors.darkBackground
              : Colors.white,
          disabledBackgroundColor: primary.withValues(alpha: 0.45),
          elevation: 0,
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),

      // ======================================================
      // FILLED BUTTON
      // ======================================================
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: brightness == Brightness.dark
              ? AppColors.darkBackground
              : Colors.white,
          minimumSize: const Size(0, 48),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),

      // ======================================================
      // OUTLINED BUTTON
      // ======================================================
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(0, 48),
          side: BorderSide(color: divisor, width: 1.3),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),

      // ======================================================
      // TEXT BUTTON
      // ======================================================
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(0, 44),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),

      // ======================================================
      // ICON BUTTON
      // ======================================================
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(textoPrincipal),
        ),
      ),

      // ======================================================
      // CHIPS
      // ======================================================
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: surface,
        selectedColor: primary,
        labelStyle: TextStyle(
          color: textoSecundario,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: TextStyle(
          color: brightness == Brightness.dark
              ? AppColors.darkBackground
              : Colors.white,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        side: BorderSide(color: divisor),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),

      // ======================================================
      // NAVIGATION BAR
      // ======================================================
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primaryLight,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selecionado = states.contains(WidgetState.selected);

          return TextStyle(
            fontSize: 12,
            fontWeight: selecionado ? FontWeight.w700 : FontWeight.w500,
            color: selecionado ? primary : textoSecundario,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selecionado = states.contains(WidgetState.selected);

          return IconThemeData(
            color: selecionado ? primary : textoSecundario,
            size: 24,
          );
        }),
      ),

      // ======================================================
      // SNACKBAR
      // ======================================================
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.dark
            ? AppColors.darkSurfaceSoft
            : AppColors.textPrimary,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        actionTextColor: accent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),

      // ======================================================
      // CHECKBOX
      // ======================================================
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primary;
          }

          return Colors.transparent;
        }),
      ),

      // ======================================================
      // PROGRESSO
      // ======================================================
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: primaryLight,
      ),

      // ======================================================
      // FLOATING ACTION BUTTON
      // ======================================================
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: brightness == Brightness.dark
            ? AppColors.darkBackground
            : Colors.white,
        elevation: 2,
      ),

      // ======================================================
      // DIVISORES
      // ======================================================
      dividerTheme: DividerThemeData(color: divisor, thickness: 1, space: 1),

      // ======================================================
      // DIÁLOGOS
      // ======================================================
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),

      // ======================================================
      // BOTTOM SHEET
      // ======================================================
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: surface,
        modalBarrierColor: Colors.black.withValues(alpha: 0.45),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }
}
