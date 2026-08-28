import 'package:flutter/material.dart';

import 'package:primeiro_app/models/ocorrencia_model.dart';
import 'package:primeiro_app/themes/app_theme.dart';

/// Tela 4 — Filtro avançado por gravidade.
///
/// Tela sem estado próprio: sua única função é **devolver um valor** para quem
/// a empilhou. Tocar numa categoria chama
/// `Navigator.pop(context, gravidade)`, e a tela de logs recebe esse valor no
/// `await` do `Navigator.push`.
///
/// Voltar pela seta da `AppBar` encerra a rota sem resultado (`null`), o que a
/// tela de logs interpreta como "o usuário desistiu" e ignora.
class FiltroScreen extends StatelessWidget {
  const FiltroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = context.cores;

    return Scaffold(
      appBar: AppBar(title: const Text('Filtrar por gravidade')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.larguraMaximaConteudo,
            ),
            child: ListView(
              padding: const EdgeInsets.all(AppTheme.espacoLg),
              children: [
                Text(
                  'Escolha a categoria que deve permanecer visível no '
                  'histórico de ocorrências.',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppTheme.espacoLg),
                for (final gravidade in Gravidade.values) ...[
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: cores
                            .de(gravidade)
                            .withValues(alpha: 0.16),
                        foregroundColor: cores.de(gravidade),
                        child: Icon(gravidade.icone),
                      ),
                      title: Text(
                        gravidade.rotulo,
                        style: tema.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(gravidade.descricao),
                      trailing: const Icon(Icons.chevron_right),
                      // Aqui está o retorno da navegação assíncrona: a rota se
                      // fecha carregando a gravidade escolhida.
                      onTap: () => Navigator.pop(context, gravidade),
                    ),
                  ),
                  const SizedBox(height: AppTheme.espacoMd),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
