import 'package:flutter/material.dart';

import 'package:primeiro_app/models/ocorrencia_model.dart';
import 'package:primeiro_app/themes/app_theme.dart';

/// Linha do histórico de ocorrências, na anatomia padrão do `ListTile`.
///
/// - `leading`: selo colorido pela gravidade;
/// - `title`: código e máquina;
/// - `subtitle`: mensagem técnica, horário e faixa;
/// - `trailing`: botão de reconhecer o alarme.
///
/// O widget é `StatelessWidget` de propósito: ele não guarda se a ocorrência
/// foi reconhecida, apenas **desenha** o que recebe e avisa a tela pelo
/// callback [onReconhecer]. Quem chama `setState` é a tela dona da lista.
class LinhaOcorrencia extends StatelessWidget {
  const LinhaOcorrencia({
    super.key,
    required this.ocorrencia,
    required this.onReconhecer,
  });

  /// Registro exibido nesta linha.
  final OcorrenciaModel ocorrencia;

  /// Chamado quando o operador toca no botão do `trailing`.
  final ValueChanged<OcorrenciaModel> onReconhecer;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = context.cores;
    final cor = cores.de(ocorrencia.gravidade);
    final reconhecida = ocorrencia.reconhecida;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: cor.withValues(alpha: 0.16),
          foregroundColor: cor,
          child: Icon(ocorrencia.gravidade.icone),
        ),
        title: Text(
          '${ocorrencia.codigo} · ${ocorrencia.maquina}',
          style: tema.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            // O risco no texto é o sinal mais direto de "já tratei disso".
            decoration: reconhecida ? TextDecoration.lineThrough : null,
            color: reconhecida ? tema.disabledColor : null,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppTheme.espacoXs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ocorrencia.mensagem, style: tema.textTheme.bodySmall),
              const SizedBox(height: AppTheme.espacoXs),
              Text(
                reconhecida
                    ? '${_horario(ocorrencia.registradoEm)} · '
                          '${ocorrencia.gravidade.rotulo} · Reconhecida'
                    : '${_horario(ocorrencia.registradoEm)} · '
                          '${ocorrencia.gravidade.rotulo}',
                style: tema.textTheme.labelSmall?.copyWith(
                  color: reconhecida ? cores.ok : cor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        isThreeLine: true,
        trailing: IconButton(
          tooltip: reconhecida ? 'Reabrir alarme' : 'Reconhecer alarme',
          color: reconhecida ? cores.ok : tema.colorScheme.outline,
          icon: Icon(
            reconhecida ? Icons.check_circle : Icons.check_circle_outline,
          ),
          onPressed: () => onReconhecer(ocorrencia),
        ),
      ),
    );
  }
}

/// `dd/MM HH:mm` — formatação local, sem dependência externa.
String _horario(DateTime momento) {
  final dia = _doisDigitos(momento.day);
  final mes = _doisDigitos(momento.month);
  final hora = _doisDigitos(momento.hour);
  final minuto = _doisDigitos(momento.minute);

  return '$dia/$mes $hora:$minuto';
}

String _doisDigitos(int valor) => valor.toString().padLeft(2, '0');
