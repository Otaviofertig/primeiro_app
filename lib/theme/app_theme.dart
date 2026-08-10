import 'package:flutter/material.dart';

/// Identidade visual do catálogo, com as duas variantes usadas pela troca de
/// tema (`setState` na raiz do app): claro para o balcão e escuro para o
/// chão de fábrica.
class AppTheme {
  AppTheme._();

  /// Azul industrial que serve de semente para todo o esquema de cores.
  static const Color semente = Color(0xFF0C6FB3);

  /// Âmbar de sinalização, usado em destaques e alertas de estoque.
  static const Color ambar = Color(0xFFE08700);

  static ThemeData get claro => _construir(Brightness.light);

  static ThemeData get escuro => _construir(Brightness.dark);

  static ThemeData _construir(Brightness brilho) {
    final esquema = ColorScheme.fromSeed(
      seedColor: semente,
      brightness: brilho,
      secondary: ambar,
    );

    final escuro = brilho == Brightness.dark;

    return ThemeData(
      colorScheme: esquema,
      scaffoldBackgroundColor:
          escuro ? const Color(0xFF0F1720) : const Color(0xFFF3F5F9),
      appBarTheme: AppBarTheme(
        backgroundColor: escuro ? const Color(0xFF15212D) : semente,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      dividerTheme: DividerThemeData(
        color: esquema.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          // Sem isto o Material 3 deixa a ação principal quase branca.
          backgroundColor: esquema.primary,
          foregroundColor: esquema.onPrimary,
          disabledBackgroundColor: esquema.onSurface.withValues(alpha: 0.12),
          disabledForegroundColor: esquema.onSurface.withValues(alpha: 0.38),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  /// Escolhe texto claro ou escuro conforme o fundo sólido informado.
  ///
  /// Necessário porque as cores de destaque mudam de tom entre os dois temas:
  /// o azul do tema escuro é claro e pede texto escuro por cima.
  static Color contraste(Color fundo) {
    return ThemeData.estimateBrightnessForColor(fundo) == Brightness.dark
        ? Colors.white
        : const Color(0xFF10181F);
  }

  /// Cor de fundo dos cartões e blocos de conteúdo.
  static Color superficie(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return esquema.brightness == Brightness.dark
        ? const Color(0xFF18242F)
        : Colors.white;
  }

  /// Gradiente aplicado aos cabeçalhos das duas telas.
  static LinearGradient cabecalho(Color base) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.lerp(base, Colors.black, 0.28)!,
        base,
        Color.lerp(base, Colors.white, 0.18)!,
      ],
    );
  }

  /// Sombra suave e uniforme para os contêineres elevados.
  static List<BoxShadow> sombra(BuildContext context) {
    final escuro = Theme.of(context).colorScheme.brightness == Brightness.dark;
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: escuro ? 0.35 : 0.07),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ];
  }
}
