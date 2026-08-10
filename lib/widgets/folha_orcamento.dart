import 'package:flutter/material.dart';

import 'package:primeiro_app/data/catalogo.dart';
import 'package:primeiro_app/utils/formato.dart';

/// Abre a folha inferior com os itens do orçamento em montagem.
///
/// O mapa recebido é o mesmo que vive no estado da Home: remover um item
/// dispara [onRemover] (que chama `setState` na Home) e o `setStateFolha`
/// redesenha a folha com o mapa já atualizado.
Future<void> mostrarFolhaOrcamento({
  required BuildContext context,
  required Map<String, int> orcamento,
  required ValueChanged<String> onRemover,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) {
      return StatefulBuilder(
        builder: (contexto, setStateFolha) {
          final esquema = Theme.of(contexto).colorScheme;
          final codigos = orcamento.keys.toList();
          final total = codigos.fold<double>(
            0,
            (soma, id) => soma + Catalogo.porId(id).preco * orcamento[id]!,
          );

          return Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.request_quote_outlined,
                      color: esquema.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Orçamento em montagem',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        for (final id in codigos)
                          _LinhaOrcamento(
                            codigo: id,
                            quantidade: orcamento[id]!,
                            onRemover: () {
                              onRemover(id);
                              // A folha precisa redesenhar por conta própria.
                              setStateFolha(() {});
                              if (orcamento.isEmpty) {
                                Navigator.pop(contexto);
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(height: 1, color: esquema.outlineVariant),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Total estimado',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      formatarReal(total),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: esquema.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Valores de referência: o frete e os impostos entram na '
                  'proposta final enviada pelo comercial.',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.3,
                    color: esquema.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

/// Uma linha da folha: capa, nome, quantidade, subtotal e botão de remover.
class _LinhaOrcamento extends StatelessWidget {
  const _LinhaOrcamento({
    required this.codigo,
    required this.quantidade,
    required this.onRemover,
  });

  final String codigo;
  final int quantidade;
  final VoidCallback onRemover;

  @override
  Widget build(BuildContext context) {
    final produto = Catalogo.porId(codigo);
    final esquema = Theme.of(context).colorScheme;
    final cor = produto.categoria.cor;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: esquema.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(produto.icone, size: 20, color: cor),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  produto.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$quantidade ${produto.unidade} × ${produto.precoFormatado}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: esquema.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatarReal(produto.subtotal(quantidade)),
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
          ),
          IconButton(
            onPressed: onRemover,
            tooltip: 'Remover do orçamento',
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.close, size: 18, color: esquema.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
