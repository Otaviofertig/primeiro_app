import 'dart:async';

import 'package:flutter/material.dart';

import 'package:primeiro_app/models/sensor_model.dart';
import 'package:primeiro_app/screens/logs_screen.dart';
import 'package:primeiro_app/themes/app_theme.dart';
import 'package:primeiro_app/widgets/botao_acao.dart';
import 'package:primeiro_app/widgets/cartao_indicador.dart';

/// Tela 2 — Dashboard de sensores da planta.
///
/// A malha de sensores é desenhada com `GridView.builder`: as células nascem
/// sob demanda conforme entram no *viewport*, então a rolagem continua suave
/// mesmo que a planta cresça de 10 para 500 pontos monitorados.
///
/// A tela também mantém aberto um recurso de ciclo de vida: um `Timer.periodic`
/// criado no [initState] que simula o *polling* do CLP e é cancelado no
/// [dispose]. Sem esse cancelamento o timer sobreviveria à rota, chamando
/// `setState` num widget já desmontado.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.operador});

  /// Usuário autenticado na tela de login.
  final String operador;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  /// Intervalo entre duas leituras da telemetria.
  static const Duration _intervaloDaTelemetria = Duration(seconds: 3);

  final List<SensorModel> _sensores = SensorModel.simulados();

  /// Assinatura do polling; nula depois do `dispose`.
  Timer? _telemetria;

  /// Número da coleta corrente — é o que faz os cartões se atualizarem.
  int _ciclo = 0;

  @override
  void initState() {
    super.initState();

    _telemetria = Timer.periodic(_intervaloDaTelemetria, (_) {
      setState(() => _ciclo++);
    });
  }

  @override
  void dispose() {
    // Recurso aberto no initState precisa morrer aqui, e antes do super.
    _telemetria?.cancel();
    _telemetria = null;
    super.dispose();
  }

  void _abrirLogs() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LogsScreen()),
    );
  }

  void _mostrarLeitura(SensorModel sensor) {
    final leitura = sensor.leituraNoCiclo(_ciclo).toStringAsFixed(1);

    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${sensor.nome} · ${sensor.setor}: '
            '$leitura ${sensor.unidade}',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final ativos = _sensores.where((sensor) => sensor.ativo).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard de sensores'),
        actions: [
          IconButton(
            tooltip: 'Histórico de ocorrências',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: _abrirLogs,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppTheme.espacoLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ResumoDaPlanta(
                    operador: widget.operador,
                    ativos: ativos,
                    total: _sensores.length,
                    ciclo: _ciclo,
                  ),
                  const SizedBox(height: AppTheme.espacoLg),
                  BotaoAcao(
                    rotulo: 'Logs de ocorrência',
                    icone: Icons.receipt_long_outlined,
                    onPressed: _abrirLogs,
                  ),
                ],
              ),
            ),
            Expanded(
              // `GridView.builder` + delegate por extensão máxima: duas colunas
              // no celular, mais colunas em tablet e web, sem cálculo manual.
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.espacoLg,
                  0,
                  AppTheme.espacoLg,
                  AppTheme.espacoXl,
                ),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  mainAxisSpacing: AppTheme.espacoMd,
                  crossAxisSpacing: AppTheme.espacoMd,
                  childAspectRatio: 1,
                ),
                itemCount: _sensores.length,
                itemBuilder: (context, indice) {
                  final sensor = _sensores[indice];

                  return CartaoIndicador(
                    titulo: sensor.nome,
                    legenda: sensor.setor,
                    icone: sensor.tipo.icone,
                    valor: sensor.leituraNoCiclo(_ciclo).toStringAsFixed(1),
                    unidade: sensor.unidade,
                    ativo: sensor.ativo,
                    onTap: () => _mostrarLeitura(sensor),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(AppTheme.espacoMd),
        child: Text(
          'Telemetria atualizada a cada '
          '${_intervaloDaTelemetria.inSeconds} s',
          textAlign: TextAlign.center,
          style: tema.textTheme.labelSmall?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Cabeçalho com o operador logado e o estado agregado da malha de sensores.
class _ResumoDaPlanta extends StatelessWidget {
  const _ResumoDaPlanta({
    required this.operador,
    required this.ativos,
    required this.total,
    required this.ciclo,
  });

  final String operador;
  final int ativos;
  final int total;
  final int ciclo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = context.cores;
    final mudos = total - ativos;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.espacoLg),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: tema.colorScheme.primaryContainer,
              foregroundColor: tema.colorScheme.onPrimaryContainer,
              child: const Icon(Icons.person_outline),
            ),
            const SizedBox(width: AppTheme.espacoLg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Turno de $operador',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppTheme.espacoXs),
                  Text(
                    '$ativos de $total sensores respondendo'
                    '${mudos > 0 ? ' · $mudos sem comunicação' : ''}',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: mudos > 0 ? cores.alerta : cores.ok,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppTheme.espacoXs),
                  Text(
                    'Coleta nº $ciclo',
                    style: tema.textTheme.labelSmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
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
