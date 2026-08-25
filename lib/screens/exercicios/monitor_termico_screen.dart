import 'dart:async';

import 'package:flutter/material.dart';

/// Exercício 3 — O Guardião de Memória.
///
/// A tela simula o *polling* de um CLP: um `Timer.periodic` criado no
/// [initState] lê a temperatura do motor a cada segundo. O timer é um recurso
/// que vive fora da árvore de widgets — se ninguém cancelar, ele continua
/// disparando depois que a rota sai da pilha, segurando o `State` na memória e
/// chamando `setState` num widget desmontado.
///
/// O [dispose] fecha esse ciclo: cancela o timer no exato momento em que o
/// `State` é destruído. Abra o console e volte para a tela anterior — os logs
/// param na hora.
class MonitorTermicoScreen extends StatefulWidget {
  const MonitorTermicoScreen({super.key});

  @override
  State<MonitorTermicoScreen> createState() => _MonitorTermicoScreenState();
}

class _MonitorTermicoScreenState extends State<MonitorTermicoScreen> {
  /// Assinatura da telemetria; nulo até o primeiro `initState`.
  Timer? _timerTelemetria;

  double _temperatura = 45.0;

  @override
  void initState() {
    super.initState();

    // Escuta ativa do CLP: uma leitura por segundo.
    _timerTelemetria = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        // Flutuação simulada da leitura térmica do motor.
        _temperatura = 45.0 + (timer.tick % 5) * 0.4;
      });

      debugPrint(
        '[SISTEMA ATIVO] Monitorando temperatura em tempo real: '
        '${_temperatura.toStringAsFixed(1)} °C',
      );
    });
  }

  @override
  void dispose() {
    // Libera o recurso ANTES de `super.dispose()`: sem isso o timer sobrevive
    // à tela e vira vazamento de memória.
    _timerTelemetria?.cancel();
    _timerTelemetria = null;
    debugPrint('[HIGIENE DE MEMÓRIA] Timer de telemetria destruído. '
        'Recursos liberados!');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitor Térmico'),
        backgroundColor: Colors.orange.shade800,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.thermostat, size: 80, color: Colors.orange),
            const SizedBox(height: 16),
            const Text(
              'Sensor Motor Principal (WEG)',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              '${_temperatura.toStringAsFixed(1)} °C',
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Instrução técnica: abra o console do terminal enquanto navega. '
                'Volte para a tela anterior e veja que os logs cessam '
                'instantaneamente — prova de que o dispose() liberou o recurso.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
