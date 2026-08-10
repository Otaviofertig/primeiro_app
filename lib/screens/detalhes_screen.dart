import 'package:flutter/material.dart';

import 'package:primeiro_app/models/produto.dart';
import 'package:primeiro_app/models/retorno_detalhes.dart';
import 'package:primeiro_app/theme/app_theme.dart';
import 'package:primeiro_app/utils/formato.dart';
import 'package:primeiro_app/widgets/etiqueta.dart';
import 'package:primeiro_app/widgets/etiqueta_estoque.dart';
import 'package:primeiro_app/widgets/seletor_quantidade.dart';

/// Segunda tela do app: ficha completa de um item do catálogo.
///
/// Chegou aqui por `Navigator.push` e sai por `Navigator.pop`, devolvendo um
/// [RetornoDetalhes] com o estado de favorito para a Home aplicar.
class DetalhesScreen extends StatefulWidget {
  const DetalhesScreen({
    super.key,
    required this.produto,
    required this.favoritoInicial,
    this.quantidadeInicial = 0,
  });

  final Produto produto;

  /// Estado de favorito que a Home mantinha quando abriu esta tela.
  final bool favoritoInicial;

  /// Quantidade que este item já tinha no orçamento, se houver.
  final int quantidadeInicial;

  @override
  State<DetalhesScreen> createState() => _DetalhesScreenState();
}

class _DetalhesScreenState extends State<DetalhesScreen> {
  late bool _favorito;

  /// Quantidade escolhida no seletor — o estado principal desta tela.
  late int _quantidade;

  @override
  void initState() {
    super.initState();
    // Começa espelhando a Home e passa a ser controlado por esta tela.
    _favorito = widget.favoritoInicial;
    _quantidade = widget.quantidadeInicial > 0 ? widget.quantidadeInicial : 1;
  }

  void _alternarFavorito() {
    setState(() => _favorito = !_favorito);
  }

  void _alterarQuantidade(int novaQuantidade) {
    setState(() => _quantidade = novaQuantidade);
  }

  /// Fecha a tela devolvendo apenas o favorito (nada vai para o orçamento).
  void _voltar() {
    Navigator.pop(context, RetornoDetalhes(favorito: _favorito));
  }

  /// Fecha a tela devolvendo também a quantidade escolhida no seletor.
  void _adicionarAoOrcamento() {
    Navigator.pop(
      context,
      RetornoDetalhes(favorito: _favorito, quantidade: _quantidade),
    );
  }

