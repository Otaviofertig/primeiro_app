import 'package:flutter/material.dart';

import 'package:primeiro_app/models/sensor.dart';

/// Exercício 2 — O Dashboard em Grade.
///
/// Painel de telemetria montado com `GridView.builder`. O
/// `SliverGridDelegateWithFixedCrossAxisCount` fixa duas colunas e distribui a
/// largura disponível entre elas, então a mesma grade se adapta do celular ao
/// tablet sem cálculo manual de tamanho. Como é a variante `.builder`, as
/// células continuam sendo construídas sob demanda, igual ao `ListView.builder`
/// do exercício 1.
class DashboardGridScreen extends StatelessWidget {
  const DashboardGridScreen({super.key});

  /// Coleção dinâmica de sensores simulando o chão de fábrica.
  static const List<Sensor> _sensores = [
    Sensor(nome: 'Temperatura Motor A (WEG)', valor: '74.5 °C', ativo: true),
    Sensor(nome: 'Pressão Caldeira 02', valor: '12.4 Bar', ativo: true),
    Sensor(nome: 'Vibração Tear Malwee', valor: '0.2 mm/s', ativo: false),
    Sensor(nome: 'Consumo Painel 3', valor: '450 KWh', ativo: true),
    Sensor(nome: 'Fluxo Entrada Hidráulica', valor: '15 L/min', ativo: true),
    Sensor(nome: 'Nível Solução Química', valor: '15%', ativo: false),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Telemetria Industrial'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          // O delegate descreve a geometria da grade; o builder, o conteúdo.
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            // Largura ÷ altura de cada célula: acima de 1 deixa o card mais
            // largo do que alto, o que acomoda bem nome + valor + status.
            childAspectRatio: 1.1,
          ),
          itemCount: _sensores.length,
          itemBuilder: (context, indice) =>
              _CartaoSensor(sensor: _sensores[indice]),
        ),
      ),
    );
  }
}

/// Célula da grade: nome do sensor, valor atual e indicador de status.
class _CartaoSensor extends StatelessWidget {
  const _CartaoSensor({required this.sensor});

  final Sensor sensor;

  @override
  Widget build(BuildContext context) {
    final corStatus = sensor.ativo ? Colors.green : Colors.red;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(Icons.sensors, color: Colors.blue.shade700),
                // Sinaleiro do status: verde respondendo, vermelho mudo.
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: corStatus,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              sensor.nome,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              sensor.valor,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sensor.ativo ? 'Ativo' : 'Inativo',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: corStatus,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
