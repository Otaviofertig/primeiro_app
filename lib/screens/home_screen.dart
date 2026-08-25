import 'package:flutter/material.dart';

import 'package:primeiro_app/data/catalogo.dart';
import 'package:primeiro_app/models/categoria.dart';
import 'package:primeiro_app/models/produto.dart';
import 'package:primeiro_app/models/retorno_detalhes.dart';
import 'package:primeiro_app/screens/detalhes_screen.dart';
import 'package:primeiro_app/screens/exercicios/exercicios_screen.dart';
import 'package:primeiro_app/utils/formato.dart';
import 'package:primeiro_app/widgets/barra_orcamento.dart';
import 'package:primeiro_app/widgets/cartao_produto.dart';
import 'package:primeiro_app/widgets/filtro_categorias.dart';
import 'package:primeiro_app/widgets/folha_orcamento.dart';

/// Primeira tela do app: a vitrine do catálogo.
///
/// É um `StatefulWidget` porque guarda tudo que o usuário muda em tempo real:
/// filtro de categoria, ordenação, favoritos e o recorte "só favoritos".
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.temaEscuro,
    required this.onAlternarTema,
  });

  /// Tema vigente, controlado pela raiz do app.
  final bool temaEscuro;

  /// Pede à raiz do app para alternar entre tema claro e escuro.
  final VoidCallback onAlternarTema;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Filtro ativo; `null` mostra todas as linhas de produto.
  Categoria? _categoria;

  /// Mostra apenas os itens curtidos.
  bool _apenasFavoritos = false;

  /// Ordena do menor para o maior preço.
  bool _ordenarPorPreco = false;

  /// Códigos dos produtos curtidos.
  final Set<String> _favoritos = <String>{};

  /// Orçamento em montagem: código do produto -> quantidade.
  final Map<String, int> _orcamento = <String, int>{};

  /// Soma das quantidades de todos os itens do orçamento.
  int get _itensOrcamento =>
      _orcamento.values.fold(0, (soma, quantidade) => soma + quantidade);

  /// Valor total do orçamento, recalculado a cada rebuild.
  double get _totalOrcamento => _orcamento.entries.fold(
    0,
    (soma, item) => soma + Catalogo.porId(item.key).preco * item.value,
  );

  /// Aplica filtro, recorte de favoritos e ordenação sobre o catálogo.
  List<Produto> get _produtosVisiveis {
    var lista = Catalogo.porCategoria(_categoria);

    if (_apenasFavoritos) {
      lista = lista.where((p) => _favoritos.contains(p.id)).toList();
    }

    if (_ordenarPorPreco) {
      // Cópia antes de ordenar: a lista do catálogo é constante.
      lista = [...lista]..sort((a, b) => a.preco.compareTo(b.preco));
    }

    return lista;
  }

  void _selecionarCategoria(Categoria? categoria) {
    setState(() => _categoria = categoria);
  }

  void _alternarFavorito(Produto produto) {
    setState(() {
      // `remove` devolve false quando o item ainda não era favorito.
      if (!_favoritos.remove(produto.id)) {
        _favoritos.add(produto.id);
      }
    });
  }

  void _removerDoOrcamento(String codigo) {
    setState(() => _orcamento.remove(codigo));
  }

  /// Fecha o orçamento: confirma para o usuário e esvazia o estado.
  void _enviarOrcamento() {
    final total = formatarReal(_totalOrcamento);
    final itens = pluralizar(_itensOrcamento, 'item', 'itens');

    setState(() => _orcamento.clear());

    // `remove` antes de `show` evita que o aviso entre numa fila de espera.
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Orçamento com $itens ($total) enviado ao comercial.'),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _limparFiltros() {
    setState(() {
      _categoria = null;
      _apenasFavoritos = false;
      _ordenarPorPreco = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final produtos = _produtosVisiveis;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              Catalogo.nomeDistribuidora,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            Text(
              Catalogo.cidade,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _abrirExercicios,
            tooltip: 'Exercícios de performance',
            icon: const Icon(Icons.school_outlined),
          ),
          IconButton(
            onPressed: widget.onAlternarTema,
            tooltip: widget.temaEscuro ? 'Usar tema claro' : 'Usar tema escuro',
            icon: Icon(
              widget.temaEscuro ? Icons.light_mode : Icons.dark_mode_outlined,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          const _Cabecalho(),
          FiltroCategorias(
            selecionada: _categoria,
            onSelecionar: _selecionarCategoria,
          ),
          _BarraFerramentas(
            total: produtos.length,
            ordenarPorPreco: _ordenarPorPreco,
            apenasFavoritos: _apenasFavoritos,
            totalFavoritos: _favoritos.length,
            onOrdenar: () =>
                setState(() => _ordenarPorPreco = !_ordenarPorPreco),
            onFavoritos: () =>
                setState(() => _apenasFavoritos = !_apenasFavoritos),
          ),
          Expanded(
            child: produtos.isEmpty
                ? _ListaVazia(onLimpar: _limparFiltros)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                    itemCount: produtos.length,
                    itemBuilder: (context, indice) {
                      final produto = produtos[indice];
                      return CartaoProduto(
                        produto: produto,
                        favorito: _favoritos.contains(produto.id),
                        quantidadeNoOrcamento: _orcamento[produto.id] ?? 0,
                        onToque: () => _abrirDetalhes(produto),
                        onAlternarFavorito: () => _alternarFavorito(produto),
                      );
                    },
                  ),
          ),
        ],
      ),
      // A barra só existe quando há algo no orçamento.
      bottomNavigationBar: _orcamento.isEmpty
          ? null
          : BarraOrcamento(
              itens: _itensOrcamento,
              total: _totalOrcamento,
              onVerItens: () => mostrarFolhaOrcamento(
                context: context,
                orcamento: _orcamento,
                onRemover: _removerDoOrcamento,
              ),
              onEnviar: _enviarOrcamento,
            ),
    );
  }

  /// Abre o índice dos exercícios de performance e ciclo de vida.
  void _abrirExercicios() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ExerciciosScreen()),
    );
  }

  /// Empilha a tela de detalhes e aguarda o que ela devolve no `pop`.
  Future<void> _abrirDetalhes(Produto produto) async {
    final retorno = await Navigator.push<RetornoDetalhes>(
      context,
      MaterialPageRoute(
        builder: (_) => DetalhesScreen(
          produto: produto,
          favoritoInicial: _favoritos.contains(produto.id),
          quantidadeInicial: _orcamento[produto.id] ?? 0,
        ),
      ),
    );

    // O retorno é nulo se a rota foi fechada sem passar pelos nossos botões.
    if (retorno == null || !mounted) return;

    setState(() {
      if (retorno.favorito) {
        _favoritos.add(produto.id);
      } else {
        _favoritos.remove(produto.id);
      }

      if (retorno.incluiuNoOrcamento) {
        _orcamento[produto.id] = retorno.quantidade;
      }
    });

    if (retorno.incluiuNoOrcamento) {
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${retorno.quantidade} ${produto.unidade} de ${produto.marca} '
              'no orçamento.',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }
}

