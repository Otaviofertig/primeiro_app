import 'package:flutter/material.dart';

import 'package:primeiro_app/themes/app_theme.dart';

/// Cartão de indicador: uma grandeza monitorada, com valor, unidade e status.
///
/// Widget de apresentação puro — não conhece `SensorModel` nem guarda estado.
/// Recebe valores já prontos e devolve a intenção do toque por [onTap], o que
/// o torna reaproveitável para qualquer indicador (telemetria, contadores de
/// produção, metas de turno).
class CartaoIndicador extends StatelessWidget {
  const CartaoIndicador({
    super.key,
    required this.titulo,
    required this.legenda,
    required this.icone,
    required this.valor,
    required this.unidade,
    required this.ativo,
    this.onTap,
  });

  /// Nome do indicador.
  final String titulo;

  /// Texto de apoio (setor, linha, origem do dado).
  final String legenda;

  /// Ícone da grandeza medida.
  final IconData icone;

  /// Valor já formatado para exibição.
  final String valor;

  /// Unidade de medida exibida ao lado do valor.
  final String unidade;

  /// `false` pinta o status como fora de operação e apaga o valor.
  final bool ativo;

  /// Toque no cartão. `null` deixa o cartão apenas informativo.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = context.cores;
    final corStatus = ativo ? cores.ok : cores.critico;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.espacoLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icone, color: tema.colorScheme.primary),
                  // Sinaleiro do status: respondendo ao CLP ou mudo.
                  Container(
                    width: AppTheme.espacoMd,
                    height: AppTheme.espacoMd,
                    decoration: BoxDecoration(
                      color: corStatus,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                titulo,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppTheme.espacoXs),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    valor,
                    style: tema.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: tema.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppTheme.espacoXs),
                  Text(unidade, style: tema.textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: AppTheme.espacoXs),
              Text(
                ativo ? legenda : 'Sem comunicação · $legenda',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.bodySmall?.copyWith(color: corStatus),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
