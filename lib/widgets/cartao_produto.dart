import 'package:flutter/material.dart';

import 'package:primeiro_app/models/produto.dart';
import 'package:primeiro_app/theme/app_theme.dart';
import 'package:primeiro_app/utils/formato.dart';
import 'package:primeiro_app/widgets/etiqueta.dart';
import 'package:primeiro_app/widgets/etiqueta_estoque.dart';

/// Cartão de um item na vitrine da Home.
///
/// Estrutura: um `Container` com decoração envolvendo um `Row` (capa + dados),
/// e dentro dele uma `Column` com nome, marca, etiquetas e preço.
class CartaoProduto extends StatelessWidget {
  const CartaoProduto({
    super.key,
    required this.produto,
    required this.favorito,
    required this.onToque,
    required this.onAlternarFavorito,
    this.quantidadeNoOrcamento = 0,
  });

  final Produto produto;

  /// Estado de favorito controlado pela Home (`setState`).
  final bool favorito;

  /// Quantidade deste item já incluída no orçamento; `0` esconde a faixa.
  final int quantidadeNoOrcamento;

  /// Abre a tela de detalhes do item.
  final VoidCallback onToque;

  final VoidCallback onAlternarFavorito;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cor = produto.categoria.cor;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.superficie(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.sombra(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onToque,
          child: Container(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Capa(produto: produto),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              produto.nome,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                            ),
                          ),
                          if (produto.destaque) ...[
                            const SizedBox(width: 8),
                            const Etiqueta(
                              texto: 'Destaque',
                              cor: AppTheme.ambar,
                              icone: Icons.star_rounded,
                              preenchida: true,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${produto.marca} • ${produto.categoria.rotulo}',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          EtiquetaEstoque(produto: produto),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.star_rounded,
                            size: 15,
                            color: AppTheme.ambar,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            produto.avaliacao.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            produto.precoFormatado,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: cor,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Container(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Text(
                              '/ ${produto.unidade}',
                              style: TextStyle(
                                fontSize: 12,
                                color: tema.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const Spacer(),
                          _BotaoFavorito(
                            ativo: favorito,
                            onToque: onAlternarFavorito,
                          ),
                        ],
                      ),
                      if (quantidadeNoOrcamento > 0)
                        _FaixaOrcamento(
                          produto: produto,
                          quantidade: quantidadeNoOrcamento,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Faixa que aparece no cartão quando o item já está no orçamento.
class _FaixaOrcamento extends StatelessWidget {
  const _FaixaOrcamento({required this.produto, required this.quantidade});

  final Produto produto;
  final int quantidade;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: esquema.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: 15, color: esquema.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '$quantidade ${produto.unidade} no orçamento · '
              '${formatarReal(produto.subtotal(quantidade))}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: esquema.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Miniatura do produto: `Container` colorido conforme a categoria.
class _Capa extends StatelessWidget {
  const _Capa({required this.produto});

  final Produto produto;

  @override
  Widget build(BuildContext context) {
    final cor = produto.categoria.cor;

    return Container(
      width: 74,
      height: 74,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cor.withValues(alpha: 0.22), cor.withValues(alpha: 0.08)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cor.withValues(alpha: 0.25)),
      ),
      child: Icon(produto.icone, size: 34, color: cor),
    );
  }
}

/// Botão de curtir do cartão — dispara o `setState` da Home.
class _BotaoFavorito extends StatelessWidget {
  const _BotaoFavorito({required this.ativo, required this.onToque});

  final bool ativo;
  final VoidCallback onToque;

  @override
  Widget build(BuildContext context) {
    const corAtiva = Color(0xFFD6336C);

    return GestureDetector(
      onTap: onToque,
      // Sem o comportamento opaco, os toques na área vazia do botão não contam.
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: ativo
              ? corAtiva.withValues(alpha: 0.12)
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          shape: BoxShape.circle,
        ),
        child: Icon(
          ativo ? Icons.favorite : Icons.favorite_border,
          size: 19,
          color: ativo
              ? corAtiva
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
