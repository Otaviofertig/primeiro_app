import 'package:flutter/material.dart';

/// Campo de formulário padronizado do app.
///
/// Encapsula o `TextFormField` com a decoração que vem do
/// `inputDecorationTheme` do design system, de modo que login e futuros
/// formulários fiquem idênticos sem repetir configuração.
///
/// O [controlador] é **criado e destruído por quem usa o campo** — este widget
/// só o consome. É o que permite que a tela de login chame `dispose()` nos
/// controladores no momento certo do ciclo de vida.
class CampoFormulario extends StatelessWidget {
  const CampoFormulario({
    super.key,
    required this.rotulo,
    required this.controlador,
    required this.icone,
    this.dica,
    this.ocultarTexto = false,
    this.sufixo,
    this.validador,
    this.acaoDoTeclado,
    this.onSubmetido,
  });

  /// Rótulo flutuante do campo.
  final String rotulo;

  /// Controlador do texto, de propriedade da tela que instancia o campo.
  final TextEditingController controlador;

  /// Ícone à esquerda.
  final IconData icone;

  /// Texto de exemplo mostrado com o campo vazio.
  final String? dica;

  /// `true` para campos de senha.
  final bool ocultarTexto;

  /// Widget opcional à direita (ex.: botão de mostrar/ocultar senha).
  final Widget? sufixo;

  /// Validação executada pelo `Form` que envolve o campo.
  final String? Function(String?)? validador;

  /// Botão de confirmação do teclado.
  final TextInputAction? acaoDoTeclado;

  /// Disparado quando o usuário confirma o campo pelo teclado.
  final ValueChanged<String>? onSubmetido;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controlador,
      obscureText: ocultarTexto,
      textInputAction: acaoDoTeclado,
      onFieldSubmitted: onSubmetido,
      validator: validador,
      decoration: InputDecoration(
        labelText: rotulo,
        hintText: dica,
        prefixIcon: Icon(icone),
        suffixIcon: sufixo,
      ),
    );
  }
}
