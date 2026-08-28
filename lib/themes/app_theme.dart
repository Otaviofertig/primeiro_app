import 'package:flutter/material.dart';

import 'package:primeiro_app/models/ocorrencia_model.dart';
import 'package:primeiro_app/models/sensor_model.dart';

/// Design system do aplicativo — ponto único de verdade do visual.
///
/// Nenhuma tela e nenhum widget declara cor ou arredondamento literal: o
/// `MaterialApp` recebe [claro] / [escuro] e todo componente lê o que precisa
/// de `Theme.of(context)`. Os poucos valores que o `ThemeData` não cobre
/// (raios usados fora de um tema de componente, escala de espaçamento e as
/// cores semânticas de gravidade) são constantes públicas desta classe ou da
/// extensão [CoresSemanticas].
class AppTheme {
  AppTheme._();

  /// Azul industrial que semeia todo o `ColorScheme`.
  static const Color _semente = Color(0xFF0C6FB3);

  // --- Raios ---------------------------------------------------------------
  static const double raioCartao = 16;
  static const double raioCampo = 12;
  static const double raioSelo = 999;

  // --- Escala de espaçamento ----------------------------------------------
  static const double espacoXs = 4;
  static const double espacoSm = 8;
  static const double espacoMd = 12;
  static const double espacoLg = 16;
  static const double espacoXl = 24;
  static const double espacoXxl = 32;

  /// Largura máxima do conteúdo, para o layout não esticar em tela larga.
  static const double larguraMaximaConteudo = 720;

  static ThemeData get claro => _construir(Brightness.light);

  static ThemeData get escuro => _construir(Brightness.dark);

  static ThemeData _construir(Brightness brilho) {
    final esquema = ColorScheme.fromSeed(
      seedColor: _semente,
      brightness: brilho,
    );
    final noEscuro = brilho == Brightness.dark;

    return ThemeData(
      colorScheme: esquema,
      scaffoldBackgroundColor: noEscuro
          ? const Color(0xFF0F1720)
          : const Color(0xFFF2F5F9),

      appBarTheme: AppBarTheme(
        backgroundColor: esquema.primary,
        foregroundColor: esquema.onPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: esquema.onPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: esquema.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(raioCartao),
          side: BorderSide(color: esquema.outlineVariant),
        ),
      ),

      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: espacoLg,
          vertical: espacoSm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(raioCartao),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: esquema.surfaceContainerHighest.withValues(alpha: 0.45),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(raioCampo),
          borderSide: BorderSide(color: esquema.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(raioCampo),
          borderSide: BorderSide(color: esquema.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(raioCampo),
          borderSide: BorderSide(color: esquema.primary, width: 2),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(raioCampo),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: esquema.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(raioCampo),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(raioSelo),
        ),
        side: BorderSide(color: esquema.outlineVariant),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(raioCampo),
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: esquema.primary,
      ),

      dividerTheme: DividerThemeData(
        color: esquema.outlineVariant,
        thickness: 1,
      ),

      // Cores que carregam significado de negócio, não apenas hierarquia
      // visual. Ficam no tema para que nenhuma tela precise inventá-las.
      extensions: <ThemeExtension<dynamic>>[CoresSemanticas.para(brilho)],
    );
  }
}

/// Cores com significado de negócio: as três faixas de gravidade e o verde de
/// "operando normalmente".
///
/// É uma `ThemeExtension`, então acompanha a troca de tema claro/escuro e é
/// interpolada nas transições como qualquer cor nativa do `ThemeData`.
@immutable
class CoresSemanticas extends ThemeExtension<CoresSemanticas> {
  const CoresSemanticas({
    required this.critico,
    required this.alerta,
    required this.info,
    required this.ok,
  });

  factory CoresSemanticas.para(Brightness brilho) {
    final noEscuro = brilho == Brightness.dark;

    return CoresSemanticas(
      critico: noEscuro ? const Color(0xFFFF6B6B) : const Color(0xFFC62828),
      alerta: noEscuro ? const Color(0xFFFFB74D) : const Color(0xFFD98000),
      info: noEscuro ? const Color(0xFF64B5F6) : const Color(0xFF0277BD),
      ok: noEscuro ? const Color(0xFF81C784) : const Color(0xFF2E7D32),
    );
  }

  final Color critico;
  final Color alerta;
  final Color info;
  final Color ok;

  /// Cor correspondente à faixa de [gravidade].
  Color de(Gravidade gravidade) => switch (gravidade) {
    Gravidade.critico => critico,
    Gravidade.alerta => alerta,
    Gravidade.info => info,
  };

  @override
  CoresSemanticas copyWith({
    Color? critico,
    Color? alerta,
    Color? info,
    Color? ok,
  }) {
    return CoresSemanticas(
      critico: critico ?? this.critico,
      alerta: alerta ?? this.alerta,
      info: info ?? this.info,
      ok: ok ?? this.ok,
    );
  }

  @override
  CoresSemanticas lerp(CoresSemanticas? outro, double t) {
    if (outro == null) return this;

    return CoresSemanticas(
      critico: Color.lerp(critico, outro.critico, t)!,
      alerta: Color.lerp(alerta, outro.alerta, t)!,
      info: Color.lerp(info, outro.info, t)!,
      ok: Color.lerp(ok, outro.ok, t)!,
    );
  }
}

/// Atalho para as cores semânticas do tema corrente.
///
/// Se o tema em uso não registrar a extensão — um `MaterialApp` de teste, por
/// exemplo — devolve a paleta padrão do brilho atual em vez de estourar. Assim
/// os widgets do design system funcionam em qualquer árvore Material.
extension CoresDoContexto on BuildContext {
  CoresSemanticas get cores {
    final tema = Theme.of(this);
    return tema.extension<CoresSemanticas>() ??
        CoresSemanticas.para(tema.brightness);
  }
}

/// Ícone que representa cada faixa de gravidade.
///
/// Mora no design system, e não no modelo, porque é decisão de apresentação.
extension GravidadeVisual on Gravidade {
  IconData get icone => switch (this) {
    Gravidade.critico => Icons.error_outline,
    Gravidade.alerta => Icons.warning_amber_outlined,
    Gravidade.info => Icons.info_outline,
  };
}

/// Ícone que representa cada grandeza medida.
extension TipoSensorVisual on TipoSensor {
  IconData get icone => switch (this) {
    TipoSensor.temperatura => Icons.thermostat,
    TipoSensor.pressao => Icons.speed,
    TipoSensor.vibracao => Icons.vibration,
    TipoSensor.energia => Icons.bolt,
    TipoSensor.fluxo => Icons.water_drop_outlined,
    TipoSensor.nivel => Icons.stacked_line_chart,
  };
}
