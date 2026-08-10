/// Dados que a tela de detalhes devolve para a Home ao ser fechada.
///
/// Trafega em `Navigator.pop(context, retorno)` e é lido pelo `await` do
/// `Navigator.push` na Home, que então aplica as mudanças com `setState`.
class RetornoDetalhes {
  const RetornoDetalhes({
    required this.favorito,
    this.quantidade = 0,
  });

  /// Como o item ficou marcado ao sair da tela de detalhes.
  final bool favorito;

  /// Quantidade enviada ao orçamento; `0` quando o usuário apenas voltou.
  final int quantidade;

  bool get incluiuNoOrcamento => quantidade > 0;
}
