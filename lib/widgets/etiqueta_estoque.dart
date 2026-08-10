import 'package:flutter/material.dart';

import 'package:primeiro_app/models/produto.dart';
import 'package:primeiro_app/widgets/etiqueta.dart';
import 'package:primeiro_app/theme/app_theme.dart';

/// Traduz o saldo de estoque do produto em um selo com cor de semáforo.
///
/// Verde: disponível. Âmbar: estoque crítico. Vermelho: sob encomenda.
class EtiquetaEstoque extends StatelessWidget {
  const EtiquetaEstoque({super.key, required this.produto});

  final Produto produto;

  @override
  Widget build(BuildContext context) {
    if (!produto.disponivel) {
      return const Etiqueta(
        texto: 'Sob encomenda',
        cor: Color(0xFFC0453C),
        icone: Icons.schedule,
      );
    }

    if (produto.estoqueCritico) {
      return Etiqueta(
        texto: 'Últimas ${produto.estoque} ${produto.unidade}',
        cor: AppTheme.ambar,
        icone: Icons.warning_amber_rounded,
      );
    }

    return Etiqueta(
      texto: '${produto.estoque} ${produto.unidade} em estoque',
      cor: const Color(0xFF12805C),
      icone: Icons.inventory_2_outlined,
    );
  }
}