  @override
  Widget build(BuildContext context) {
    final produto = widget.produto;
    final cor = produto.categoria.cor;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color.lerp(cor, Colors.black, 0.18),
        title: Text(
          produto.categoria.rotulo,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        // Botão de voltar próprio: garante que o resultado sempre volte à Home.
        leading: IconButton(
          onPressed: _voltar,
          tooltip: 'Voltar ao catálogo',
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            onPressed: _alternarFavorito,
            tooltip: _favorito ? 'Remover dos curtidos' : 'Curtir item',
            icon: Icon(_favorito ? Icons.favorite : Icons.favorite_border),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _Vitrine(produto: produto, favorito: _favorito),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    produto.nome,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Etiqueta(
                        texto: produto.marca,
                        cor: cor,
                        icone: Icons.verified_outlined,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Cód. ${produto.id}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _BlocoPreco(produto: produto),
                  const SizedBox(height: 22),
                  const _TituloSecao(
                    titulo: 'Aplicação',
                    icone: Icons.description_outlined,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    produto.descricao,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                  const SizedBox(height: 22),
                  const _TituloSecao(
                    titulo: 'Ficha técnica',
                    icone: Icons.list_alt,
                  ),
                  const SizedBox(height: 10),
                  _FichaTecnica(produto: produto),
                  const SizedBox(height: 22),
                  const _TituloSecao(
                    titulo: 'Entrega',
                    icone: Icons.local_shipping_outlined,
                  ),
                  const SizedBox(height: 10),
                  _Entrega(produto: produto),
                  const SizedBox(height: 24),
                  // Segundo caminho de volta, agora dentro do conteúdo.
                  Container(
                    width: double.infinity,
                    alignment: Alignment.center,
                    child: TextButton.icon(
                      onPressed: _voltar,
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: const Text('Voltar ao catálogo'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BarraOrcamento(
        produto: produto,
        quantidade: _quantidade,
        onAlterarQuantidade: _alterarQuantidade,
        onAdicionar: _adicionarAoOrcamento,
      ),
    );
  }
}

/// Capa da tela de detalhes: `Container` com gradiente da categoria.
class _Vitrine extends StatelessWidget {
  const _Vitrine({required this.produto, required this.favorito});

  final Produto produto;
  final bool favorito;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
      decoration: BoxDecoration(
        gradient: AppTheme.cabecalho(produto.categoria.cor),
      ),
      child: Column(
        children: [
          Container(
            width: 108,
            height: 108,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.28),
                width: 1.5,
              ),
            ),
            child: Icon(produto.icone, size: 54, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (produto.destaque) ...[
                const Etiqueta(
                  texto: 'Destaque do mês',
                  cor: Colors.white,
                  icone: Icons.star_rounded,
                ),
                const SizedBox(width: 8),
              ],
              if (favorito) ...[
                const Etiqueta(
                  texto: 'Curtido',
                  cor: Colors.white,
                  icone: Icons.favorite,
                ),
                const SizedBox(width: 8),
              ],
              Etiqueta(
                texto: produto.categoria.rotulo,
                cor: Colors.white,
                icone: produto.categoria.icone,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Cartão com preço unitário, avaliação e saldo de estoque.
class _BlocoPreco extends StatelessWidget {
  const _BlocoPreco({required this.produto});

  final Produto produto;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.superficie(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.sombra(context),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Preço unitário',
                  style: TextStyle(
                    fontSize: 12,
                    color: esquema.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      produto.precoFormatado,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: produto.categoria.cor,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.only(left: 4, bottom: 4),
                      child: Text(
                        '/ ${produto.unidade}',
                        style: TextStyle(
                          fontSize: 13,
                          color: esquema.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                EtiquetaEstoque(produto: produto),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: AppTheme.ambar,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    produto.avaliacao.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                'avaliação',
                style: TextStyle(
                  fontSize: 11,
                  color: esquema.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Título de seção: barrinha colorida + ícone + texto.
class _TituloSecao extends StatelessWidget {
  const _TituloSecao({required this.titulo, required this.icone});

  final String titulo;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: esquema.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 9),
        Icon(icone, size: 17, color: esquema.primary),
        const SizedBox(width: 6),
        Text(
          titulo,
          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// Tabela de especificações: uma `Row` por linha, dentro de uma `Column`.
class _FichaTecnica extends StatelessWidget {
  const _FichaTecnica({required this.produto});

  final Produto produto;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final linhas = produto.especificacoes.entries.toList();

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.superficie(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: esquema.outlineVariant),
      ),
      child: Column(
        children: [
          for (var i = 0; i < linhas.length; i++) ...[
            if (i > 0)
              Container(height: 1, color: esquema.outlineVariant),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: Text(
                      linhas[i].key,
                      style: TextStyle(
                        fontSize: 13,
                        color: esquema.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 5,
                    child: Text(
                      linhas[i].value,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bloco de prazo de entrega e condições de retirada.
class _Entrega extends StatelessWidget {
  const _Entrega({required this.produto});

  final Produto produto;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: esquema.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: esquema.primary.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Icon(Icons.schedule, size: 20, color: esquema.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  produto.prazoEntrega,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  produto.disponivel
                      ? 'Retirada no balcão em Jaraguá do Sul ou entrega própria na região.'
                      : 'Item fora de estoque: prazo confirmado após o pedido.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.3,
                    color: esquema.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra fixa no rodapé: seletor de quantidade, subtotal ao vivo e o botão
/// que devolve o item para o orçamento da Home.
class _BarraOrcamento extends StatelessWidget {
  const _BarraOrcamento({
    required this.produto,
    required this.quantidade,
    required this.onAlterarQuantidade,
    required this.onAdicionar,
  });

  final Produto produto;
  final int quantidade;
  final ValueChanged<int> onAlterarQuantidade;
  final VoidCallback onAdicionar;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final disponivel = produto.disponivel;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: AppTheme.superficie(context),
        border: Border(top: BorderSide(color: esquema.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          // Sem o `min`, a Column preencheria a altura disponível e a barra
          // inferior cobriria a tela toda.
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                SeletorQuantidade(
                  quantidade: quantidade,
                  maximo: disponivel ? produto.estoque : 1,
                  habilitado: disponivel,
                  onAlterar: onAlterarQuantidade,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Subtotal · $quantidade ${produto.unidade}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: esquema.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        // Recalculado a cada `setState` do seletor.
                        formatarReal(produto.subtotal(quantidade)),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: disponivel ? onAdicionar : null,
                    icon: Icon(
                      disponivel ? Icons.add_shopping_cart : Icons.schedule,
                      size: 19,
                    ),
                    label: Text(
                      disponivel
                          ? 'Adicionar ao orçamento'
                          : 'Item sob encomenda',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
