import 'package:flutter/material.dart';

import 'package:primeiro_app/models/categoria.dart';
import 'package:primeiro_app/theme/app_theme.dart';

/// Faixa horizontal de filtros por linha de produto.
///
/// O widget é sem estado: ele apenas desenha a seleção recebida e avisa a Home
/// pelo callback [onSelecionar] — quem chama `setState` é a tela.
class FiltroCategorias extends StatelessWidget {
  const FiltroCategorias({
    super.key,
    required this.selecionada,
    required this.onSelecionar,
  });

  /// Categoria ativa; `null` significa "todas as linhas".
  final Categoria? selecionada;

  final ValueChanged<Categoria?> onSelecionar;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.superficie(context),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      // `Wrap` em vez de rolagem horizontal: os chips quebram para a linha
      // seguinte, então nenhuma categoria fica escondida fora da tela.
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _Chip(
            rotulo: 'Todas',
            icone: Icons.apps,
            cor: Theme.of(context).colorScheme.primary,
            ativo: selecionada == null,
            onToque: () => onSelecionar(null),
          ),
          for (final categoria in Categoria.values)
            _Chip(
              rotulo: categoria.rotulo,
              icone: categoria.icone,
              cor: categoria.cor,
              ativo: selecionada == categoria,
              // Tocar na categoria já ativa limpa o filtro.
              onToque: () => onSelecionar(
                selecionada == categoria ? null : categoria,
              ),
            ),
        ],
      ),
    );
  }
}

/// Botão de filtro individual, montado com `Container` + `Row`.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.rotulo,
    required this.icone,
    required this.cor,
    required this.ativo,
    required this.onToque,
  });

  final String rotulo;
  final IconData icone;
  final Color cor;
  final bool ativo;
  final VoidCallback onToque;

  @override
  Widget build(BuildContext context) {
    final corConteudo = ativo
        ? AppTheme.contraste(cor)
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return GestureDetector(
      onTap: onToque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: ativo ? cor : cor.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: ativo ? cor : cor.withValues(alpha: 0.30),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 16, color: corConteudo),
            const SizedBox(width: 6),
            Text(
              rotulo,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: corConteudo,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
