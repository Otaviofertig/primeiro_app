import 'package:flutter/material.dart';

import 'package:primeiro_app/theme/app_theme.dart';

/// Selo compacto (`Container` + `Row`) usado para categoria, estoque e avisos.
///
/// Centraliza o formato das etiquetas para que as duas telas fiquem coerentes.
class Etiqueta extends StatelessWidget {
  const Etiqueta({
    super.key,
    required this.texto,
    required this.cor,
    this.icone,
    this.preenchida = false,
  });

  final String texto;
  final Color cor;
  final IconData? icone;

  /// Quando `true`, o selo usa fundo sólido e texto claro (mais chamativo).
  final bool preenchida;

  @override
  Widget build(BuildContext context) {
    final corConteudo = preenchida ? AppTheme.contraste(cor) : cor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: preenchida ? cor : cor.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cor.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icone != null) ...[
            Icon(icone, size: 13, color: corConteudo),
            const SizedBox(width: 4),
          ],
          Text(
            texto,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: corConteudo,
            ),
          ),
        ],
      ),
    );
  }
}
