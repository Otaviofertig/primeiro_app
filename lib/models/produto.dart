import 'package:flutter/material.dart';

import 'package:primeiro_app/models/categoria.dart';
import 'package:primeiro_app/utils/formato.dart';

/// Um item do catálogo de suprimentos industriais.
///
/// A classe é imutável: a tela nunca altera um produto, apenas lê seus dados.
/// O estado que muda (quantidade escolhida, favorito) vive nos `StatefulWidget`.
@immutable
class Produto {
  const Produto({
    required this.id,
    required this.nome,
    required this.marca,
    required this.categoria,
    required this.preco,
    required this.unidade,
    required this.resumo,
    required this.descricao,
    required this.especificacoes,
    required this.icone,
    required this.avaliacao,
    required this.estoque,
    this.prazoEntrega = '2 dias úteis',
    this.destaque = false,
  });

  /// Código interno do item (usado como chave no carrinho e nos favoritos).
  final String id;

  final String nome;
  final String marca;
  final Categoria categoria;

  /// Preço unitário em reais.
  final double preco;

  /// Unidade de venda: `un`, `par`, `m`, `rolo`...
  final String unidade;

  /// Chamada curta exibida no cartão da listagem.
  final String resumo;

  /// Texto completo exibido na tela de detalhes.
  final String descricao;

  /// Ficha técnica: rótulo -> valor, na ordem de exibição.
  final Map<String, String> especificacoes;

  final IconData icone;

  /// Nota média de 0 a 5 atribuída pelos compradores.
  final double avaliacao;

  /// Saldo disponível no estoque, na unidade de venda.
  final int estoque;

  final String prazoEntrega;

  /// Marca o item como oferta em evidência na vitrine.
  final bool destaque;

  bool get disponivel => estoque > 0;

  /// Sinaliza estoque baixo para o comprador se antecipar.
  bool get estoqueCritico => estoque > 0 && estoque <= 10;

  String get precoFormatado => formatarReal(preco);

  /// Preço já acompanhado da unidade de venda (ex.: `R$ 42,90 / un`).
  String get precoPorUnidade => '$precoFormatado / $unidade';

  /// Calcula o subtotal de uma quantidade deste produto.
  double subtotal(int quantidade) => preco * quantidade;
}
