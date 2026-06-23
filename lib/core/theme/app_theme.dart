import 'package:flutter/material.dart';
import '../utils/expedition_calculator.dart';

class AppTheme {
  static const _gold = Color(0xFFD4A017);
  static const _darkBg = Color(0xFF12100E);
  static const _cardBg = Color(0xFF2B2118);
  static const _parchment = Color(0xFFE8D8B8);
  static const _darkRed = Color(0xFF7A1E1E);
  static const _moss = Color(0xFF3E5F3A);

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _darkBg,
      primaryColor: _gold,
      cardColor: _cardBg,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      colorScheme: const ColorScheme.dark(
        primary: _gold,
        onPrimary: _darkBg,
        secondary: _parchment,
        onSecondary: _darkBg,
        surface: _cardBg,
        onSurface: _parchment,
        error: _darkRed,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _cardBg,
        foregroundColor: _gold,
        titleTextStyle: TextStyle(
          color: _gold,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
        iconTheme: IconThemeData(color: _gold),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: _cardBg,
      ),
      cardTheme: CardThemeData(
        color: _cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          side: BorderSide(color: Color(0xFF4A3828), width: 1),
        ),
        elevation: 4,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _gold,
          foregroundColor: _darkBg,
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _gold,
          side: const BorderSide(color: _gold),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E1A16),
        labelStyle: const TextStyle(color: _parchment),
        hintStyle: TextStyle(color: _parchment.withValues(alpha: 0.4)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF4A3828)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF4A3828)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _gold, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _darkRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _darkRed, width: 2),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        textColor: _parchment,
        iconColor: _gold,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: _cardBg,
        labelStyle: const TextStyle(color: _parchment),
        side: const BorderSide(color: Color(0xFF4A3828)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerColor: const Color(0xFF4A3828),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(color: _gold, fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(color: _gold, fontWeight: FontWeight.bold),
        headlineSmall: TextStyle(color: _gold, fontWeight: FontWeight.w600),
        titleLarge: TextStyle(color: _parchment, fontWeight: FontWeight.bold),
        titleMedium: TextStyle(color: _parchment),
        titleSmall: TextStyle(color: _parchment),
        bodyLarge: TextStyle(color: _parchment),
        bodyMedium: TextStyle(color: _parchment),
        bodySmall: TextStyle(color: Color(0xFFB0A090)),
        labelLarge: TextStyle(color: _gold, fontWeight: FontWeight.bold),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: _gold,
        foregroundColor: _darkBg,
      ),
      iconTheme: const IconThemeData(color: _gold),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return _gold;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(_darkBg),
        side: const BorderSide(color: _gold),
      ),
    );
  }

  // Ícone de cada classe de aventureiro
  static IconData classIcon(String adventurerClass) {
    switch (adventurerClass) {
      case 'Guerreiro':
        return Icons.shield;
      case 'Mago':
        return Icons.auto_fix_high;
      case 'Arqueiro':
        return Icons.arrow_upward;
      case 'Curandeiro':
        return Icons.healing;
      case 'Ladino':
        return Icons.visibility_off;
      case 'Paladino':
        return Icons.star;
      default:
        return Icons.person;
    }
  }

  // Ícone do monstro conforme a faixa de perigo (Challenge Rating).
  static IconData monsterIcon(double challengeRating) {
    switch (ExpeditionCalculator.monsterDifficultyTier(challengeRating)) {
      case 'Inofensivo':
        return Icons.bug_report;
      case 'Comum':
        return Icons.pets;
      case 'Perigoso':
        return Icons.local_fire_department;
      case 'Mortal':
        return Icons.dangerous;
      default: // Desconhecido
        return Icons.help_outline;
    }
  }

  // Cor do monstro conforme a faixa de perigo (Challenge Rating).
  static Color monsterDifficultyColor(double challengeRating) {
    switch (ExpeditionCalculator.monsterDifficultyTier(challengeRating)) {
      case 'Inofensivo':
        return _moss;
      case 'Comum':
        return const Color(0xFF8B6A1E);
      case 'Perigoso':
        return const Color(0xFF8B3A1E);
      case 'Mortal':
        return _darkRed;
      default: // Desconhecido
        return const Color(0xFF8A7E6E);
    }
  }

  // Cor do chip de dificuldade
  static Color difficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Fácil':
        return _moss;
      case 'Média':
        return const Color(0xFF6B5A1E);
      case 'Difícil':
        return const Color(0xFF8B3A1E);
      case 'Lendária':
        return const Color(0xFF6B1E6B);
      default:
        return _cardBg;
    }
  }

  // Cor do chip de risco
  static Color riskColor(String risk) {
    switch (risk) {
      case 'Baixo':
        return _moss;
      case 'Médio':
        return const Color(0xFF8B6A1E);
      case 'Alto':
        return const Color(0xFF8B3A1E);
      case 'Extremo':
        return _darkRed;
      default:
        return _cardBg;
    }
  }

  // Cor do chip de status
  static Color statusColor(String status) {
    switch (status) {
      case 'Pendente':
        return const Color(0xFF4A3828);
      case 'Em andamento':
        return const Color(0xFF1E4A6B);
      case 'Concluída':
        return _moss;
      case 'Falhou':
        return _darkRed;
      default:
        return _cardBg;
    }
  }
}
