import 'package:flutter/material.dart';

/// Peso visual do botão dentro da tela.
enum VarianteBotao {
  /// Ação principal — preenchida com a cor primária.
  primario,

  /// Ação secundária — contornada, para não competir com a principal.
  secundario,
}

/// Botão de ação reutilizável: rótulo, ícone e um callback.
///
/// Existe para que nenhuma tela precise repetir a montagem de
/// `FilledButton.icon` / `OutlinedButton.icon`. Toda a aparência (altura,
/// raio, cor, tipografia) vem dos temas de botão definidos em
/// `themes/app_theme.dart` — aqui só se escolhe a [variante].
///
/// Passar `onPressed: null` desabilita o botão, comportamento padrão do
/// Material que o widget repassa de propósito.
class BotaoAcao extends StatelessWidget {
  const BotaoAcao({
    super.key,
    required this.rotulo,
    required this.icone,
    required this.onPressed,
    this.variante = VarianteBotao.primario,
  });

  /// Texto exibido no botão.
  final String rotulo;

  /// Ícone à esquerda do rótulo.
  final IconData icone;

  /// O que fazer no toque. `null` desabilita o botão.
  final VoidCallback? onPressed;

  /// Peso visual dentro da tela.
  final VarianteBotao variante;

  @override
  Widget build(BuildContext context) {
    final icone = Icon(this.icone);
    final rotulo = Text(this.rotulo);

    return switch (variante) {
      VarianteBotao.primario => FilledButton.icon(
        onPressed: onPressed,
        icon: icone,
        label: rotulo,
      ),
      VarianteBotao.secundario => OutlinedButton.icon(
        onPressed: onPressed,
        icon: icone,
        label: rotulo,
      ),
    };
  }
}