/// Faixa de apresentação da distribuidora, logo abaixo da `AppBar`.
class _Cabecalho extends StatelessWidget {
  const _Cabecalho();

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).appBarTheme.backgroundColor!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [base, Color.lerp(base, Colors.black, 0.14)!],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: const Icon(
                  Icons.precision_manufacturing,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Suprimentos para a indústria',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Orçamento em até 24h para o parque industrial da região',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 12.5,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _Indicador(
                valor: '${Catalogo.produtos.length}',
                rotulo: 'itens',
                icone: Icons.widgets_outlined,
              ),
              const SizedBox(width: 10),
              _Indicador(
                valor: '${Categoria.values.length}',
                rotulo: 'linhas',
                icone: Icons.category_outlined,
              ),
              const SizedBox(width: 10),
              const _Indicador(
                valor: '1h',
                rotulo: 'retirada',
                icone: Icons.local_shipping_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Cartão numérico do cabeçalho (`Container` + `Row` + `Column`).
class _Indicador extends StatelessWidget {
  const _Indicador({
    required this.valor,
    required this.rotulo,
    required this.icone,
  });

  final String valor;
  final String rotulo;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icone, size: 17, color: Colors.white.withValues(alpha: 0.85)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    valor,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    rotulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Linha com a contagem de resultados e os dois interruptores da vitrine.
class _BarraFerramentas extends StatelessWidget {
  const _BarraFerramentas({
    required this.total,
    required this.ordenarPorPreco,
    required this.apenasFavoritos,
    required this.totalFavoritos,
    required this.onOrdenar,
    required this.onFavoritos,
  });

  final int total;
  final bool ordenarPorPreco;
  final bool apenasFavoritos;
  final int totalFavoritos;
  final VoidCallback onOrdenar;
  final VoidCallback onFavoritos;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              pluralizar(total, 'item encontrado', 'itens encontrados'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          _Interruptor(
            rotulo: 'Menor preço',
            icone: Icons.sort,
            ativo: ordenarPorPreco,
            onToque: onOrdenar,
          ),
          const SizedBox(width: 8),
          _Interruptor(
            rotulo: totalFavoritos > 0 ? 'Curtidos ($totalFavoritos)' : 'Curtidos',
            icone: apenasFavoritos ? Icons.favorite : Icons.favorite_border,
            ativo: apenasFavoritos,
            onToque: onFavoritos,
          ),
        ],
      ),
    );
  }
}

/// Botão liga/desliga compacto usado na barra de ferramentas.
class _Interruptor extends StatelessWidget {
  const _Interruptor({
    required this.rotulo,
    required this.icone,
    required this.ativo,
    required this.onToque,
  });

  final String rotulo;
  final IconData icone;
  final bool ativo;
  final VoidCallback onToque;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final cor = ativo ? esquema.primary : esquema.onSurfaceVariant;

    return GestureDetector(
      onTap: onToque,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: ativo
              ? esquema.primary.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: ativo ? esquema.primary : esquema.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 15, color: cor),
            const SizedBox(width: 5),
            Text(
              rotulo,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: cor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mensagem exibida quando nenhum produto atende aos filtros ativos.
class _ListaVazia extends StatelessWidget {
  const _ListaVazia({required this.onLimpar});

  final VoidCallback onLimpar;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: esquema.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.search_off,
              size: 36,
              color: esquema.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Nenhum item com esses filtros',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Ajuste a linha de produto ou desative o recorte de curtidos.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.35,
              color: esquema.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: onLimpar,
            icon: const Icon(Icons.filter_alt_off, size: 18),
            label: const Text('Limpar filtros'),
          ),
        ],
      ),
    );
  }
}
