import 'package:flutter/material.dart';

/// Linhas de produto atendidas pelo catálogo.
///
/// Cada categoria carrega sua própria identidade visual (rótulo, ícone e cor),
/// evitando `switch` espalhado pela interface.
enum Categoria {
  motores('Motores', Icons.settings_input_component, Color(0xFF0C6FB3)),
  automacao('Automação', Icons.memory, Color(0xFF6C4BD1)),
  transmissao('Transmissão', Icons.donut_large, Color(0xFF0E8A6E)),
  eletrica('Elétrica', Icons.bolt, Color(0xFFC97A06)),
  epi('EPI', Icons.health_and_safety, Color(0xFFC0453C));

  const Categoria(this.rotulo, this.icone, this.cor);

  /// Nome exibido nos filtros e etiquetas.
  final String rotulo;

  /// Ícone representativo da linha de produto.
  final IconData icone;

  /// Cor base usada em etiquetas, capas e destaques.
  final Color cor;
}
