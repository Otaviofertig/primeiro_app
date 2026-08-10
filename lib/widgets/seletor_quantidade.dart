import 'package:flutter/material.dart';

/// Seletor de quantidade (`-` / valor / `+`) usado na tela de detalhes.
///
/// Não guarda estado próprio: recebe a [quantidade] atual e devolve a nova pelo
/// callback [onAlterar], deixando o `setState` para a tela que o usa.
class SeletorQuantidade extends StatelessWidget {
  const SeletorQuantidade({
    super.key,
    required this.quantidade,
    required this.maximo,
    required this.onAlterar,
    this.minimo = 1,
    this.habilitado = true,
  });

  final int quantidade;
  final int minimo;

  /// Teto da quantidade — normalmente o saldo em estoque.
  final int maximo;

  final ValueChanged<int> onAlterar;
  final bool habilitado;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final podeDiminuir = habilitado && quantidade > minimo;
    final podeAumentar = habilitado && quantidade < maximo;

    return Container(
      decoration: BoxDecoration(
        color: esquema.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: esquema.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Passo(
            icone: Icons.remove,
            aoToque: podeDiminuir ? () => onAlterar(quantidade - 1) : null,
          ),
          Container(
            width: 46,
            alignment: Alignment.center,
            child: Text(
              '$quantidade',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
          _Passo(
            icone: Icons.add,
            aoToque: podeAumentar ? () => onAlterar(quantidade + 1) : null,
          ),
        ],
      ),
    );
  }
}

/// Botão redondo de um passo do seletor; fica apagado quando `aoToque` é nulo.
class _Passo extends StatelessWidget {
  const _Passo({required this.icone, required this.aoToque});

  final IconData icone;
  final VoidCallback? aoToque;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final ativo = aoToque != null;

    return GestureDetector(
      onTap: aoToque,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ativo ? esquema.primary : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icone,
          size: 20,
          color: ativo
              ? esquema.onPrimary
              : esquema.onSurfaceVariant.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}
