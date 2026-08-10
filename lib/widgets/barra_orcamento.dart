import 'package:flutter/material.dart';

import 'package:primeiro_app/theme/app_theme.dart';
import 'package:primeiro_app/utils/formato.dart';

/// Rodapé da Home com o resumo do orçamento em montagem.
///
/// Aparece somente quando existe algum item, e é reconstruído a cada
/// `setState` da Home que altera o mapa do orçamento.
class BarraOrcamento extends StatelessWidget {
  const BarraOrcamento({
    super.key,
    required this.itens,
    required this.total,
    required this.onVerItens,
    required this.onEnviar,
  });

  /// Soma das quantidades de todos os produtos incluídos.
  final int itens;

  final double total;
  final VoidCallback onVerItens;
  final VoidCallback onEnviar;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppTheme.superficie(context),
        border: Border(top: BorderSide(color: esquema.outlineVariant)),
        boxShadow: AppTheme.sombra(context),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: onVerItens,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: esquema.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.request_quote_outlined,
                        color: esquema.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pluralizar(itens, 'item', 'itens'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: esquema.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            formatarReal(total),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: esquema.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: onEnviar,
              icon: const Icon(Icons.send, size: 17),
              label: const Text('Enviar'),
            ),
          ],
        ),
      ),
    );
  }
}
