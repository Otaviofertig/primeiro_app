import 'package:flutter/material.dart';

import 'package:primeiro_app/screens/exercicios/dashboard_grid_screen.dart';
import 'package:primeiro_app/screens/exercicios/lista_logs_screen.dart';
import 'package:primeiro_app/screens/exercicios/monitor_termico_screen.dart';

/// Índice dos exercícios de performance e ciclo de vida.
///
/// Cada linha empilha uma tela que demonstra um conceito isolado, sem misturar
/// nada com o fluxo do catálogo.
class ExerciciosScreen extends StatelessWidget {
  const ExerciciosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exercícios')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _ItemExercicio(
            numero: 1,
            titulo: 'O Otimizador de Listas',
            descricao: 'ListView.builder e o conceito de viewport',
            icone: Icons.list_alt,
            cor: Colors.green.shade700,
            destino: () => const ListaLogsScreen(),
          ),
          _ItemExercicio(
            numero: 2,
            titulo: 'O Dashboard em Grade',
            descricao: 'GridView.builder e delegates de scroll',
            icone: Icons.grid_view,
            cor: Colors.blue.shade700,
            destino: () => const DashboardGridScreen(),
          ),
          _ItemExercicio(
            numero: 3,
            titulo: 'O Guardião de Memória',
            descricao: 'dispose() cancelando o Timer do initState()',
            icone: Icons.thermostat,
            cor: Colors.orange.shade800,
            destino: () => const MonitorTermicoScreen(),
          ),
        ],
      ),
    );
  }
}

/// Linha clicável do índice: identifica o exercício e abre a tela do destino.
class _ItemExercicio extends StatelessWidget {
  const _ItemExercicio({
    required this.numero,
    required this.titulo,
    required this.descricao,
    required this.icone,
    required this.cor,
    required this.destino,
  });

  final int numero;
  final String titulo;
  final String descricao;
  final IconData icone;
  final Color cor;

  /// Construtor da tela do exercício, chamado só quando a rota é empilhada.
  final Widget Function() destino;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: cor,
          foregroundColor: Colors.white,
          child: Icon(icone, size: 20),
        ),
        title: Text(
          'Exercício $numero — $titulo',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(descricao),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => destino()),
        ),
      ),
    );
  }
}
